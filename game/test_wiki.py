"""Exercise every Markdown substitution in memory. No image encoding or game startup."""

import io
import re
import runpy
import tempfile
import unittest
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
            changes[c.id] = c, Path(c.key + "." + suffix), meta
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

    def test_native_capture_inputs(self):
        for case in self.rows.values():
            paths = api["native_sources"](case)
            if not paths:
                continue
            self.assertIn("main.cpp", [p.name for p in paths])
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
