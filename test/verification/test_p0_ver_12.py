"""Checks the P0-VER-12 verification record and UNVERIFIED row UNV-E12."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DOC = ROOT / "docs/build/verification/P0-VER-12.md"
UNVERIFIED = ROOT / "docs/build/UNVERIFIED.md"


class RecordTest(unittest.TestCase):
    def setUp(self):
        self.assertTrue(DOC.is_file(), f"missing {DOC}")
        self.doc = DOC.read_text(encoding="utf-8")

    def test_starts_with_charter(self):
        self.assertTrue(self.doc.startswith("charter: v2"))

    def test_records_required_content(self):
        for needle in ["lib/screens/splash/splash_screen_material3.dart:", "lib/screens/loading/dynamic_loading_screen.dart:", "Learner-useful"]:
            self.assertIn(needle, self.doc)

    def test_citations_point_at_existing_lines(self):
        cites = re.findall(r"`([\w./-]+\.(?:dart|yaml|md|json|arb)):(\d+)`", self.doc)
        self.assertTrue(cites)
        for path, line in cites:
            target = ROOT / path
            self.assertTrue(target.is_file(), path)
            self.assertLessEqual(int(line), len(target.read_text(encoding="utf-8").splitlines()), path)

    def test_unverified_row_updated(self):
        rows = [r for r in UNVERIFIED.read_text(encoding="utf-8").splitlines() if r.startswith("| UNV-E12 |")]
        self.assertEqual(len(rows), 1)
        for needle in ["docs/build/verification/P0-VER-12.md", "**Verified (P0-VER-12)**"]:
            self.assertIn(needle, rows[0])


if __name__ == "__main__":
    unittest.main()
