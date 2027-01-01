"""Time a software round trip through a new, private PipeWire null sink.

Read four seconds of the benchmark's b.wav. Replace one stereo frame per
block with a sequence pulse and stream the rest at one-quarter amplitude.
Match first returns on the monitor, verify their PCM and retain scheduling
gaps and losses. Times exclude game processing, hardware and the listener.
"""

import argparse
import csv
import hashlib
import os
import shlex
import subprocess
import tempfile
import time
import wave
from contextlib import contextmanager
from pathlib import Path

HERE = Path(__file__).resolve().parent
RATE = 48_000
FRAMES = 4 * RATE
QUANTA = (128, 512)
CLIENT = """context.properties = { support.dbus = false }
context.spa-libs = { support.* = support/libspa-support }
context.modules = [
    { name = libpipewire-module-protocol-native }
    { name = libpipewire-module-client-node }
]
"""


@contextmanager
def launch(command, root, env):
    with subprocess.Popen(
        command, cwd=root, env=env, stdout=subprocess.PIPE, text=True
    ) as proc:
        try:
            yield proc
        finally:
            if proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=2)
                except subprocess.TimeoutExpired:
                    proc.kill()


def run(exe, root, quantum, pcm):
    # Give every server and all its clients their own config and socket
    # directory. No desktop sockets, device modules, DBus or WirePlumber.
    root.mkdir(mode=0o700)
    env = {
        "PATH": os.environ["PATH"],
        "HOME": str(root),
        "XDG_RUNTIME_DIR": str(root),
        "PIPEWIRE_CONFIG_DIR": str(root),
        "PIPEWIRE_RUNTIME_DIR": str(root),
        "PIPEWIRE_REMOTE": "voxel-private",
    }
    config = (HERE / "probe.conf").read_text().replace("@QUANTUM@", str(quantum))
    (root / "probe.conf").write_text(config)
    (root / "client.conf").write_text(CLIENT)
    (root / "valley.pcm").write_bytes(pcm)

    def link(*args):
        return subprocess.check_output(
            ["pw-link", *args], env=env, cwd=root, text=True, timeout=3
        ).splitlines()

    with launch(["pipewire", "-c", "probe.conf"], root, env) as server:
        for _ in range(100):
            if (root / "voxel-private").is_socket():
                break
            if server.poll() is not None:
                raise RuntimeError("Private PipeWire daemon failed")
            time.sleep(0.02)
        else:
            raise RuntimeError("Missing isolated socket")
        with launch([exe, str(quantum)], root, env) as probe:
            for _ in range(100):
                ports = link("-oi")
                if "Echo:left" in ports and "Silent:playback_FL" in ports:
                    break
                if probe.poll() is not None:
                    raise RuntimeError("Loopback client failed")
                time.sleep(0.02)
            else:
                raise RuntimeError("Missing isolated ports")
            for side, tag in (("left", "FL"), ("right", "FR")):
                link("Echo:" + side, "Silent:playback_" + tag)
                link("Silent:monitor_" + tag, "Echo:return_" + side)
            time.sleep(0.15)
            (root / "ready").touch()
            out, _ = probe.communicate(timeout=12)
            if probe.returncode:
                raise RuntimeError("Check private graph quantum, rate and clock")
    return [list(map(int, line.split())) for line in out.splitlines()]


FIELDS = [
    "quantum_frames",
    "callback",
    "wall_ns",
    "graph_frame",
    "out_buffers",
    "returned_id",
    "xrun_recovery",
    "different_samples",
    "callback_ns",
]


def analyse(q, rows):
    """Use the first valid return for each sent ID. Quantify any missing blocks."""
    count = FRAMES // q
    if len(rows) != count + RATE // q // 2:
        raise ValueError("Truncated callback log")
    delays = {}
    offsets = []
    repeats = gaps = 0
    for i, row in enumerate(rows):
        quantum, index, wall, frame, sent, packet, xrun, wrong, duration = row
        if (
            quantum != q
            or index != i
            or wrong != 0
            or not -1 <= packet < count
            or packet >= i
            or xrun not in (0, 1)
            or sent not in (0, 1)
            or duration <= 0
        ):
            raise ValueError("Invalid return, clock, or calibration pulse")
        if not i and (wall or frame):
            raise ValueError("The trace should start at zero")
        if i:
            jump = frame - rows[i - 1][3]
            if wall <= rows[i - 1][2] or jump < 0:
                raise ValueError("Reversed clock")
            if i < count:
                gaps += max(0, jump - q)
        if packet == -1:
            continue
        if packet in delays:
            repeats += 1
            continue
        delays[packet] = (wall - rows[packet][2]) / 1e6
        offsets.append(frame - rows[packet][3])
    if not delays:
        raise ValueError("No valid loopback audio returned")

    def rank(values, p):
        return sorted(values)[(len(values) * p + 99) // 100 - 1]

    sent = rows[:count]
    return {
        "quantum_frames": q,
        "sample_rate": RATE,
        "blocks": count,
        "received": len(delays),
        "missing": count - len(delays),
        "duplicate_returns": repeats,
        "output_starved": sum(1 - r[4] for r in sent),
        "xrun_recoveries": sum(r[6] for r in sent),
        "skipped_graph_frames": gaps,
        "callback_overruns": sum(r[8] * RATE > q * 10**9 for r in sent),
        "median_delay_frames": rank(offsets, 50),
        "median_ms": rank(delays.values(), 50),
        "p99_ms": rank(delays.values(), 99),
        "p99_callback_us": rank([r[8] for r in sent], 99) / 1000,
    }


def validate(folder):
    """Recompute the report from the emitted per-callback data without a server."""
    with (folder / "loopback.tsv").open() as f:
        reader = csv.reader(f, delimiter="\t")
        if next(reader) != FIELDS:
            raise ValueError("Loopback columns")
        raw = [list(map(int, row)) for row in reader]
    with (folder / "loopback-summary.tsv").open() as f:
        summaries = list(csv.DictReader(f, delimiter="\t"))
    if len(summaries) != 2 or any(not r or r[0] not in QUANTA for r in raw):
        raise ValueError("Loopback workload mismatch")
    source = summaries[0]["source_pcm_sha256"]
    if len(source) != 64 or source != summaries[1]["source_pcm_sha256"]:
        raise ValueError("Loopback source mismatch")
    if (folder / "b.wav").is_file():
        with wave.open(str(folder / "b.wav")) as wav:
            if hashlib.sha256(wav.readframes(FRAMES)).hexdigest() != source:
                raise ValueError("Source PCM changed")
    for q, s in zip(QUANTA, summaries):
        for key, value in analyse(q, [r for r in raw if r[0] == q]).items():
            if s[key] != str(value):
                raise ValueError("Incorrect loopback summary field " + key)
    return summaries


def main(folder):
    with wave.open(str(folder / "b.wav")) as src:
        if (src.getnchannels(), src.getframerate(), src.getsampwidth()) != (2, RATE, 2):
            raise ValueError("Expected stereo 48 kHz 16-bit PCM")
        pcm = src.readframes(FRAMES)
        if len(pcm) != FRAMES * 4 or not any(pcm):
            raise ValueError("Need at least four seconds of valley playback")
    raw, summaries = [], []
    with tempfile.TemporaryDirectory(prefix="valley-", dir="/tmp") as tmp:
        base = Path(tmp)
        exe = base / "probe"
        flags = subprocess.check_output(
            ["pkg-config", "--cflags", "--libs", "libpipewire-0.3"], text=True
        )
        subprocess.run(
            [
                "g++",
                "-std=c++17",
                "-O2",
                HERE / "probe.cpp",
                "-o",
                exe,
                *shlex.split(flags),
            ],
            check=True,
        )
        for q in QUANTA:
            data = run(exe, base / str(q), q, pcm)
            rows = [[q, i, *r] for i, r in enumerate(data)]
            summary = analyse(q, rows)
            summary["source_pcm_sha256"] = hashlib.sha256(pcm).hexdigest()
            raw.extend(rows)
            summaries.append(summary)
    with (folder / "loopback.tsv").open("w", newline="") as f:
        writer = csv.writer(f, delimiter="\t", lineterminator="\n")
        writer.writerow(FIELDS)
        writer.writerows(raw)
    with (folder / "loopback-summary.tsv").open("w", newline="") as f:
        writer = csv.DictWriter(
            f, fieldnames=list(summaries[0]), delimiter="\t", lineterminator="\n"
        )
        writer.writeheader()
        writer.writerows(summaries)
    for s in validate(folder):
        print(
            f"Private PipeWire loopback, {s['quantum_frames']} frames, "
            f"{s['median_ms']} ms median, {s['p99_ms']} ms p99, "
            f"{s['xrun_recoveries']} xrun recoveries, {s['missing']} missing blocks"
        )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    main(parser.parse_args().folder)
