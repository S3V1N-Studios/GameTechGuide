"""Exercise every Markdown substitution in memory. No image encoding or game startup."""

import runpy
import unittest
from pathlib import Path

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
            meta = {"source": c.scene, "frames": 2 if suffix == "gif" else 1, "note": c.method}
            changes[c.id] = c, Path(c.key + "." + suffix), meta
        return api["documents"](docs, changes)

    def test_markdown_replacement(self):
        for ext in ["png", "gif"]:
            copy = dict(self.original)
            copy.update(self.simulate(copy, self.rows.values(), ext))
            self.assertEqual({}, self.simulate(copy, self.rows.values(), ext))
            for doc, body in copy.items():
                self.assertEqual(body.count("<!-- capture "), len(list(api["LINK"].finditer(body))))
                self.assertEqual(body.count("<!-- capture "), body.count("<!-- /capture -->"))
                for m in api["LINK"].finditer(body):
                    self.assertEqual(m[4], ext)
                    self.assertEqual((doc.parent / m[2]).resolve(), api["MEDIA"])
                self.assertEqual(
                    body.count('<a name="item-'), self.original[doc].count('<a name="item-')
                )

    def test_partial_update(self):
        updated = self.simulate(self.original, [self.rows[520], self.rows[521]])
        for p, body in updated.items():
            for number in ["520", "521"]:
                if f"comparisons/{number}." in self.original[p]:
                    self.assertIn(f"comparisons/{number}.gif", body)
                    self.assertEqual(body.count(f"<!-- capture {number} -->"), 1)
        for p in self.original:
            if (
                "comparisons/520." not in self.original[p]
                and "comparisons/521." not in self.original[p]
            ):
                self.assertNotIn(p, updated)


if __name__ == "__main__":
    unittest.main()
