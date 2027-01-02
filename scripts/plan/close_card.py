#!/usr/bin/env python3
"""Record a card outcome in its YAML, CARD_STATUS.tsv, LEDGER.csv and RTM.csv.

Usage:
  close_card.py CARD_ID STATUS --evidence "path or note" [--evidence ...] [--note "..."] [--role build]
  close_card.py --batch FILE.json   # [{"id","status","evidence":[...],"note","role","tsv"}]
  `tsv` optionally overrides the CARD_STATUS.tsv value, e.g. "Partial".
  close_card.py --sync-rtm

Only `status` and the `evidence` block of a card are rewritten, so comments
and formatting elsewhere in the file survive.
"""
import argparse
import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BUILD = ROOT / "docs" / "build"
CARDS = BUILD / "cards"
LEDGER = BUILD / "LEDGER.csv"
RTM = BUILD / "RTM.csv"
TSV = ROOT / "docs" / "plan" / "CARD_STATUS.tsv"
MODEL = "grok-5"
STATUS_RE = re.compile(r"^status: *(\S+)[ \t]*$", re.M)
EVIDENCE_RE = re.compile(r"^evidence:\n(?:[- ] .*\n?)*", re.M)
ALLOWED = {"Done", "Blocked-External", "Ready", "Draft", "Review"}


def index():
    return {p.stem: p for p in CARDS.rglob("*.yaml")}


def set_card(path, status, evidence):
    text = EVIDENCE_RE.sub("", path.read_text(encoding="utf-8"))
    if not STATUS_RE.search(text):
        raise ValueError(f"{path}: no status line")
    block = f"status: {status}"
    if evidence:
        block += "\nevidence:" + "".join(f"\n- {json.dumps(e, ensure_ascii=False)}" for e in evidence)
    path.write_text(STATUS_RE.sub(lambda _: block, text, count=1), encoding="utf-8")


def sync_tsv(updates):
    if not TSV.exists():
        return
    lines = TSV.read_text(encoding="utf-8").splitlines()
    for i, line in enumerate(lines):
        cols = line.split("\t")
        if cols[0] in updates and len(cols) > 1:
            cols[1] = updates[cols[0]]
            lines[i] = "\t".join(cols)
    TSV.write_text("\n".join(lines) + "\n", encoding="utf-8")


def sync_rtm(cards):
    """A row is Verified-Done when every owning card is Done.

    External cards stay Blocked-External in YAML by rule, so their real state
    is read from EXTERNAL.md.
    """
    status = {}
    for cid, p in cards.items():
        m = STATUS_RE.search(p.read_text(encoding="utf-8"))
        if m:
            status[cid] = m.group(1)
    for line in (BUILD / "EXTERNAL.md").read_text(encoding="utf-8").splitlines():
        cols = [c.strip() for c in line.strip().strip("|").split("|")]
        if cols[0] in status and cols[-1] in ("Done", "Resolved"):
            status[cols[0]] = "Done"
    with RTM.open(encoding="utf-8", newline="") as fh:
        reader = csv.DictReader(fh)
        fields, rows = reader.fieldnames, list(reader)
    changed = 0
    for r in rows:
        owners = [status.get(c) for c in r["card_ids"].split(";") if c]
        if not owners or r["status"] == "Waived-by-Tope":
            continue
        if r["status"] not in ("Mapped", "Verified-Done", "Blocked-External"):
            continue
        new = "Mapped"
        if all(s == "Done" for s in owners):
            new = "Verified-Done"
        elif all(s in ("Done", "Blocked-External") for s in owners):
            new = "Blocked-External"
        if new != r["status"]:
            r["status"] = new
            changed += 1
    with RTM.open("w", encoding="utf-8", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=fields)
        w.writeheader()
        w.writerows(rows)
    return changed


def main(argv):
    ap = argparse.ArgumentParser()
    ap.add_argument("card", nargs="?")
    ap.add_argument("status", nargs="?")
    ap.add_argument("--evidence", action="append", default=[])
    ap.add_argument("--note", default="")
    ap.add_argument("--role", default="build")
    ap.add_argument("--batch")
    ap.add_argument("--sync-rtm", action="store_true")
    a = ap.parse_args(argv)
    cards = index()
    items = []
    if a.batch:
        items = json.loads(Path(a.batch).read_text(encoding="utf-8"))
    elif a.card:
        items = [{"id": a.card, "status": a.status, "evidence": a.evidence, "note": a.note, "role": a.role}]
    elif not a.sync_rtm:
        ap.error("give a card, --batch or --sync-rtm")
    for it in items:
        if it["id"] not in cards:
            ap.error(f"unknown card {it['id']}")
        if it["status"] not in ALLOWED:
            ap.error(f"bad status {it['status']}")
        if it["status"] == "Done" and not it.get("evidence"):
            ap.error(f"{it['id']}: Done needs evidence")
    raw = LEDGER.read_bytes()
    with LEDGER.open("a", encoding="utf-8", newline="") as fh:
        if raw and not raw.endswith(b"\n"):
            fh.write("\r\n")
        w = csv.writer(fh)
        for it in items:
            set_card(cards[it["id"]], it["status"], it.get("evidence", []))
            outcome = {"Done": "pass", "Blocked-External": "blocked"}.get(it["status"], it["status"].lower())
            note = it.get("note") or "; ".join(it.get("evidence", [])[:2])
            w.writerow([it["id"], it.get("role", "build"), "T4", MODEL, "n/a", "n/a", 1, outcome, note])
    sync_tsv({it["id"]: it.get("tsv") or it["status"] for it in items
              if it.get("tsv") or it["status"] in ("Done", "Blocked-External")})
    print(f"{len(items)} cards updated, {sync_rtm(cards)} RTM rows changed")


if __name__ == "__main__":
    main(sys.argv[1:])
