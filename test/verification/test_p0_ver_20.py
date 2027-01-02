"""Checks the P0-VER-20 verification record and UNVERIFIED row UNV-C07."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DOC = ROOT / "docs/build/verification/P0-VER-20.md"
UNVERIFIED = ROOT / "docs/build/UNVERIFIED.md"


class RecordTest(unittest.TestCase):
    def setUp(self):
        self.assertTrue(DOC.is_file(), f"missing {DOC}")
        self.doc = DOC.read_text(encoding="utf-8")

    def test_starts_with_charter(self):
        self.assertTrue(self.doc.startswith("charter: v2"))

    def test_records_required_content(self):
        for needle in ["## Candidates", "Licence", "Last release", "Xhosa coverage", "## Search log", "## Verdict"]:
            self.assertIn(needle, self.doc)

    def test_citations_point_at_existing_lines(self):
        cites = re.findall(r"`([\w./-]+\.(?:dart|yaml|md|json|arb)):(\d+)`", self.doc)
        self.assertTrue(cites)
        for path, line in cites:
            target = ROOT / path
            self.assertTrue(target.is_file(), path)
            self.assertLessEqual(int(line), len(target.read_text(encoding="utf-8").splitlines()), path)

    def test_unverified_row_updated(self):
        rows = [r for r in UNVERIFIED.read_text(encoding="utf-8").splitlines() if r.startswith("| UNV-C07 |")]
        self.assertEqual(len(rows), 1)
        for needle in ["docs/build/verification/P0-VER-20.md", "P0-VER-20", "Search log"]:
            self.assertIn(needle, rows[0])

    def test_search_log_is_capped_at_ten(self):
        log = re.findall(r"^\| S(\d+) \|", self.doc, re.M)
        self.assertTrue(1 <= len(log) <= 10)

    def test_each_candidate_has_licence_date_and_coverage(self):
        table = self.doc.split("## Candidates")[1].split("\n## ")[0]
        rows = [r for r in table.splitlines() if r.startswith("|")][2:]
        self.assertTrue(rows)
        for r in rows:
            cells = [c.strip() for c in r.strip("|").split("|")]
            self.assertGreaterEqual(len(cells), 4)
            self.assertTrue(all(cells), r)


if __name__ == "__main__":
    unittest.main()
