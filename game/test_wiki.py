"""Exercise every Markdown substitution in memory. No image encoding or game startup."""

import csv
import io
import re
import runpy
import subprocess
import sys
import tempfile
import unittest
import wave
from pathlib import Path
from unittest.mock import Mock, patch

api = runpy.run_path(str(Path(__file__).resolve().parents[1] / "capture"))


class WikiTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rows = api["load_cases"]()
        cls.original = {p: p.read_text(encoding="utf-8") for p in api["DOCS"]}

    def simulate(self, docs, cases, ext=None):
        changes = {}
        for c in cases:
            suffix = ext or ("gif" if c.frames > 1 else "png")
            meta = {
                "source": c.scene,
                "frames": 2 if suffix == "gif" else 1,
                "note": c.method,
            }
            changes[c.id] = c, api["MEDIA"] / (c.key + "." + suffix), meta
        return api["documents"](docs, changes)

    def test_markdown_replacement(self):
        for ext in ["png", "gif"]:
            copy = dict(self.original)
            copy.update(self.simulate(copy, self.rows.values(), ext))
            self.assertEqual({}, self.simulate(copy, self.rows.values(), ext))
            for doc, body in copy.items():
                self.assertEqual(
                    body.count("<!-- capture "), len(list(api["LINK"].finditer(body)))
                )
                self.assertEqual(
                    body.count("<!-- capture "), body.count("<!-- /capture -->")
                )
                for m in api["LINK"].finditer(body):
                    self.assertEqual(m[4], ext)
                    case = self.rows[int(m[3])]
                    panel = api["panels"]()[case.id]
                    self.assertIn(f"A, left — {panel.a.rstrip('.')}", m[1])
                    self.assertIn(f"B, right — {panel.b.rstrip('.')}", m[1])
                    self.assertEqual(f"previews/{case.key}.png" in m[0], ext == "gif")
                    self.assertIn(f"| A · {panel.left} | B · {panel.right} |", body)
                    self.assertIn(f"./capture --play {case.id}`", body)
                    for side in "ab":
                        self.assertEqual(
                            f"audio/{case.key}-{side}.wav" in body,
                            panel.kind == "audio",
                        )
                    self.assertEqual((doc.parent / m[2]).resolve(), api["MEDIA"])
                self.assertEqual(
                    body.count('<a name="item-'),
                    self.original[doc].count('<a name="item-'),
                )

    def test_partial_update(self):
        # Start from stills so this exercises a real format change even if the
        # files on disk have already been published.
        selected = [self.rows[n] for n in (520, 521, 581)]
        old = dict(self.original)
        old.update(self.simulate(old, selected, "png"))
        update = self.simulate(old, selected, "gif")
        expected = {
            doc
            for doc, body in old.items()
            if any(f"comparisons/{c.key}.png" in body for c in selected)
        }
        self.assertEqual(set(update), expected)
        self.assertGreaterEqual(len(expected), 5)
        for p in expected:
            for c in selected:
                if f"comparisons/{c.key}.png" in old[p]:
                    self.assertIn(f"comparisons/{c.key}.gif", update[p])
                    self.assertIn(f"comparisons/previews/{c.key}.png", update[p])
                    self.assertEqual(update[p].count(f"<!-- capture {c.key} -->"), 1)

    def test_search_uses_names_definitions_and_cues(self):
        def ids(query):
            return [c.id for c in api["find_cases"](self.rows, query)]

        self.assertEqual(ids("  TIME   cOyote "), [520])
        self.assertIn(259, ids("shallow angles"))
        self.assertIn(520, ids("gold jump mark"))
        self.assertEqual(ids("this-term-does-not-exist"), [])
        with self.assertRaisesRegex(ValueError, "search term"):
            ids("   ")

    def test_selection_checks_every_id_and_preserves_order(self):
        select = api["selected_cases"]
        result = select(self.rows, "520, 022,520")
        self.assertEqual([case.id for case in result], [520, 22])
        self.assertEqual(select(self.rows, None), list(self.rows.values()))
        for invalid in ("", " ", "22,", ",22", "22,text", "0", "520,999999"):
            with self.subTest(invalid=invalid), self.assertRaises(ValueError):
                select(self.rows, invalid)

    def test_lookup_cli_without_engine_or_media(self):
        # No renderer, media or remote checkout is available in the fixture.
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            (root / "game").mkdir()
            for rel in ("capture", "game/cases.tsv", "game/panels.tsv"):
                (root / rel).write_bytes((api["ROOT"] / rel).read_bytes())
            for scene in api["GAME"].glob("*.gd"):
                (root / "game" / scene.name).write_bytes(scene.read_bytes())
            for args, code, message in [
                (["--find", "coyote time"], 0, "Coyote Time"),
                (["--list", "--only", "022"], 0, "Directional Light"),
                (["--find", "no_such_technique"], 1, "No matches"),
                (["--only", ""], 2, "numeric comparison IDs"),
                (["--play", "999999"], 2, "Unknown comparison"),
                (["--find", "jump", "--only", "520"], 2, "Use --only"),
            ]:
                with self.subTest(args=args):
                    run = subprocess.run(
                        [sys.executable, "capture", *args], cwd=root, text=True,
                        capture_output=True, timeout=10, check=False,
                    )
                    self.assertEqual(run.returncode, code, run.stderr)
                    self.assertIn(message, run.stdout + run.stderr)
            self.assertEqual({p.name for p in root.iterdir()}, {"capture", "game"})

    def test_preflight_rejects_missing_id_before_verifying_or_writing(self):
        cases = [self.rows[243], self.rows[520]]
        with (
            patch.dict(
                api["apply"].__globals__,
                prepared=lambda c: None if c.id == 520 else (Path("243.png"), {}),
            ),
            self.assertRaisesRegex(ValueError, "520"),
        ):
            api["apply"](cases)

    def test_preflight_rejects_duplicated_gameplay(self):
        cases = [self.rows[243], self.rows[520]]
        with (
            patch.dict(
                api["apply"].__globals__,
                prepared=lambda c: (Path(c.key), {"frames": c.frames}),
                verify=lambda p, count: {"content": "same frame"},
            ),
            self.assertRaisesRegex(ValueError, "Identical content"),
        ):
            api["apply"](cases)

    def test_capture_cannot_inherit_the_desktop(self):
        desktop = [
            "DISPLAY",
            "XAUTHORITY",
            "WAYLAND_DISPLAY",
            "WAYLAND_SOCKET",
            "DBUS_SESSION_BUS_ADDRESS",
            "AT_SPI_BUS_ADDRESS",
        ]
        root = Path("batch")
        items = [(self.rows[520], root / "520")]
        with patch.dict("os.environ", {key: "private-desktop" for key in desktop}):
            with (
                patch("shutil.which", return_value=None),
                self.assertRaisesRegex(RuntimeError, "Xvfb"),
            ):
                api["private_command"]("godot", items, root)
            with patch("shutil.which", return_value="available"):
                args, env = api["private_command"]("godot", items, root)
                self.assertTrue(set(desktop).isdisjoint(env))
                self.assertEqual(env["TMPDIR"], str(root))
                self.assertEqual(args[0], "xvfb-run")
                self.assertEqual(args[args.index("--audio-driver") + 1], "Dummy")
                self.assertEqual(args[args.index("--display-driver") + 1], "x11")
                self.assertEqual(args[args.index("--rendering-driver") + 1], "vulkan")

    def test_gpu_selection_and_fail_closed_retry(self):
        cpu = "deviceType = PHYSICAL_DEVICE_TYPE_CPU"
        gpu = "deviceType = PHYSICAL_DEVICE_TYPE_DISCRETE_GPU"
        wrapper = Path("user-opt-in")
        run = Mock()
        with (
            patch.dict(
                api["probe"].__globals__, gpu_wrapper=lambda: [wrapper], run=run
            ),
            patch("shutil.which", return_value="available"),
            patch("builtins.print"),
        ):
            run.side_effect = [gpu]
            self.assertEqual(api["probe"](), [])
            self.assertEqual(run.call_count, 1)
            run.side_effect = [cpu, gpu]
            self.assertEqual(api["probe"](), [wrapper])
            self.assertEqual(
                run.call_args.args[0], [wrapper, "vulkaninfo", "--summary"]
            )
            run.side_effect = [cpu, cpu]
            with self.assertRaisesRegex(RuntimeError, "No physical"):
                api["probe"]()

    def test_batch_limits_and_order(self):
        cases = list(self.rows.values())
        for limit in [1, 24, 48]:
            batches = list(api["partition"](cases, limit))
            self.assertEqual([c for group in batches for c in group], cases)
            for group in batches:
                self.assertLessEqual(len(group), limit)
                self.assertLessEqual(sum(c.frames for c in group), 420)

    def test_index_and_short_answers(self):
        index = (api["ROOT"] / "INDEX.md").read_text(encoding="utf-8")
        for doc, body in self.original.items():
            for block in body.split('<a name="item-')[1:]:
                n = int(block.split('"', 1)[0])
                answer = api["panels"]()[n].definition
                self.assertIn(f"**In short** — {answer}", block)
                ref = doc.relative_to(api["ROOT"]).as_posix()
                self.assertIn(
                    f"| #{n} | [{self.rows[n].name}]({ref}#item-{n}) | {answer} |",
                    index,
                )

    def test_teaching_model_inventory(self):
        panels = api["panels"]()
        inventory = (api["ROOT"] / "IMPLEMENTATIONS.md").read_text(encoding="utf-8")
        anchors = list(map(int, re.findall(r'<a name="model-(\d+)"></a>', inventory)))
        self.assertCountEqual(
            anchors, [n for n, p in panels.items() if p.kind == "model"]
        )
        for doc, body in self.original.items():
            links = re.findall(r"IMPLEMENTATIONS.md#model-(\d+)\)", body)
            for key in links:
                self.assertIn(int(key), anchors)
            for block in body.split('<a name="item-')[1:]:
                n = int(block.split('"', 1)[0])
                self.assertEqual(
                    f"IMPLEMENTATIONS.md#model-{n})" in block, n in anchors
                )
                if panels[n].kind == "model":
                    self.assertIn(
                        f"({doc.relative_to(api['ROOT']).as_posix()}#item-{n})",
                        inventory,
                    )

    def test_nvidia_sources_and_output_contract(self):
        panels = api["panels"]()
        for n, scene, frames, shader in [
            (91, "vknrd", 17, "pier.comp"),
            (215, "vkngx", 24, "tram.glsl"),
            (291, "vkngx", 24, "tram.glsl"),
            (292, "vkngx", 17, "reflection.glsl"),
        ]:
            c = self.rows[n]
            self.assertEqual((c.scene, c.frames, c.start), (scene, frames, 0))
            self.assertEqual(panels[n].kind, "game")
            names = {source.name for source in api["native_sources"](c)}
            self.assertTrue({shader, "setup_rtx.py", "main.cpp"}.issubset(names))
            self.assertFalse(
                any(".so" in name or name.endswith(".a") for name in names)
            )
            self.assertIn(
                "res://rtx_view.gd", (api["GAME"] / f"{scene}.gd").read_text()
            )

    def test_no_implicit_sdk_setup(self):
        setup = runpy.run_path(str(api["GAME"] / "native/setup_rtx.py"))
        with (
            patch("sys.argv", ["setup_rtx.py"]),
            patch("sys.stdout", new_callable=io.StringIO) as info,
            patch("subprocess.run") as run,
            patch("pathlib.Path.mkdir") as mkdir,
        ):
            setup["main"]()
            run.assert_not_called()
            mkdir.assert_not_called()
            self.assertIn("--accept-licenses", info.getvalue())
            for repo, tag, _ in setup["SDKS"].values():
                self.assertIn(f"{repo}/blob/{tag}/LICENSE.txt", info.getvalue())

    def test_missing_sdk_does_not_fall_back(self):
        resolve = api["rtx_inputs"].__wrapped__
        with (
            tempfile.TemporaryDirectory() as tmp,
            patch.dict(resolve.__globals__, CACHE=Path(tmp)),
            patch("subprocess.run") as run,
        ):
            for scene in ("vknrd", "vkngx"):
                with self.assertRaisesRegex(RuntimeError, "SDK unavailable"):
                    resolve(scene)
            run.assert_not_called()
            self.assertEqual(list(Path(tmp).iterdir()), [])

    def test_windows_sdk_opt_in_and_offline_verification(self):
        setup = runpy.run_path(str(api["GAME"] / "native/setup_windows.py"))
        with (
            tempfile.TemporaryDirectory() as tmp,
            patch.dict(setup["main"].__globals__, CACHE=Path(tmp)),
            patch("sys.argv", ["setup_windows.py"]),
            patch("sys.stdout", new_callable=io.StringIO) as info,
            patch("urllib.request.urlopen") as network,
        ):
            setup["main"]()
            self.assertIn("--accept-licenses", info.getvalue())
            for name, release in setup["SDKS"].items():
                self.assertIn(release.license, info.getvalue())
                with self.assertRaises(ValueError):
                    setup["verify"](name)
            self.assertEqual(list(Path(tmp).iterdir()), [])
            # Even a complete-looking directory is rejected if a file differs.
            dest = Path(tmp) / "hbao"
            dest.mkdir()
            release = setup["SDKS"]["hbao"]
            (dest / "SOURCE.txt").write_text(release.url)
            for name in release.files:
                path = dest / name
                path.parent.mkdir(exist_ok=True, parents=True)
                path.write_bytes(b"test")
            with self.assertRaises(ValueError):
                setup["verify"]("hbao")
            network.assert_not_called()

    def test_private_native_experiments(self):
        scenes = {
            58: "winhbao",
            217: "winxess",
            318: "xpresent",
            322: "vklatency",
            329: "windstorage",
        }
        with tempfile.TemporaryDirectory() as tmp:
            for n, scene in scenes.items():
                case = self.rows[n]
                self.assertEqual(case.scene, scene)
                self.assertEqual(
                    api["panels"]()[n].kind, "meter" if n >= 318 else "game"
                )
                with self.assertRaises(RuntimeError):
                    api["verify_native_output"](case, Path(tmp))
        names = {p.name for p in api["native_sources"](self.rows[217])}
        self.assertTrue(
            {"tram.glsl", "source.cpp", "source.comp", "storage.hpp"} <= names
        )
        self.assertIn(
            "coast.h", {p.name for p in api["native_sources"](self.rows[329])}
        )
        with patch("shutil.which", return_value=None), self.assertRaises(RuntimeError):
            api["private_display"]()

    def test_measured_native_results(self):
        def rows(n):
            name = api["measurement_path"](self.rows[n])
            with (api["MEDIA"] / name).open(encoding="ascii", newline="") as f:
                return list(csv.DictReader(f, delimiter="\t"))

        present = rows(318)
        self.assertEqual(len(present), 50)
        for mode in ("async", "sync"):
            trace = [r for r in present if r["mode"] == mode]
            self.assertEqual([int(r["picture"]) for r in trace], list(range(1, 26)))
            for field in ("elapsed_us", "virtual_refreshes"):
                values = [int(r[field]) for r in trace]
                self.assertEqual(values[0], 0)
                self.assertEqual(values, sorted(values))
                if mode == "sync" and field == "virtual_refreshes":
                    self.assertEqual(len(set(values)), 25)
        latency = rows(322)
        self.assertEqual(len(latency), 160)
        for mode in ("early", "late"):
            shots = []
            for rank in range(1, 6):
                trial = [
                    r
                    for r in latency
                    if r["mode"] == mode and int(r["trial_rank"]) == rank
                ]
                self.assertEqual([int(r["frame"]) for r in trial], list(range(16)))
                shots.append(int(trial[6]["input_to_gpu_end_us"]))
                for row in trial:
                    self.assertLessEqual(int(row["input_us"]), int(row["gpu_start_us"]))
                    self.assertLess(int(row["gpu_start_us"]), int(row["gpu_end_us"]))
                    self.assertEqual(
                        int(row["gpu_end_us"]) - int(row["input_us"]),
                        int(row["input_to_gpu_end_us"]),
                    )
                    self.assertGreater(float(row["draw_us"]), 0)
            self.assertEqual(shots, sorted(shots))
        storage = rows(329)
        self.assertEqual(len(storage), 10)
        self.assertEqual(
            {(row["mode"], int(row["run"])) for row in storage},
            {(mode, i) for mode in ("cpu", "gpu") for i in range(1, 6)},
        )
        sizes = set()
        for row in storage:
            path = int(row["path_flags"], 16) & 7
            self.assertIn(path, (4,) if row["mode"] == "cpu" else (1, 2))
            self.assertGreater(float(row["submit_to_fence_ms"]), 0)
            self.assertEqual(int(row["decoded_bytes"]), 2304 * 768 * 4)
            tiles = tuple(int(row[f"tile_{i}_compressed_bytes"]) for i in range(1, 13))
            self.assertEqual(sum(tiles), int(row["compressed_bytes"]))
            sizes.add(tiles)
        self.assertEqual(len(sizes), 1)

    def test_voxel_samples_and_checks(self):
        # Check work and output equivalence. A performance threshold would fail
        # on otherwise correct runs with a different GPU, driver or clock.
        reports = api["voxel_reports"]()
        published = api["MEDIA"] / "measurements"
        data = {}
        for n in range(584, 624):
            c = self.rows[n]
            self.assertEqual(c.scene, "voxel")
            data[n] = reports["validate"](published / f"{n}.tsv", n)
            visual = 598 <= n <= 610 or n in (618, 619)
            self.assertEqual(api["panels"]()[n].kind, "game" if visual else "meter")
        self.assertEqual(data[584]["value", "Quads"][1], data[585]["value", "Quads"][0])
        self.assertEqual(data[586]["value", "Rebuilt chunks"], (32, 2))
        self.assertEqual(data[588]["value", "Updates to finish"], (1, 4))
        self.assertEqual(data[610]["value", "Unpaired seam edges"][1], 0)
        self.assertEqual(data[612]["value", "API draw calls"][1], 1)
        self.assertEqual(data[622]["value", "Mismatched IDs"], (0, 0))
        self.assertEqual(data[623]["value", "Mesh uploads"][1], 0)
        valley = published / "valley"
        hub = (api["ROOT"] / "wiki/voxel/README.md").read_text()
        for n in range(1, 5):
            folder = valley if n == 1 else valley / f"run-{n}"
            reports["validate_tour"](folder, 73, 4)
            with (folder / "summary.tsv").open() as stream:
                rows = {r["side"]: r for r in csv.DictReader(stream, delimiter="\t")}
            line = next(line for line in hub.splitlines() if f"[Run {n}]" in line)
            for key, factor, unit in (
                ("median_gpu_draw_ms", 1000, "µs"),
                ("median_edit_wall_ms", 1, "ms"),
            ):
                a, b = (float(rows[s][key]) * factor for s in ("unit", "greedy"))
                self.assertIn(f"{a:.3f} → {b:.3f} {unit}", line)

    def test_reject_incomplete_or_changed_voxel_measurements(self):
        original = (api["MEDIA"] / "measurements/585.tsv").read_text()
        rows = original.splitlines()
        median = next(line for line in rows if "\tmedian\t" in line)
        sample = next(line for line in rows if "\t2\t" in line)
        validate = api["voxel_reports"]()["validate"]
        bad = [
            original.replace(median, median.rsplit("\t", 1)[0] + "\t0"),
            original.replace(sample + "\n", ""),
            original.replace(sample, sample.rsplit("\t", 1)[0] + "\tnan"),
            original.replace("585\t", "584\t", 1),
            original.replace("\tmax\t", "\tvalue\t", 1),
            "\n".join(rows[:-1]),
        ]
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "test.tsv"
            for text in bad:
                path.write_text(text)
                with self.assertRaises(ValueError):
                    validate(path, 585)

    def test_acoustic_pairs_and_measurements(self):
        reports = api["audio_reports"]()
        media = api["MEDIA"]
        controls = set()
        results = {}
        for n in range(624, 680):
            self.assertEqual(self.rows[n].scene, "acoustics")
            self.assertEqual(api["panels"]()[n].kind, "audio")
            self.assertEqual(self.rows[n].frames, 4 * api["FPS"])
            results[n] = reports["validate"](
                media / f"measurements/{n}.tsv", n, media / "audio"
            )
            a, b = [(media / f"audio/{n}-{side}.wav").read_bytes() for side in "ab"]
            if a == b:
                controls.add(n)
        self.assertEqual(controls, {675, 676, 678})
        self.assertEqual(results[624]["value", "Reachable sources"], (0, 1))
        self.assertEqual(results[625]["value", "Searches"], (1, 3))
        self.assertEqual(results[633]["value", "Final delay"], (0, 1000))
        self.assertEqual(results[649]["value", "Speaker layout"], (2, 6))
        self.assertEqual(results[675]["value", "Worker requests"], (0, 750))
        self.assertEqual(results[676]["value", "Chunks per edit"], (72, 2))
        self.assertEqual(results[677]["value", "Spatial voices"], (48, 4))

    def test_breach_changes_water_only_while_open(self):
        # Each slice is a quarter second. The repair includes a short filter fade.
        sections = []
        for side in "ab":
            path = api["MEDIA"] / f"audio/625-{side}.wav"
            with wave.open(str(path)) as clip:
                sections.append([clip.readframes(12000) for _ in range(16)])
        a, b = sections
        self.assertEqual(a[:4], b[:4])
        for i in range(4, 12):
            self.assertNotEqual(a[i], b[i])
        self.assertEqual(a[13:], b[13:])

    def test_acoustic_report_rejects_mixed_runs(self):
        reports = api["audio_reports"]()
        original = (api["MEDIA"] / "measurements/675.tsv").read_text()
        lines = original.splitlines()
        sample = next(line for line in lines if "\t750\t" in line)
        first = next(line for line in lines if "\tmedian\t" in line)
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "measurements.tsv"
            for bad in [
                original.replace(sample + "\n", ""),
                original.replace(first, first.rsplit("\t", 1)[0] + "\t-1"),
                original.replace("675\t", "676\t", 1),
                original.replace("Audio\tsha256\t", "Audio\tsha256\t0", 1),
            ]:
                path.write_text(bad)
                with self.assertRaises(ValueError):
                    reports["validate"](path, 675)

    def test_first_person_benchmark(self):
        reports = api["audio_reports"]()
        folder = api["MEDIA"] / "measurements/acoustics"
        summary = reports["validate_tour"](folder, 73, 2, 64)
        self.assertGreater(
            float(summary[0]["mean_voices"]), float(summary[1]["mean_voices"])
        )
        capacity = list(api["audio_capacity"](folder))
        self.assertEqual([row[0] for row in capacity], [32, 64, 128, 256, 512])
        for _, a, b, pa, pb in capacity:
            self.assertTrue(0 < a <= pa and 0 < b <= pb)
        loopback = runpy.run_path(
            str(api["GAME"] / "native/acoustics/loopback/runner.py")
        )
        loopback["validate"](folder)
        audio = []
        for s in "ab":
            wav = folder / f"{s}.wav"
            self.assertEqual(api["check_wav"](wav), (48000, 2, 1920000))
            with wave.open(str(wav)) as w:
                audio.append([w.readframes(192000) for _ in range(10)])
        for left, right in zip(*audio):
            self.assertNotEqual(left, right)
        self.assertTrue((folder / "route.mp4").stat().st_size > 0)

    def test_native_capture_inputs(self):
        for case in self.rows.values():
            paths = api["native_sources"](case)
            if not paths:
                continue
            self.assertIn("main.cpp", [p.name for p in paths])
            if case.scene in api["WINDOWS_SCENES"]:
                self.assertTrue(
                    {"windows_runner.py", "setup_windows.py"} <= {p.name for p in paths}
                )
                self.assertFalse(
                    any(p.suffix in {".lib", ".dll", ".exe"} for p in paths)
                )
            elif case.scene == "acoustics":
                self.assertTrue(
                    {
                        "audio.h",
                        "report.py",
                        "tour.cpp",
                        "route.cpp",
                        "valley.cpp",
                        "bench.cpp",
                        "paths.cpp",
                        "echoes.cpp",
                        "spatial.cpp",
                        "impacts.cpp",
                        "motion.cpp",
                        "nature.cpp",
                        "mix.cpp",
                        "frames.cpp",
                    }
                    <= {p.name for p in paths}
                )
            elif case.scene == "voxel":
                files = {p.name for p in paths}
                self.assertTrue(
                    {
                        "bench.cpp",
                        "valley.cpp",
                        "tour.cpp",
                        "transvoxel_tables.inc",
                        "report.py",
                        "gpu_geometry.cpp",
                        "terrain.cpp",
                    }
                    <= files
                )
                self.assertIn(
                    "#version 450 core",
                    (api["GAME"] / "native/voxel/valley.cpp").read_text(),
                )
                self.assertIn(
                    "glCompileShader",
                    (api["GAME"] / "native/voxel/bench.cpp").read_text(),
                )
            else:
                self.assertTrue(any(p.suffix in {".comp", ".frag"} for p in paths))
            self.assertIn(
                "BEACON_NATIVE_", (api["GAME"] / (case.scene + ".gd")).read_text()
            )
        self.assertIn(
            "inspect_frame.py", [p.name for p in api["native_sources"](self.rows[324])]
        )
        for key, frame in api["PREVIEW_FRAME"].items():
            self.assertTrue(0 <= frame < self.rows[key].frames)


if __name__ == "__main__":
    unittest.main()
