#!/usr/bin/env python3
"""Print card counts per phase and RTM counts as Markdown for STATE.md."""
import collections
import csv
import re
from pathlib import Path

BUILD = Path(__file__).resolve().parents[2] / "docs" / "build"
TSV = BUILD.parent / "plan" / "CARD_STATUS.tsv"
COLS = ["Done", "Ready", "Partial", "Draft", "Blocked-External"]


def main():
    partial = {c[0] for c in (l.split("\t") for l in TSV.read_text(encoding="utf-8").splitlines()) if c[1:2] == ["Partial"]}
    table = collections.defaultdict(collections.Counter)
    for p in (BUILD / "cards").rglob("*.yaml"):
        text = p.read_text(encoding="utf-8")
        phase = re.search(r"^phase: *(\S+)", text, re.M).group(1)
        status = re.search(r"^status: *(\S+)", text, re.M).group(1)
        if status == "Draft" and p.stem in partial:
            status = "Partial"
        table[phase][status] += 1
        table["All"][status] += 1
    print("| Phase | " + " | ".join(COLS) + " |")
    print("|---" * (len(COLS) + 1) + "|")
    for phase in sorted(table, key=lambda k: 99 if k == "All" else int(k[1:])):
        print(f"| {phase} | " + " | ".join(str(table[phase][c]) for c in COLS) + " |")
    with (BUILD / "RTM.csv").open(encoding="utf-8", newline="") as fh:
        rtm = collections.Counter(r["status"] for r in csv.DictReader(fh))
    print(f"\nRTM: {sum(rtm.values())} rows, " + ", ".join(f"{v} {k}" for k, v in rtm.most_common()) + ".")


if __name__ == "__main__":
    main()
