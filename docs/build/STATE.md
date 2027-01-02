charter: v2

# STATE.md — compact orchestrator state (overwrite, do not append history)

| Field | Value |
|---|---|
| Updated | 2027-01-02 by Grok 5 |
| Branch | `grokbot/takeover-8823` is the source of truth. `cloud-handoff` and `grokbuild/*` names in older notes are stale. |
| Gates | Only G0 has a signed packet. Work has continued through P1 to P12 without G1+ packets. `docs/build/gates/G1_PACKET.md` awaits Tope. |
| Onboarding | v2 is live by default. Report: `docs/build/onboarding-v2-pack/REPORT.md`. |
| Built since October | Community spaces and village chat, real-time voice chat, Historical Personas gallery and chat, the single LingAI mascot, shared game progress, the web build. |
| Live shell | `TabsViewMaterial3`: Dashboard, Courses, LearnerPolie (LingAI), Language Villages, Profile. `HomeTabMaterial3`, `ProfileTab` and `AppDrawer` are not mounted. |
| Repos | Only the mobile client is available. `node-backend`, admin, voice service and `../curriculum/` are out of reach. |
| Decisions | D1 to D28 signed. Builder defaults recorded 2027-01-02. |
| Conflicts | C14 (child route), C15 (Beta starter content) and C20 (solo games for minors) wait for Tope. |
| External | EXT-01 Done, EXT-02 Resolved, the rest open. EXT cards stay Blocked-External in YAML by validator rule. |
| Audits | `validate_cards.py`: P1-024 allowlist 15 > 12. `check_dependencies.py`: cycle F-054, P7-960, P7-961. `check_rtm_coverage.py`: TR-R3-08 has no owning card. All three predate this work. |
| Tests | Full suite on 2027-01-02: 5,657 passed. Five files failed to load and passed on rerun with 866 tests covering the last fixes. Web release build and browser walk pass. |
| Tools | `scripts/plan/close_card.py`, `scripts/plan/card_census.py`, `scripts/i18n/add_strings.py` |
| Handover | `docs/build/HANDOVER.md` |

## Cards

Partial means Draft in YAML with some criteria met. Ready epics have every member Done and wait for an integration test and review.

| Phase | Done | Ready | Partial | Draft | Blocked-External |
|---|---|---|---|---|---|
| P0 | 18 | 0 | 0 | 8 | 40 |
| P1 | 56 | 6 | 0 | 6 | 5 |
| P2 | 59 | 0 | 0 | 1 | 1 |
| P3 | 91 | 1 | 4 | 9 | 2 |
| P4 | 128 | 3 | 1 | 4 | 13 |
| P5 | 89 | 3 | 0 | 3 | 5 |
| P6 | 78 | 4 | 0 | 3 | 8 |
| P7 | 63 | 0 | 47 | 1 | 0 |
| P8 | 37 | 0 | 45 | 1 | 0 |
| P9 | 61 | 3 | 31 | 3 | 2 |
| P10 | 47 | 3 | 9 | 2 | 2 |
| P11 | 47 | 0 | 1 | 2 | 6 |
| P12 | 21 | 0 | 0 | 1 | 1 |
| P13 | 6 | 0 | 0 | 6 | 0 |
| All | 801 | 23 | 138 | 50 | 85 |

RTM: 2980 rows, 2066 Verified-Done, 802 Mapped, 112 Blocked-External.

## Built this session

Onboarding v2 (P3-075 to P3-086, F-148, F-012, F-150, P3-001). 522 cards reconciled to Done. Closed P0-VER-04, 10, 12, 20, P1-004, P1-005, P1-041, F-011, F-014, F-028, F-035, F-045, F-055, F-138. Partly built P1-001, P1-003, P1-006, P3-052, P3-064, P4-052, F-018, F-026, F-033, F-060.

## Next

F-015, F-013, F-017, F-024, F-039, F-040, F-042, F-044. More in HANDOVER.md.
