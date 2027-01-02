#!/usr/bin/env python3
"""Append new strings to app_en.arb, app_fr.arb and app_ar.arb.

Usage: add_strings.py STRINGS.json
STRINGS.json: {"key": {"en": "...", "fr": "...", "ar": "...", "note": "...", "int": ["count"]}}

Existing lines are left untouched. A key already present with the same text is
skipped, so the script can be rerun. Run `flutter gen-l10n` afterwards.
"""
import json
import re
import sys
from pathlib import Path

ARB = Path(__file__).resolve().parents[2] / "lib" / "l10n"
LOCALES = ("en", "fr", "ar")
PLACEHOLDER = re.compile(r"\{(\w+)\}")


def append(locale, strings):
    path = ARB / f"app_{locale}.arb"
    text = path.read_text(encoding="utf-8")
    old = json.loads(text)
    lines = []
    for key, entry in strings.items():
        value = entry[locale]
        names = list(dict.fromkeys(PLACEHOLDER.findall(entry["en"])))
        if set(names) != set(PLACEHOLDER.findall(value)):
            sys.exit(f"{key}: placeholders differ in {locale}")
        if key in old:
            if old[key] != value:
                sys.exit(f"{key}: already exists in {locale} with other text")
            continue
        lines.append(f"  {json.dumps(key)}: {json.dumps(value, ensure_ascii=False)}")
        if locale == "en":
            meta = {"description": entry.get("note", "UI string.")}
            if names:
                ints = set(entry.get("int", []))
                meta["placeholders"] = {n: {"type": "int" if n in ints else "String"} for n in names}
            lines.append(f'  "@{key}": {json.dumps(meta, ensure_ascii=False)}')
    if lines:
        end = text.rstrip().rfind("}")
        path.write_text(text[:end].rstrip() + ",\n" + ",\n".join(lines) + "\n}\n", encoding="utf-8")


def main():
    strings = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    for key, entry in strings.items():
        missing = [loc for loc in LOCALES if not entry.get(loc)]
        if missing:
            sys.exit(f"{key}: missing {missing}")
        if "—" in "".join(entry[loc] for loc in LOCALES):
            sys.exit(f"{key}: em dash is not allowed in UI copy")
    for locale in LOCALES:
        append(locale, strings)


if __name__ == "__main__":
    main()
