"""Paired audio capture, delivery metering and independent report validation."""

import csv
import hashlib
import math
import re
import statistics
import subprocess
import wave
from collections import defaultdict
from pathlib import Path

SITES = [
    "forest",
    "cabin",
    "mine",
    "breach",
    "ridge",
    "village",
    "lake",
    "bridge",
    "storm",
    "tower",
]
CONTROL = {675, 676, 678}
PERFORMANCE = set(range(674, 679))
SURROUND = "audio/649-surround.wav"
HEADER = ["case", "statistic", "metric", "unit", "A", "B"]


def need(ok, message):
    if not ok:
        raise ValueError("Audio check failed — " + message)


def rank(values, p):
    return sorted(values)[(len(values) * p + 99) // 100 - 1]


def meter(path, raw=False):
    args = [
        "ffmpeg",
        "-nostdin",
        "-hide_banner",
        "-nostats",
        "-threads",
        "1",
        "-filter_threads",
        "1",
    ]
    if raw:
        args += ["-f", "f32le", "-ar", "48000", "-ac", "2"]
    p = subprocess.run(
        [
            *args,
            "-i",
            path,
            "-af",
            "ebur128=peak=true:framelog=verbose",
            "-f",
            "null",
            "-",
        ],
        capture_output=True,
        text=True,
        timeout=60,
        check=True,
    )
    summary = p.stderr.rsplit("Summary:", 1)[-1]
    lufs = re.search(r"I:\s+(-?[0-9.]+) LUFS", summary)
    peak = re.search(r"Peak:\s+(-?[0-9.]+) dBFS", summary)
    need(lufs and peak, "missing loudness or true peak for " + str(path))
    return float(lufs[1]), float(peak[1])


def audio_pair(root, match, seconds=4):
    raw = [root / (s + ".f32") for s in "ab"]
    need(
        all(path.stat().st_size == 48000 * seconds * 8 for path in raw),
        "bad float render length",
    )
    measures = [meter(path, True) for path in raw]
    # Timbre and direction tests share a loudness target. Level and work tests
    # share one gain, preserving distance, transmission and exact nulls.
    if match:
        target = min([-20] + [level - peak - 3 for level, peak in measures])
        gains = [target - level for level, peak in measures]
    else:
        gains = [min(min(-20 - level, -3 - peak) for level, peak in measures)] * 2
    output = []
    for f, gain in zip(raw, gains):
        wav = f.with_suffix(".wav")
        subprocess.run(
            [
                "ffmpeg",
                "-nostdin",
                "-v",
                "error",
                "-threads",
                "1",
                "-filter_threads",
                "1",
                "-f",
                "f32le",
                "-ar",
                "48000",
                "-ac",
                "2",
                "-i",
                f,
                "-af",
                f"volume={gain:.5f}dB",
                "-map_metadata",
                "-1",
                "-fflags",
                "+bitexact",
                "-c:a",
                "pcm_s16le",
                wav,
            ],
            check=True,
            timeout=60,
        )
        output.append(meter(wav))
        f.unlink()
    if match:
        need(abs(output[0][0] - output[1][0]) <= 0.3, "loudness match")
    need(max(p for l, p in output) <= -2.7, "true peak margin")
    return output


def report(root, n, match):
    measures = audio_pair(root, match)
    with (root / "native.tsv").open() as f:
        native = list(csv.reader(f, delimiter="\t"))
    groups = defaultdict(list)
    for stat, label, unit, a, b in native:
        if stat.isdecimal():
            groups[label, unit].append((float(a), float(b)))
    rows = []
    tails = []
    for (label, unit), pairs in groups.items():
        rows.append(["median", label, unit, *(rank(s, 50) for s in zip(*pairs))])
        tails.append(
            [
                "p99" if len(pairs) >= 100 else "max",
                label,
                unit,
                *(rank(s, 99) for s in zip(*pairs)),
            ]
        )
    rows.extend(row for row in native if row[0] == "value")
    for j, (name, unit) in enumerate([("Loudness", "LUFS"), ("True peak", "dBTP")]):
        rows.append(["value", name, unit, measures[0][j], measures[1][j]])
    rows.extend(tails)
    rows.extend(row for row in native if row[0] != "value")
    rows.append(["device", "Gain", "-", *(["matched" if match else "linked"] * 2)])
    rows.append(
        [
            "file",
            "Audio",
            "sha256",
            *(
                hashlib.sha256((root / (s + ".wav")).read_bytes()).hexdigest()
                for s in "ab"
            ),
        ]
    )
    if n == 649:
        rows.append(
            [
                "file",
                "Surround",
                "sha256",
                *(
                    [hashlib.sha256((root / "surround.wav").read_bytes()).hexdigest()]
                    * 2
                ),
            ]
        )
    with (root / "measurements.tsv").open("w") as f:
        writer = csv.writer(f, delimiter="\t", lineterminator="\n")
        writer.writerow(HEADER)
        for row in rows:
            writer.writerow([n, *row])
    validate(root / "measurements.tsv", n, root)


def verify_surround(path):
    # The extensible header carries FL FR FC LFE BL BR, beyond Python 3.10's wave reader.
    import struct

    data = path.read_bytes()
    need(
        data[:4] == b"RIFF"
        and data[8:16] == b"WAVEfmt "
        and len(data) == struct.unpack_from("<I", data, 4)[0] + 8,
        "surround WAV",
    )
    need(
        struct.unpack_from("<HHIIHHHHI", data, 20)
        == (65534, 6, 48000, 576000, 12, 16, 22, 16, 63),
        "5.1 speaker mask or rate",
    )
    start = data.index(b"data", 60) + 8
    need(len(data) - start == 192000 * 12, "5.1 length")
    need(
        all(any(data[start + i * 2 : start + 192000 * 12 : 12]) for i in range(6)),
        "missing speaker",
    )


def validate(path, n, folder=None):
    summaries = {}
    groups = defaultdict(list)
    units = {}
    metadata = {}
    with Path(path).open() as f:
        rows = csv.reader(f, delimiter="\t")
        need(next(rows, None) == HEADER, "invalid header")
        for num, stat, label, unit, a, b in rows:
            need(num == str(n) and label and unit, "case, metric or unit")
            if stat in ("device", "file"):
                need(
                    label not in metadata and a and b and (stat == "file" or a == b),
                    "bad metadata",
                )
                metadata[label] = (a, b)
                continue
            pair = float(a), float(b)
            need(
                all(map(math.isfinite, pair)) and units.setdefault(label, unit) == unit,
                label,
            )
            if stat.isdecimal():
                need(
                    int(stat) == 1 + len(groups[label])
                    and min(pair) >= 0
                    and unit in ("us", "ms"),
                    "unpaired or invalid " + label,
                )
                groups[label].append(pair)
            else:
                need(
                    stat in ("value", "median", "max", "p99")
                    and (stat, label) not in summaries,
                    "duplicate " + label,
                )
                summaries[stat, label] = pair
    expected = set()
    need(
        len(groups) == (2 if n == 675 else int(n in PERFORMANCE)),
        "missing timing group",
    )
    need(bool(groups) == (n in PERFORMANCE), "wrong sample groups for " + str(n))
    for label, values in groups.items():
        need(len(values) == (120 if n == 676 else 750), label)
        for stat, p in [("median", 50), ("p99" if len(values) >= 100 else "max", 99)]:
            expected.add((stat, label))
            need(
                summaries.get((stat, label)) == tuple(rank(s, p) for s in zip(*values)),
                stat + " of " + label,
            )
    need(
        {k for k in summaries if k[0] != "value"} == expected, "incomplete time series"
    )
    need(
        len(summaries) > 2
        and "CPU" in metadata
        and metadata.get("Gain", [""])[0] in ("matched", "linked"),
        "missing hardware or metric",
    )
    need(
        "Audio" in metadata
        and (metadata["Audio"][0] == metadata["Audio"][1]) == (n in CONTROL),
        "unexpected signal equality",
    )
    need(
        units.get("Loudness") == "LUFS"
        and units.get("True peak") == "dBTP"
        and max(summaries["value", "True peak"]) <= -2.7,
        "delivery levels",
    )
    if metadata["Gain"][0] == "matched":
        a, b = summaries["value", "Loudness"]
        need(abs(a - b) <= 0.3, "unmatched LUFS")
    if folder:
        published = not (folder / "a.wav").exists()
        for side, h in zip("ab", metadata["Audio"]):
            wav = folder / (f"{n}-{side}.wav" if published else side + ".wav")
            need(
                hashlib.sha256(wav.read_bytes()).hexdigest() == h,
                "WAV and report disagree " + str(n),
            )
            with wave.open(str(wav)) as w:
                need(
                    (
                        w.getnchannels(),
                        w.getsampwidth(),
                        w.getframerate(),
                        w.getnframes(),
                    )
                    == (2, 2, 48000, 192000),
                    "audio format",
                )
                pcm = w.readframes(192000)
                need(len(pcm) == 768000 and any(pcm), "empty or incomplete WAV")
        if n == 649:
            surround = folder / ("649-surround.wav" if published else "surround.wav")
            verify_surround(surround)
            need(
                metadata["Surround"]
                == (hashlib.sha256(surround.read_bytes()).hexdigest(),) * 2,
                "surround checksum",
            )
    return summaries


def table(folder, name):
    with (folder / name).open() as f:
        return list(csv.DictReader(f, delimiter="\t"))


def validate_tour(folder, seed, laps, voices):
    rows = table(folder, "blocks.tsv")
    summary = table(folder, "summary.tsv")
    need(
        len(rows) == 4800 * laps and [s["side"] for s in summary] == ["all", "culled"],
        "benchmark length",
    )
    for side, s in enumerate(summary):
        need(
            (s["seed"], s["laps"], s["voices"], s["blocks"])
            == tuple(map(str, (seed, laps, voices, 2400 * laps)))
            and s["cpu"],
            "benchmark settings",
        )
        costs = []
        edit = []
        active = []
        for i, row in enumerate(rows[side::2]):
            site = SITES[i // (240 * laps)]
            tick = i % 240
            need(
                (row["site"], row["side"], int(row["tick"]), int(row["lap"]))
                == (site, s["side"], tick, 1 + i // 240 % laps),
                "wrong route order",
            )
            count = int(row["voices_mixed"])
            need(
                0 < count <= voices
                and (side or count == voices)
                and row["voices_mixed"] == row["rays"],
                "active sources",
            )
            need(
                int(row["changed_cells"]) == int(rows[i * 2]["changed_cells"]),
                "edits differ",
            )
            changed = site in ("bridge", "breach") and tick in (60, 180)
            need(
                (int(row["changed_cells"]) > 0) == changed
                and (float(row["edit_to_filter_us"]) > 0) == changed
                and 0 <= float(row["edit_to_filter_us"]) <= float(row["block_us"]),
                "edit schedule",
            )
            if changed:
                edit.append(float(row["edit_to_filter_us"]))
            active.append(count)
            costs.append(float(row["block_us"]))
        need(all(math.isfinite(c) and c > 0 for c in costs), "nonpositive time")
        expected = {
            "median_us": rank(costs, 50),
            "p99_us": rank(costs, 99),
            "max_us": max(costs),
            "median_edit_us": rank(edit, 50),
            "mean_voices": statistics.mean(active),
            "mean_rays": statistics.mean(active),
            "over_budget": sum(c > 1e6 / 60 for c in costs),
        }
        for k, x in expected.items():
            need(math.isclose(float(s[k]), x, rel_tol=1e-8), k)
    sweep = table(folder, "capacity.tsv")
    need(len(sweep) == 2200, "voice sweep")
    for i, r in enumerate(sweep):
        count = int(r["voices_mixed"])
        need(
            (int(r["voices"]), r["side"], int(r["tick"]))
            == (32 << (i // 440), summary[i % 2]["side"], 20 + i // 2 % 220)
            and 0 < count <= int(r["voices"])
            and (i % 2 or count == int(r["voices"]))
            and 0 < float(r["block_us"]) < math.inf,
            "voice capacity sequence",
        )
    frames = table(folder, "frames.tsv")
    stats = table(folder, "frames-summary.tsv")
    need(len(frames) == 4800 * laps and len(stats) == 2, "frame sequence")
    need([s["side"] for s in stats] == ["off", "on"], "missing audio render pair")
    by_side = {s: [r for r in frames if r["side"] == s] for s in ("off", "on")}
    for s in stats:
        expected_voices = 0 if s["side"] == "off" else voices
        need(
            (int(s["seed"]), int(s["voices"])) == (seed, expected_voices),
            "frame settings",
        )
        seq = by_side[s["side"]]
        need(
            len(seq) == 2400 * laps == int(s["frames"])
            and s["side"] in ("off", "on")
            and s["gpu"],
            "render hardware",
        )
        for i, r in enumerate(seq):
            site = SITES[i // 240 % 10]
            tick = i % 240
            need(
                (
                    int(r["seed"]),
                    int(r["voices"]),
                    int(r["lap"]),
                    r["site"],
                    int(r["tick"]),
                )
                == (seed, expected_voices, 1 + i // 2400, site, tick),
                "frame ordering",
            )
            need(
                (float(r["mix_ms"]) > 0) == (s["side"] == "on")
                and float(r["mix_ms"]) >= 0,
                "mix work",
            )
            need(
                r["changed_cells"] == by_side["off"][i]["changed_cells"]
                and (int(r["changed_cells"]) > 0)
                == (site in ("bridge", "breach") and tick in (60, 180))
                == (float(r["edit_ms"]) > 0),
                "frame edit",
            )
            need(
                0 <= float(r["edit_ms"])
                and 0 < float(r["submit_ms"])
                and float(r["edit_ms"]) + float(r["mix_ms"]) + float(r["submit_ms"])
                <= float(r["wall_ms"])
                < math.inf
                and 0 < float(r["draw_gpu_ms"]) < math.inf,
                "frame time",
            )
        wall = [float(r["wall_ms"]) for r in seq]
        slow = sorted(wall, reverse=True)[: len(wall) // 100]
        for k, x in [
            ("mean_fps", 1000 / statistics.mean(wall)),
            ("low_1pct_fps", 1000 / statistics.mean(slow)),
            ("median_wall_ms", rank(wall, 50)),
            ("p99_wall_ms", rank(wall, 99)),
            ("median_gpu_ms", rank([float(r["draw_gpu_ms"]) for r in seq], 50)),
            ("p99_gpu_ms", rank([float(r["draw_gpu_ms"]) for r in seq], 99)),
            ("median_mix_ms", rank([float(r["mix_ms"]) for r in seq], 50)),
            ("median_submit_ms", rank([float(r["submit_ms"]) for r in seq], 50)),
            (
                "median_edit_wall_ms",
                rank([float(r["wall_ms"]) for r in seq if int(r["changed_cells"])], 50),
            ),
        ]:
            need(math.isclose(x, float(s[k]), rel_tol=0.0001, abs_tol=0.00001), k)
    return summary
