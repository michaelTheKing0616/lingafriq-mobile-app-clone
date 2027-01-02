charter: v2

# Onboarding v2 report

2027-01-02, branch `grokbot/takeover-8823`. Plan: `PLAN.md`. Design record: `docs/build/adr/ADR-040-onboarding-v2-design.md`.

## What was built

A six-phase first run that replaces the 12-step form. Each learner sees 14 or 15 screens, chosen from their answers.

1. **First impression.** Welcome with greetings in their own scripts, then a short promise.
2. **Your language.** 14 languages shown through scenic art and a greeting. A neutral birth-year question comes before any recording. The first word has a tone contour and honest feedback.
3. **Your profile.** Experience, optional placement, goal and daily time on one screen, weekly rhythm.
4. **Your plan.** A personal plan built from those answers, with family words first for heritage learners.
5. **First lesson.** A real lesson before any account is asked for.
6. **Save and start.** Optional account, one daily reminder, an on-device home for guests, and an optional avatar after lesson 2.

Progress resumes after the app is killed, v1 answers migrate, and data is kept per account. Copy is in English, French and Arabic. `--dart-define=ONBOARDING_V1=true` restores the old flow.

## Before and after

![Before](screens/before_sheet.jpg)

![After, part 1](screens/after_sheet_1.jpg)

![After, part 2](screens/after_sheet_2.jpg)

![After, dark](screens/after_sheet_dark.jpg)

Every screen is in `screens/after/` in light, dark and 200% text. Captures from the release web build are in `screens/web/`.

## Tests

- 320 onboarding v2 tests pass (`test/onboarding_v2`, `test/services/irt_selector_test.dart`), including goldens at 1.0, 1.5 and 2.0 text and in dark.
- Both integration tests pass: `integration_test/onboarding_v2_sync_test.dart` and `onboarding_first_lesson_sync_test.dart`. `.github/workflows/onboarding.yml` runs them on push.
- Full suite: 5,515 passed, 1 skipped, 4 failed. One failure came from a doc edit that was reverted. Three were older Home tests that also fail before this work; they now match the current Home. All four pass on rerun.
- `flutter build web --release` succeeds. A scripted browser walk went from Welcome through lesson 1 to the guest home, reloading twice to check resume.
- An independent reviewer found 10 defects, three of them high. All were fixed and the third review passed.

## Scorecard

`05_UX_DESIGN_BAR.md` has no numeric scale, so each dimension is scored out of 10 by the builder. Five dimensions need people or hardware and are left out: cold start on a device, usability testing, the blind design panel, and the two cultural sign-offs (EXT-14). Baselines refer to `docs/build/design/BENCHMARK.md`. "none" means no sourced baseline exists.

### UX: 91/100

| Dimension | Score | Evidence | Baseline |
|---|---|---|---|
| First spoken word | 9/10 | Six taps plus a typed year. About 20 s in a scripted web walk. Not timed on a device. | B02 |
| Answer feedback | 9/10 | Verdict and haptic arrive within 160 ms in a widget test. Sound cues wait on EXT-16. | B11 |
| Real speaking feedback | 8/10 | One syllable, unsure and unavailable states, no number. Live scorer unverified and no learner contour over a native one. | B02 |
| Tone Lens | 9/10 | Uses the shared `ToneContour` renderer and writes the tones out. The frame around it is specific to onboarding. | none |
| Target-language text | 9/10 | Lesson text 20 sp Andika at 1.5. Display greetings use Brygada 1918 at 1.3. | none |
| Content honesty | 9/10 | Beta label and Report a mistake on every item. Reports reach the server only after sign-in. | none |
| Accessibility | 9/10 | 48 dp targets, labels, 200% text, RTL and reduced motion tested per screen. External audit open. | none |
| Performance and offline | 9/10 | Runs from bundled assets, about 0.7 MB added, outbox sync. No frame trace. | B12 |
| Ethical engagement | 10/10 | No hearts or energy, one reminder a day with quiet hours, no invented social proof. | B11, B08 |
| States | 9/10 | Loading, empty, error, offline and unavailable states where each applies. | none |
| Copy | 10/10 | Grade 7 gate, verb-first buttons, no em dashes. | B05 |

### UI: 93/100

| Dimension | Score | Evidence | Baseline |
|---|---|---|---|
| Visual hierarchy | 10/10 | One primary action per screen and the greeting dominates. | B03, B06 |
| Consistency | 10/10 | No hard-coded colours or strings in new code. | none |
| Craft | 9/10 | Diacritics clear at 100% and 200%, one icon family. | B04, B10 |
| Delight | 9/10 | LingAI reactions, a completion celebration and haptics. Sound cues wait on EXT-16. | B07 |
| Brand coherence | 8/10 | Tokens live in the shared JSON, but the rest of the app still uses ADR-012 type. | B09 |
| Dark mode | 10/10 | Own palette, contrast checked, golden per screen. | B13 |
| Device fidelity | 9/10 | 320 dp and 390 dp tested, width capped on tablets. No device lab. | B01 |

Against the baselines: v2 asks no acquisition question (B05: 8), offers seven goals with multiple choice (B04: 7), uses no hearts (B11: 4), offers four daily times (B08: 4) and four sign-in methods (B09: 2). It shows four screens before the first word (B01: 5). The first word comes about 20 s after launch, while B02's 10 s is counted from the start of a lesson, so the two are not comparable.

## Cards

P3-075 to P3-086, E-P3-ONBOARDING, F-148, F-012, F-150 and P3-001 are Done. P1-020, P9-912 and P3-018 were already met and are reconciled. P12-021 is Blocked-External on EXT-27. P3-099 stays Draft because it is the G3 gate for the whole design phase. Open items are OW-184 to OW-194 in `docs/build/OPEN_WORK.md`.

## Deferred

- **Native voices.** No recordings exist (EXT-13). Every language says "Audio coming" and never uses a synthetic voice.
- **Scored placement.** No calibrated items ship, so placement is an unscored warm-up.
- **Live backend checks.** The backend repo was not available. Scoring, sign-in, age sync and merge are tested against fixtures.
- **Device checks.** Timing, frame rate, microphone and reminders were not run on a phone.
- **Sound.** Cues are specified but not recorded (EXT-16).
- **Other interface languages.** They fall back to English until reviewed translations arrive (EXT-24).
- **Guest analytics.** Events wait on the device until sign-in.

## Decisions for Tope

1. **Children (C14).** A child who enters their birth year now stops at "Ask a parent to help" and cannot continue, because no consent flow exists before an account. Keep that, or fund a pre-account consent endpoint.
2. **Beta content (C15).** The starter words for 14 languages are unreviewed. Approve shipping them with the Beta label, or hold v2 until native speakers check them.
3. **Look (ADR-040).** Keep the serif and Phosphor look inside onboarding, or extend it to the rest of the app.
4. **Guest scoring and analytics.** Decide whether the server should accept anonymous scoring and anonymous funnel events.
5. **Benchmark.** P3-001 reached 13 baselines with extra Duolingo counts. Supply captures for Speak, Babbel and Memrise if G3 needs them.
