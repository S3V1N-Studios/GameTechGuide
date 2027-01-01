"""Check paired native measurements independently of the renderer."""

import csv
import math
from collections import defaultdict
from pathlib import Path


def require(condition, reason):
    if not condition:
        raise ValueError(f"Invalid voxel report: {reason}")


def rank(data, pct):
    return sorted(data)[(len(data) * pct + 99) // 100 - 1]


def validate(path, case):
    """Reject truncated, mismatched, non-numeric or unpaired measurement tables."""
    samples = defaultdict(list)
    summaries = {}
    devices = set()
    units = {}
    with Path(path).open(encoding="utf-8", newline="") as stream:
        rows = csv.reader(stream, delimiter="\t")
        require(
            next(rows, None) == ["case", "statistic", "metric", "unit", "A", "B"],
            "header",
        )
        for number, stat, label, unit, left, right in rows:
            require(number == str(case) and label and unit, "case, label or unit")
            if stat == "device":
                require(label not in devices and left and left == right, "device")
                devices.add(label)
                continue
            require(units.setdefault(label, unit) == unit, label)
            pair = float(left), float(right)
            require(all(math.isfinite(x) and x >= 0 for x in pair), label)
            if stat.isdecimal():
                require(int(stat) == len(samples[label]) + 1, "nonconsecutive " + label)
                samples[label].append(pair)
            else:
                require(stat in {"value", "median", "max", "p99"}, stat)
                require((stat, label) not in summaries, "duplicate " + label)
                summaries[stat, label] = pair
    require(devices == {"CPU", "GPU", "OpenGL"}, "missing hardware")
    require(any(units[key] in {"ms", "us"} for key in samples), "no timed series")
    expected = set()
    for key, values in samples.items():
        require(len(values) >= 20, "too few pairs for " + key)
        tail = "max" if len(values) < 100 else "p99"
        for stat, percentile in (("median", 50), (tail, 99)):
            expected.add((stat, key))
            pair = tuple(rank(column, percentile) for column in zip(*values))
            require(summaries.get((stat, key)) == pair, f"{stat} for {key}")
    require({k for k in summaries if k[0] != "value"} == expected, "unpaired series")
    require(not any(("value", key) in summaries for key in samples), "ambiguous value")
    return summaries


def validate_tour(folder, seed, laps):
    with (folder / "frames.tsv").open(encoding="utf-8") as stream:
        rows = list(csv.DictReader(stream, delimiter="\t"))
    with (folder / "summary.tsv").open(encoding="utf-8") as stream:
        summary = list(csv.DictReader(stream, delimiter="\t"))
    require(len(rows) == 480 * laps and len(summary) == 2, "route length")
    require({s["side"] for s in summary} == {"unit", "greedy"}, "meshers")
    for record in summary:
        trace = [r for r in rows if r["side"] == record["side"]]
        require(len(trace) == 240 * laps == int(record["frames"]), "lap length")
        require(
            record["seed"] == str(seed) and record["gpu"] and record["cpu"], "setup"
        )
        require(
            record["initial_triangles"] == trace[0]["triangles"], "initial triangles"
        )
        for index, row in enumerate(trace):
            require(
                int(row["lap"]) == index // 240 + 1
                and int(row["frame"]) == index % 240
                and row["seed"] == str(seed),
                "route order",
            )
            require(
                (int(row["changed_cells"]) > 0) == (index % 240 in (180, 220)), "edit"
            )
            require(
                int(row["vertex_bytes"]) == 72 * int(row["triangles"]) > 0, "geometry"
            )
            for name in (
                "mesh_host_ms",
                "draw_host_ms",
                "draw_gpu_ms",
                "frame_wall_ms",
            ):
                x = float(row[name])
                require(
                    math.isfinite(x) and x >= 0 and (name == "mesh_host_ms" or x > 0),
                    name,
                )
        for label, source, pct in (
            ("median_wall_ms", "frame_wall_ms", 50),
            ("p99_wall_ms", "frame_wall_ms", 99),
            ("max_wall_ms", "frame_wall_ms", 100),
            ("median_edit_wall_ms", "frame_wall_ms", 50),
            ("median_gpu_draw_ms", "draw_gpu_ms", 50),
            ("median_host_submit_ms", "draw_host_ms", 50),
        ):
            series = [
                float(r[source])
                for r in trace
                if "edit" not in label or int(r["changed_cells"])
            ]
            require(float(record[label]) == rank(series, pct), label)
