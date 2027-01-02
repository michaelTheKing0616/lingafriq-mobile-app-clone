"""Checks the P0-VER-10 verification record and UNVERIFIED row UNV-E10."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DOC = ROOT / "docs/build/verification/P0-VER-10.md"
UNVERIFIED = ROOT / "docs/build/UNVERIFIED.md"


class RecordTest(unittest.TestCase):
    def setUp(self):
        self.assertTrue(DOC.is_file(), f"missing {DOC}")
        self.doc = DOC.read_text(encoding="utf-8")

    def test_starts_with_charter(self):
        self.assertTrue(self.doc.startswith("charter: v2"))

    def test_records_required_content(self):
        for needle in ["Verification", "Safeguarding", "Payment", "ABSENT", "P9", "lib/services/community/micro_mentor_service.dart:"]:
            self.assertIn(needle, self.doc)

    def test_citations_point_at_existing_lines(self):
        cites = re.findall(r"`([\w./-]+\.(?:dart|yaml|md|json|arb)):(\d+)`", self.doc)
        self.assertTrue(cites)
        for path, line in cites:
            target = ROOT / path
            self.assertTrue(target.is_file(), path)
            self.assertLessEqual(int(line), len(target.read_text(encoding="utf-8").splitlines()), path)

    def test_unverified_row_updated(self):
        rows = [r for r in UNVERIFIED.read_text(encoding="utf-8").splitlines() if r.startswith("| UNV-E10 |")]
        self.assertEqual(len(rows), 1)
        for needle in ["docs/build/verification/P0-VER-10.md", "P0-VER-10", "G9"]:
            self.assertIn(needle, rows[0])

    def test_each_absent_item_blocks_minors_at_p9_gate(self):
        rows = [r for r in self.doc.splitlines() if "ABSENT" in r]
        self.assertTrue(rows)
        for r in rows:
            self.assertIn("G9", r)
            self.assertIn("blocker for minors", r)


if __name__ == "__main__":
    unittest.main()
