"""P1-004: the secrets manager ADR covers every required point."""
import unittest
from pathlib import Path

ADR = Path(__file__).resolve().parents[2] / "docs/build/adr/ADR-041-secrets-manager.md"


class SecretsManagerAdr(unittest.TestCase):
    def test_records_choice_comparison_and_sign_off(self):
        text = ADR.read_text(encoding="utf-8")
        for phrase in ("Accepted (Tope)", "D27", "2026-10-23", "Cost", "Rotation", "CI", "Workload Identity"):
            self.assertIn(phrase, text)
        for option in ("Doppler", "1Password", "GCP Secret Manager"):
            rows = [l for l in text.splitlines() if l.startswith(f"| {option}")]
            self.assertEqual(len(rows), 1, option)
            self.assertIn("$", rows[0])


if __name__ == "__main__":
    unittest.main()
