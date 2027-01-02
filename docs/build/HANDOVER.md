charter: v2

# Handover (2027-01-02)

Branch `grokbot/takeover-8823`. Counts are in `docs/build/STATE.md`.

## Current card
None in flight. Every card started in this session is closed or recorded as partial.
Stopped at `b66cd2c3` ("Rewrite STATE.md after the first backlog batch") when Tope cancelled the run to save usage. The last card handled was F-033. All six CI workflows passed on `b66cd2c3`. Resume with F-015.

## Done
- Onboarding v2. See `docs/build/onboarding-v2-pack/REPORT.md`.
- All cards reconciled against the code. Each open card has an `evidence` block with met criteria, gaps, live files and a next step.
- Closed: P0-VER-04, 10, 12, 20, P1-004, P1-005, P1-041, F-011, F-014, F-028, F-035, F-045, F-055, F-138.
- Partial, with the rest in `OPEN_WORK.md`: P3-052, P3-064, P4-052, F-018, F-026, F-033, F-060.
- Tooling built, human step left: P1-001, P1-003, P1-006.
- Client age gates added for 16 social F-cards through `lib/navigation/minor_gates.dart`.

## Waiting on Tope
`docs/build/gates/G1_PACKET.md`, C14, C15 and C20 in `CONFLICTS.md`, and the checklists in Blocked-External cards.

## Next
Small user-facing cards, in this order:
1. Learn: F-015, F-013, F-017, F-024, F-034, F-009.
2. Speak: F-039, F-040, F-042, F-044, F-048, F-038.
3. Play: F-057, F-059, F-084, F-086, F-094, F-102, F-065.
4. Me: F-141, F-144, F-145, F-140.
5. Tooling and design docs: P3-068, P3-072, P3-098, P3-025, P10-929.
6. The 23 Ready epics need an integration test and review.

## How to work a card
1. Read the card and its `evidence` block. Confirm the gap in code.
2. Write the failing test, then the fix in the live files.
3. Add strings with `python3 scripts/i18n/add_strings.py FILE.json`, then `flutter gen-l10n`.
4. Have a fresh reviewer check it. Review caught real defects in 9 of 23 cards.
5. Close with `python3 scripts/plan/close_card.py`. For partial work use `--batch` with `"status": "Draft", "tsv": "Partial"`.

## Gotchas
- The live shell is `TabsViewMaterial3`. `TabsView` and `app_shell.dart` open only from deep links. Many finished screens have no entry from the live shell.
- Card allowlists are stale.
- Scores need the default-off `gamekit_real_speaking_scorer` gate (H1). Credentials need `ENABLE_PASSPORT` (H2). Social surfaces need `MinorGate` (H3).
- Stored learner data must be keyed by account and removed on account deletion.
- Tests share Hive files in the temp dir. Give parallel runs separate `TMPDIR` values and use a timeout. Real Hive I/O inside `testWidgets` hangs without `runAsync`.
- Widget tests that open social surfaces need `test/helpers/adult_age_policy.dart`.
- Rive tests need `dart run rive_native:setup --platform linux` and `LD_LIBRARY_PATH` set to its output.
- `flutter test` dirties `release/fixtures/local_migration_drill_report.json` and `test/avatars/p11_041_hallway_record.json`. `flutter` may edit `.gitignore`.
- The full suite takes about 15 minutes. `.github/workflows/build.yml` is manual only, and its static lints (dark patterns, tokens, placeholders, list virtualisation) already fail on older code.
- `node-backend` is unavailable. Do not guess endpoints.
