"""P1-041: commercial replacements for non-commercial TTS and MT."""
import unittest
from pathlib import Path

ADR = Path(__file__).resolve().parents[2] / "docs/build/adr/ADR-042-commercial-tts-mt.md"


class CommercialReplacements(unittest.TestCase):
    def setUp(self):
        self.text = ADR.read_text(encoding="utf-8")
        self.rows = [l for l in self.text.splitlines() if l.startswith("|")]

    def test_each_named_provider_has_a_need_licence_and_citation(self):
        for name in ("Intron", "Spitch", "Azure TTS", "Custom isiXhosa voice",
                     "Google Cloud Translation", "Azure Translator", "MADLAD-400"):
            rows = [r for r in self.rows if name in r.split("|")[2]]
            self.assertTrue(rows, name)
            cells = [c.strip() for c in rows[0].split("|")[1:-1]]
            self.assertTrue(all(cells), name)
            self.assertIn("§", cells[-1])

    def test_excluded_models_stay_excluded(self):
        for name in ("MMS-TTS", "XTTS-v2", "NLLB", "scraper"):
            self.assertIn(name, self.text.split("## Excluded")[1])


if __name__ == "__main__":
    unittest.main()
