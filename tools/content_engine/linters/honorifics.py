"""Honorific register lint driven by the kit's honorifics list (P4-052).

``kit["honorifics"]`` maps each register to its forms, either directly
(``{"elder": "ẹ", "peer": ["o"]}``) or under ``registers``::

    registers:
      hlonipha: {allowed: [...], forbidden: [...]}

A form is disallowed in a register when that register forbids it, or when
another register lists it and this one does not allow it. No forms are
built in: a kit without enumerated forms fails closed.

Each register that is checked must disallow at least one form, through its
own ``forbidden`` list or through another register's forms. A kit such as
``{"elder": "ẹ"}`` or ``{"register": "hlonipha", "forms": [...]}`` disallows
nothing, so it fails with HONORIFIC_FORMS_MISSING. For a single register use
``{"register": "hlonipha", "forms": {"allowed": [...], "forbidden": [...]}}``.
"""

from __future__ import annotations

import unicodedata
from collections.abc import Mapping, Sequence
from dataclasses import dataclass
from typing import Any

from tools.content_engine.linters.types import LintResult, Span

RULE_HONORIFIC = "HONORIFIC_REGISTER"
RULE_MISMATCH = "HONORIFIC_MISMATCH"
RULE_FORMS_MISSING = "HONORIFIC_FORMS_MISSING"
RULE_REGISTER_MISSING = "HONORIFIC_REGISTER_MISSING"
RULE_REGISTER_UNKNOWN = "HONORIFIC_REGISTER_UNKNOWN"

# respect_sensitive is the key used by assets/data/units/register.
RESPECT_FLAGS = ("respect_sensitive_unit", "respect_sensitive")

# Keys of the shipped placeholder shape: {status} or {register, forms}.
_META_KEYS = frozenset({"status", "register", "forms"})
_SPEC_KEYS = frozenset({"allowed", "forbidden"})
_TONE_MARKS = frozenset({"\u0300", "\u0301", "\u0302", "\u0304", "\u030c"})
_JOINERS = frozenset("-'\u2019")


def is_respect_sensitive(record: Mapping[str, Any]) -> bool:
    """Return whether an item or unit is flagged respect-sensitive.

    Raises ValueError for a non-boolean flag so a typo cannot skip review.
    """
    flagged = False
    for key in RESPECT_FLAGS:
        value = record.get(key)
        if value is None:
            continue
        if not isinstance(value, bool):
            raise ValueError(f"{key} must be a boolean")
        flagged = flagged or value
    return flagged


def _is_word_char(char: str) -> bool:
    return char.isalnum() or unicodedata.category(char).startswith("M")


def _tokens(text: str) -> list[tuple[str, int, int]]:
    """Split into (casefolded NFC token, start, end) with offsets in ``text``."""
    out: list[tuple[str, int, int]] = []
    i, n = 0, len(text)
    while i < n:
        if not _is_word_char(text[i]):
            i += 1
            continue
        start = i
        while i < n and (
            _is_word_char(text[i])
            or (text[i] in _JOINERS and i + 1 < n and _is_word_char(text[i + 1]))
        ):
            i += 1
        out.append((unicodedata.normalize("NFC", text[start:i].casefold()), start, i))
    return out


def _strip_tone(token: str) -> str:
    kept = "".join(c for c in unicodedata.normalize("NFD", token) if c not in _TONE_MARKS)
    return unicodedata.normalize("NFC", kept)


@dataclass(frozen=True)
class _Form:
    tokens: tuple[str, ...]
    toned: bool

    def matches(self, words: Sequence[str], at: int) -> bool:
        window = words[at:at + len(self.tokens)]
        if not self.toned:
            window = [_strip_tone(w) for w in window]
        return tuple(window) == self.tokens


def _forms(raw: object, where: str) -> frozenset[_Form]:
    if raw is None:
        return frozenset()
    if isinstance(raw, str):
        raw = [raw]
    if not isinstance(raw, Sequence):
        raise ValueError(f"{where} must be a string or a list of strings")
    forms = set()
    for entry in raw:
        if not isinstance(entry, str):
            raise ValueError(f"{where} entries must be strings")
        tokens = tuple(t for t, _, _ in _tokens(entry))
        if not tokens:
            raise ValueError(f"{where} entries must contain a word")
        forms.add(_Form(tokens, any(_strip_tone(t) != t for t in tokens)))
    return frozenset(forms)


def _name(raw: object) -> str:
    if not isinstance(raw, str) or not raw.strip():
        raise ValueError("register names must be non-empty strings")
    return raw.strip().casefold()


def _registers(section: object) -> dict[str, tuple[frozenset[_Form], frozenset[_Form]]]:
    """Parse the kit section into {register: (allowed, forbidden)}."""
    if section is None or (isinstance(section, Sequence) and not isinstance(section, str)):
        # A flat list names no register, so it cannot decide a mismatch.
        return {}
    if not isinstance(section, Mapping):
        raise ValueError("kit.honorifics must be a mapping")
    if "registers" in section:
        table = section["registers"]
        if not isinstance(table, Mapping):
            raise ValueError("kit.honorifics.registers must be a mapping")
    elif _META_KEYS & set(section):
        forms = section.get("forms")
        if forms is None or isinstance(forms, str):
            return {}
        table = {section.get("register"): forms}
    else:
        table = section

    parsed = {}
    for key, spec in table.items():
        name = _name(key)
        where = f"kit.honorifics.{name}"
        if isinstance(spec, Mapping):
            unknown = set(spec) - _SPEC_KEYS
            if unknown:
                raise ValueError(f"{where} has unknown keys: {sorted(map(str, unknown))}")
            allowed = _forms(spec.get("allowed"), f"{where}.allowed")
            forbidden = _forms(spec.get("forbidden"), f"{where}.forbidden")
        else:
            allowed, forbidden = _forms(spec, where), frozenset()
        if allowed & forbidden:
            raise ValueError(f"{where} both allows and forbids the same form")
        if allowed or forbidden:
            parsed[name] = (allowed, forbidden)
    return parsed


def _best(forms: frozenset[_Form], words: Sequence[str], at: int) -> tuple[int, bool]:
    """Rank of the most specific match: longest first, then tone-marked."""
    return max(((len(f.tokens), f.toned) for f in forms if f.matches(words, at)), default=(0, False))


def lint_honorifics(item: Mapping[str, Any], kit: Mapping[str, Any]) -> LintResult:
    """Fail on the first form in ``item["text"]`` that ``item["register"]`` disallows.

    Items with no register pass unless they are respect-sensitive. A kit form
    written without tone marks matches any tone. Raises ValueError on malformed
    input; ``run_linters`` records that as LINT_ERROR.
    """
    item_id = item["id"]
    sensitive = is_respect_sensitive(item)
    register = item.get("register")
    if register is None:
        if sensitive:
            return LintResult(item_id, RULE_REGISTER_MISSING, Span(0, 0), "fail")
        return LintResult(item_id, RULE_HONORIFIC, Span(0, 0), "pass")
    name = _name(register)

    text = item.get("text")
    if not isinstance(text, str) or not text.strip():
        raise ValueError("item.text must be a non-empty string")

    registers = _registers(kit.get("honorifics"))
    if not registers:
        return LintResult(item_id, RULE_FORMS_MISSING, Span(0, 0), "fail")
    if name not in registers:
        return LintResult(item_id, RULE_REGISTER_UNKNOWN, Span(0, 0), "fail")

    allowed, forbidden = registers[name]
    elsewhere = frozenset().union(*(a for other, (a, _) in registers.items() if other != name))
    disallowed = forbidden | (elsewhere - allowed)
    if not disallowed:
        return LintResult(item_id, RULE_FORMS_MISSING, Span(0, 0), "fail")

    tokens = _tokens(text)
    words = [t for t, _, _ in tokens]
    at = 0
    while at < len(words):
        good, bad = _best(allowed, words, at), _best(disallowed, words, at)
        if bad > good:
            span = Span(tokens[at][1], tokens[at + bad[0] - 1][2])
            return LintResult(item_id, RULE_MISMATCH, span, "fail")
        at += max(good[0], 1)
    return LintResult(item_id, RULE_HONORIFIC, Span(0, 0), "pass")
