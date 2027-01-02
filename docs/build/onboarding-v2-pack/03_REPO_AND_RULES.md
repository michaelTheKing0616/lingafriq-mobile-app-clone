# Repo + engineering rules card
- Repo: michaelTheKing0616/lingafriq-mobile-app-clone, branch `grokbot/takeover-8823` (work only there; never main; no merges, force-push or history rewrite).
- Onboarding code: `lib/screens/onboarding/` (unified_onboarding_screen.dart, unified/, age_gate_screen.dart, placement_quiz_screen.dart, placement_test_screen.dart). Typed onboarding model + migration already exist (cards P1-034, P3-074 Done).
- Paused WIP (not committed): `paused-redesign.patch` = phosphor_flutter dep, PlayfairDisplay/PlusJakartaSans font registration, ~200 new `onboardingV2*` ARB strings (en/fr/ar). Apply with `git apply`, then `flutter gen-l10n`, or discard if you design better.
- Build system docs: `docs/build/00_README_PLAN.md`, `05_UX_DESIGN_BAR.md`, `06_TEST_STRATEGY.md`, `07_REVIEW_STANDARDS.md`, `CARD_BRIEF.md`, `FEATURE_CARD_BRIEF.md`, `DECISIONS.md`, `CONFLICTS.md`, `LEDGER.csv`, `RTM.csv`. Update card YAML status/evidence, RTM and LEDGER as you finish cards.
- Tests vs app: better behaviour wins. Never make the app worse to pass a test; update tests to match superior code. Never loosen security or child safety.
- Never run `dart fix` or reformat whole files. Never discard uncommitted work you did not create.
- Web build works (`flutter build web --release`; web-only guards use kIsWeb; Firebase is off on web unless FIREBASE_API_KEY_WEB/FIREBASE_APP_ID_WEB are set). Don't regress it.
- Full test suite was green on 2027-01-01 (~5,200 tests, 10–17 min: `flutter test test/`).
