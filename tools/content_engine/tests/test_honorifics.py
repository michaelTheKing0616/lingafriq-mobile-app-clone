"""Honorific register lint and respect-sensitive routing (P4-052)."""

from __future__ import annotations

import sys
import unicodedata
from pathlib import Path
from typing import Any

import pytest
import yaml

_REPO_ROOT = Path(__file__).resolve().parents[3]
if str(_REPO_ROOT) not in sys.path:
    sys.path.insert(0, str(_REPO_ROOT))

from tools.content_engine.linters.honorifics import lint_honorifics  # noqa: E402
from tools.content_engine.linters.runner import run_linters  # noqa: E402
from tools.content_engine.pipeline.highrisk import (  # noqa: E402
    TAG_HONORIFIC,
    HighRiskError,
    detect_high_risk_tags,
    route_unit_items,
    run_highrisk_routing_stage,
)
from tools.content_engine.pipeline.publish import publish_item  # noqa: E402
from tools.content_engine.pipeline.routing import RoutingError, run_routing_stage  # noqa: E402

# Fixture forms only; real forms come from a linguist-reviewed kit.
_YO_KIT = {"honorifics": {"elder": "ẹ", "peer": ["ọ"]}}
_ZU_KIT = {
    "honorifics": {
        "register": "hlonipha",
        "registers": {
            "hlonipha": {"allowed": ["fixture-respect"], "forbidden": ["avoided", "avoided phrase"]},
        },
    }
}


def _item(text: str, register: str | None = "elder", **extra: Any) -> dict[str, Any]:
    item = {"id": "i1", "text": text, **extra}
    if register is not None:
        item["register"] = register
    return item


def _scored(value: float = 0.95, **extra: Any) -> dict[str, Any]:
    names = ("lexicon_coverage", "tone_agreement", "cross_model_naturalness",
             "backtranslation_similarity", "linter_results", "citation_entailment")
    return {"source_tier": "licensed_dictionary_or_pd", "features": dict.fromkeys(names, value), **extra}


def test_disallowed_yoruba_form_fails_with_span() -> None:
    result = lint_honorifics(_item("Báwo ni, Ọ?"), _YO_KIT)
    assert (result.status, result.rule_id) == ("fail", "HONORIFIC_MISMATCH")
    assert (result.span.start, result.span.end) == (9, 10)


def test_allowed_form_passes() -> None:
    assert lint_honorifics(_item("Ẹ kú àárọ̀"), _YO_KIT).status == "pass"


def test_untoned_kit_form_matches_toned_and_decomposed_text() -> None:
    text = unicodedata.normalize("NFD", "ọ́ lọ")
    result = lint_honorifics(_item(text), _YO_KIT)
    assert result.rule_id == "HONORIFIC_MISMATCH"
    assert text[result.span.start:result.span.end] == text.split()[0]


def test_toned_kit_form_matches_only_that_tone() -> None:
    kit = {"honorifics": {"elder": "ẹ", "peer": "ó"}}
    assert lint_honorifics(_item("ò"), kit).status == "pass"
    assert lint_honorifics(_item("ó"), kit).status == "fail"


def test_form_inside_a_longer_word_is_ignored() -> None:
    assert lint_honorifics(_item("ọmọ lọ"), _YO_KIT).status == "pass"


@pytest.mark.parametrize("text", ["Sawubona avoided", "sawubona, Avoided  phrase"])
def test_forbidden_hlonipha_form_fails(text: str) -> None:
    assert lint_honorifics(_item(text, "hlonipha"), _ZU_KIT).rule_id == "HONORIFIC_MISMATCH"


def test_allowed_phrase_covers_shorter_disallowed_form() -> None:
    kit = {"honorifics": {"elder": ["ẹ kú"], "peer": ["kú"]}}
    assert lint_honorifics(_item("Ẹ kú àárọ̀"), kit).status == "pass"


def test_shared_form_is_allowed() -> None:
    kit = {"honorifics": {"elder": ["ẹ"], "peer": ["ẹ", "ọ"]}}
    assert lint_honorifics(_item("ẹ"), kit).status == "pass"


@pytest.mark.parametrize("kit", [{}, {"honorifics": {}}, {"honorifics": ["ẹ"]},
                                 {"honorifics": {"status": "not enumerated in §3.3"}}])
def test_missing_kit_forms_fail_closed(kit: dict[str, Any]) -> None:
    result = lint_honorifics(_item("ẹ"), kit)
    assert (result.status, result.rule_id) == ("fail", "HONORIFIC_FORMS_MISSING")


@pytest.mark.parametrize("section", [
    {"elder": "ẹ"},
    {"register": "elder", "forms": ["ẹ"]},
    {"registers": {"elder": {"allowed": ["ẹ"]}}},
    {"elder": ["ẹ"], "peer": ["ẹ"]},
])
def test_register_that_disallows_nothing_fails_closed(section: dict[str, Any]) -> None:
    result = lint_honorifics(_item("ọ"), {"honorifics": section})
    assert (result.status, result.rule_id) == ("fail", "HONORIFIC_FORMS_MISSING")


def test_shipped_zulu_kit_fails_closed() -> None:
    path = Path(__file__).resolve().parents[1] / "kits/zu/kit.yaml"
    kit = yaml.safe_load(path.read_text(encoding="utf-8"))
    assert lint_honorifics(_item("sawubona", "hlonipha"), kit).rule_id == "HONORIFIC_FORMS_MISSING"


def test_unknown_register_fails() -> None:
    assert lint_honorifics(_item("ẹ", "king"), _YO_KIT).rule_id == "HONORIFIC_REGISTER_UNKNOWN"


def test_respect_sensitive_item_needs_a_register() -> None:
    result = lint_honorifics(_item("ẹ", None, respect_sensitive_unit=True), _YO_KIT)
    assert result.rule_id == "HONORIFIC_REGISTER_MISSING"


def test_item_without_register_is_not_checked() -> None:
    assert lint_honorifics(_item("ọ", None), {}).status == "pass"


@pytest.mark.parametrize("item,kit", [
    (_item(""), _YO_KIT),
    (_item("ẹ"), {"honorifics": {"elder": [3]}}),
    (_item("ẹ"), {"honorifics": {"registers": {"elder": {"allowed": ["ẹ"], "forbidden": ["ẹ"]}}}}),
])
def test_invalid_input_raises(item: dict[str, Any], kit: dict[str, Any]) -> None:
    with pytest.raises(ValueError):
        lint_honorifics(item, kit)


def test_runs_through_the_shared_linter_runner() -> None:
    [mismatch] = run_linters(_item("ọ"), _YO_KIT, (lint_honorifics,))
    [invalid] = run_linters(_item(""), _YO_KIT, (lint_honorifics,))
    assert mismatch.rule_id == "HONORIFIC_MISMATCH"
    assert invalid.status == "LINT_ERROR"


@pytest.mark.parametrize("flag", ["respect_sensitive_unit", "respect_sensitive"])
def test_respect_flag_tags_item(flag: str) -> None:
    assert detect_high_risk_tags({flag: True}) == [TAG_HONORIFIC]
    assert detect_high_risk_tags({flag: False}) == []


def test_non_boolean_flag_is_rejected() -> None:
    with pytest.raises(HighRiskError):
        detect_high_risk_tags({"respect_sensitive_unit": "true"})


def _assert_linguist(decision: dict[str, Any]) -> None:
    assert decision["route"] == "linguist"
    assert decision["queue"] == "linguist"
    assert decision["can_publish"] is False
    assert decision["publish_label"] is None


def test_every_item_in_respect_sensitive_unit_routes_to_linguist() -> None:
    items = [_scored(0.99), _scored(0.8), _scored(0.1), _scored(respect_sensitive_unit=False)]
    decisions = route_unit_items({"respect_sensitive_unit": True, "items": items})
    assert len(decisions) == len(items)
    for decision in decisions:
        _assert_linguist(decision)


def test_failed_lint_in_respect_unit_keeps_reason_and_routes_to_linguist() -> None:
    decision = run_highrisk_routing_stage(
        _scored(respect_sensitive_unit=True), lint_stage={"status": "fail"})
    _assert_linguist(decision)
    assert decision["reject_reason"] == "hard_linter_failure"


def test_ordinary_unit_can_still_auto_publish() -> None:
    assert route_unit_items({"items": [_scored()]})[0]["route"] == "publish_beta"


def test_direct_routing_and_publish_cannot_auto_publish() -> None:
    item = _scored(respect_sensitive_unit=True)
    _assert_linguist(run_routing_stage(item, high_risk_tags=[]))
    stale = {"route": "publish_beta", "can_publish": True, "publish_label": "Beta", "high_risk_tags": []}
    with pytest.raises(HighRiskError):
        publish_item(item, routing_stage=stale)


def test_reviewed_respect_item_can_publish() -> None:
    item = _scored(respect_sensitive_unit=True, approved=True)
    published = publish_item(item, routing_stage=run_routing_stage(item),
                             reviewer_id="linguist-1", quality_label="Reviewed")
    assert published["high_risk_tags"] == [TAG_HONORIFIC]


def test_specific_toned_prohibition_beats_untoned_allowance() -> None:
    kit = {"honorifics": {"registers": {"elder": {"allowed": ["o"], "forbidden": ["ó"]}}}}
    assert lint_honorifics(_item("ó"), kit).status == "fail"
    assert lint_honorifics(_item("ò"), kit).status == "pass"


def test_single_register_forms_shape() -> None:
    kit = {"honorifics": {"register": "hlonipha", "forms": {"forbidden": ["avoided"]}}}
    assert lint_honorifics(_item("avoided", "Hlonipha"), kit).status == "fail"


@pytest.mark.parametrize("section", ["ẹ", {"registers": []}, {"elder": 5}, {"elder": "!"},
                                     {"elder": {"banned": ["o"]}}, {"": "ẹ"}])
def test_malformed_kit_raises(section: Any) -> None:
    with pytest.raises(ValueError):
        lint_honorifics(_item("ẹ"), {"honorifics": section})


@pytest.mark.parametrize("unit", [[], {"items": "x"}])
def test_malformed_unit_raises(unit: Any) -> None:
    with pytest.raises(HighRiskError):
        route_unit_items(unit)


def test_non_boolean_flag_is_rejected_when_routing_and_publishing() -> None:
    with pytest.raises(RoutingError):
        run_routing_stage(_scored(respect_sensitive_unit=1))
    with pytest.raises(HighRiskError):
        publish_item({"respect_sensitive_unit": 1}, routing_stage={"route": "publish_beta", "can_publish": True})
