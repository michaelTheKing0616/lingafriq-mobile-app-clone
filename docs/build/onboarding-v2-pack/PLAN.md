charter: v2

# Onboarding v2 plan

Branch `grokbot/takeover-8823`, written 2027-01-02 before any code. Conflicts are C6 to C19 in `docs/build/CONFLICTS.md`.

## 1. What discovery found

- v1 (`lib/screens/onboarding/unified_onboarding_screen.dart`) has 12 steps. It still asks for a learning style, uses TTS for the greeting, shows a greeting for only 6 of 12 languages, asks for an account before any lesson, and sends "later" learners to the login wall. Its age wheel hints at the cut-off while the learner scrolls.
- None of the files named in the P3-075 to P3-086 allowlists exist. Those twelve cards are not met.
- P1-020, P9-912 and P3-018 are already Done in `docs/plan/CARD_STATUS.tsv`. F-150 exists in `lib/navigation/feature_directory.dart` and `lib/widgets/first_use_tip.dart`, but the live profile tab has no entry to it. F-012 has a server-validated retake in `placement_quiz_screen.dart` that keeps the result in memory only.
- The repo ships no recorded native audio. `assets/data/audio_manifest.json` lists paths with no files behind them (EXT-13).
- No calibrated placement bank ships, and no starter content has a trustworthy review label.
- `lib/my_app.dart` pins text scale to 1.0 for the whole app.
- The paused patch depends on `phosphor_flutter` 2.1.0, which cannot compile on Flutter 3.47, and its fonts lack ɓ ɗ ƙ. It is discarded.
- The main shell needs a signed-in user, so guests need an on-device home.

## 2. Flow

One coordinator owns an ordered list of steps. A pure function `stepsFor(profile)` returns the steps this learner sees. Progress is computed from that list.

| Phase | # | Step | Who sees it | Skip |
|---|---|---|---|---|
| 1 First impression | 1 | Welcome | Everyone | n/a (start) |
| | 2 | Promise | Everyone | Yes |
| 2 Your language | 3 | Language | Everyone | Required |
| | 4 | Age | Everyone without a stored band | Required |
| | 5 | Guardian | Child band only | Stops here |
| | 6 | First word and feedback | Everyone else | Yes |
| 3 Your profile | 7 | Experience | Everyone else | Yes, treated as beginner |
| | 8 | Placement | Learners who know some words or more | Yes, starts at A1 |
| | 9 | Goal and daily time | Everyone else | Yes |
| | 10 | Weekly rhythm | Learners who chose a daily time | Yes |
| 4 Your plan | 11 | Preparing | Everyone else | Auto-advances |
| | 12 | Plan | Everyone else | Yes, goes to lesson |
| 5 First lesson | 13 | Lesson | Everyone else | Yes, goes to guest home |
| | 14 | Lesson complete | Learners who finished the lesson | n/a |
| 6 Save and start | 15 | Save progress | Signed-out learners after lesson 1, at most once a day | Yes |
| | 16 | Reminder | After lesson 1, unless already answered | Yes |
| | 17 | Home | Guests see the on-device home; signed-in learners enter the app | n/a |
| | 18 | Avatar | Once, after lesson 2 | Yes |

A beginner who skips nothing sees 14 screens. An experienced learner sees 15.

### Branching rules

- **Child band** (below the country threshold, default 13): guardian route. Nothing after it opens until consent is recorded.
- **Teen band**: same path as adults. The partner goal is hidden, the profile is private, and analytics events are not sent.
- **Beginner or skipped experience**: no placement. Starts at A1 with no score.
- **Heritage or family goal, or the family chip**: family words come first in the plan and in lesson 1.
- **Skipped daily time**: no rhythm step. The plan uses 10 minutes and says it is a suggestion.
- **Skipped lesson**: guest home with no account prompt and no reminder prompt. Both appear after the first finished lesson.
- **Already signed in**: no save step. Progress merges in the background.
- **Darija and Tamazight**: listed as coming soon because no starter content exists. They cannot be chosen.
- **Changing language after going back** clears the first word, placement and lesson answers for the old language.

## 3. Acceptance criteria map

Tests live in `test/onboarding_v2/`.

| Card | Criteria | Screen or module | Test |
|---|---|---|---|
| P3-075 | AC1 audio on tap, AC2 audio coming, AC3 family flag, AC4 no account | `steps/language_step.dart` | `phase2_test.dart` |
| P3-076 | AC1 greeting and Tone Lens, AC2 time budget, AC3 mic denied, AC4 skip event | `steps/first_word_step.dart` | `phase2_test.dart`, `flow_test.dart` |
| P3-077 | AC1 one syllable, AC2 unsure, AC3 unavailable, AC4 grade 7 | `steps/first_word_feedback.dart`, `first_word_feedback_service.dart` | `services_test.dart`, `phase2_test.dart`, `copy_test.dart` |
| P3-078 | AC1 IRT 3 to 4 items, AC2 split skills, AC3 skip, AC4 ladder, AC5 editable unit | `steps/placement_step.dart`, `steps/plan_settings_screen.dart` | `test/services/irt_selector_test.dart`, `phase3_test.dart` |
| P3-079 | AC1 one screen, AC2 no style, AC3 family first, AC4 typed plan | `steps/goal_step.dart`, `v2/learning_plan.dart` | `domain_test.dart`, `phase3_test.dart` |
| P3-080 | AC1 deck keys, AC2 grade 7, AC3 no old phrases | ARB files | `copy_test.dart` |
| P3-081 | AC1 neutral, AC2 band, AC3 validation, AC4 band and hash | `steps/age_step.dart`, `age_band_service.dart` | `services_test.dart`, `phase2_test.dart` |
| P3-082 | AC1 route, AC2 stop, AC3 unavailable, AC4 server reject | `steps/guardian_route.dart`, `guardian_flow_service.dart` | `services_test.dart`, `phase2_test.dart` |
| P3-083 | AC1 no early prompt, AC2 four methods, AC3 daily cap, AC4 merge and retry | `steps/save_progress_step.dart`, `account_link_service.dart` | `adapters_test.dart`, `phase6_test.dart` |
| P3-084 | AC1 explain first, AC2 no re-prompt, AC3 in-app only | `steps/notification_step.dart`, `notification_permission_service.dart` | `adapters_test.dart`, `phase6_test.dart` |
| P3-085 | AC1 locked, AC2 optional, AC3 failure keeps default | `steps/avatar_step.dart` | `phase6_test.dart` |
| P3-086 | AC1 funnel, AC2 seconds, AC3 D1/D7 by path, AC4 consent | `onboarding_metrics.dart` | `services_test.dart` |
| F-148 | AC1 90 s, AC2 JSON, AC3 skip | Whole flow | `flow_test.dart` |
| F-012 | AC1 adaptive mix, AC2 skip, AC3 retake | `steps/placement_step.dart`, `placement_quiz_screen.dart` | `phase3_test.dart`, `wiring_test.dart` |
| F-150 | AC1 to AC3 | Profile tab entry to `AllFeaturesScreen` | `test/navigation/feature_directory_test.dart`, `wiring_test.dart` |

## 4. State and persistence

- `LearnerProfile` is an immutable typed model: app language, target language, family flag, age band, first-word outcome, experience, placement result, goals, minutes, days per week, reminder slot, completed lessons, skipped steps, entry path.
- `JourneyController` (Riverpod `Notifier`) holds the profile, the current step and the back stack.
- Every change writes one snapshot through `OnboardingStateService` (P3-074) under `onboarding_step_state`, marked `flow_version: 2`. The snapshot holds the current step, the back stack and the answers, so a kill resumes on the same screen. Lesson position is saved per exercise.
- Finished lessons, the save-prompt date, the reminder decision and the avatar live in `onboarding_v2_progress`, also typed JSON.
- On completion the legacy keys are written (`onboarding_complete`, `onboarding_seen`, `onboarding_data`, `learning_language`, `proficiency_language`, `primary_goal`, `learning_reasons`, `self_reported_level`, `daily_duration`, `preferred_time`, `reminders_enabled`) so the rest of the app keeps working.
- **Migration from v1**: a v1 record without `flow_version` is read once. Language, app language, goals, level and minutes carry over. The birth year carries over only through `AgeBandService`. The learner resumes at the first unanswered v2 step.
- **Unreadable save**: the flow restarts at Welcome and says so.
- Writes are serialised so a fast double tap cannot reorder them.

## 5. Edge cases

| Case | Behaviour |
|---|---|
| Mic denied | Explains why and offers say-it-aloud without recording, plus a settings link. |
| Mic missing, web, or recording fails | Same say-it-aloud path. |
| Offline | Whole flow runs from bundled assets. A quiet notice shows. Scoring reports unavailable. Sign-in explains it needs a connection. |
| No audio for a language | No play button. "Audio coming" label. Never TTS. Listening items become reading items. |
| Audio fails to load | Inline notice, the control returns to rest. |
| Scorer unsure (or confidence under 0.6) | Unsure state, invite to retry, no number. |
| Scorer unavailable or slow | Unavailable state after 8 s, learner continues. |
| Recording privacy | Audio is uploaded only for a known teen or adult band and deleted after scoring. |
| Under 13 | Guardian route. No account, no sync, no analytics, no social. A different year within 24 h is refused. |
| Teen | Private profile, no partner goal, no analytics. |
| Skip | Every optional step. Language and age are required because guessing either is unsafe or dishonest. |
| Back | Header button and system back walk the stack. No back into a finished lesson or past a locked age answer. |
| App killed | Resumes on the same step with answers intact. |
| Existing users | `onboarding_complete` users never see v2. v1 re-ask repairs stay on v1. Their avatar is never locked. |
| Low-end device | Images decoded at display size, no blur, no looping animation, repaint boundaries on art. |
| 200% text | v2 restores the device text scale up to 2.0. Bodies scroll, the action bar moves inline at large scale. |
| Screen readers | Labelled controls, headers, live regions for feedback, selected state, 48 dp targets. |
| RTL | Directional padding, mirrored arrows and slide. Target text keeps its own direction. |
| Reduced motion | Travel and scale drop. A short fade remains. |
| Dark mode | Follows the app theme with its own checked palette. |
| Small and wide screens | Tested at 320 dp. Content is capped at 520 dp on tablets. |
| Double tap | Navigation ignores input while a transition or save is running. |
| Content fails to load | Error state with retry. |
| Sign-in cancelled or failed | Inline error, other methods stay available. |
| Passkey for a new account | The backend needs a session first, so the learner confirms by email link and then adds the passkey. |
| Apple on Android | Shown disabled with the reason. |

## 6. Analytics

Sent through `TelemetryService` with feature `onboarding_v2`. Events are held in memory until the age band is known, dropped for minors, and dropped when `privacy_analytics_enabled` is false. No birth year, email or free text is ever attached.

`onboarding_started`, `onboarding_step_entered`, `onboarding_step_left` (outcome: completed, skipped, back), `onboarding_resumed`, `language_selected`, `first_word_spoken` (seconds), `first_word_feedback` (kind), `mic_denied`, `experience_selected`, `placement_completed`, `placement_fallback`, `placement_skipped`, `goal_selected`, `rhythm_selected`, `plan_viewed`, `lesson_started`, `lesson_completed`, `save_prompt_shown`, `account_linked`, `account_declined`, `merge_failed`, `reminder_answered`, `avatar_answered`, `onboarding_completed`, `retention_return` (day 1 or 7). Every event carries `entry_path`.

## 7. Risks and rollback

| Risk | Mitigation |
|---|---|
| Starter words are unreviewed | Beta label on content screens, source recorded per word, open item for Tope. |
| No native audio at launch | Honest "audio coming". Recordings drop into the pack JSON with no code change. |
| Backend contracts unverified here | Existing endpoints only. Failures show retry and keep local data. |
| Regression for returning users | v1 stays in the tree. `--dart-define=ONBOARDING_V1=true` or the pref `onboarding_force_v1` restores it. v2 writes the v1 keys, so a rollback keeps answers. |
| Guests stranded | Guest home has a sign-in link and a language switch. The save prompt waits for lesson 1. |

Rollback is a build flag or `git revert` of the slice commits. No history rewrite.

## 8. ADR-040: typography, icons, motion

Full record: `docs/build/adr/ADR-040-onboarding-v2-design.md`.

- **Type**: Brygada 1918 for headlines and hero greetings, Onest for interface text, Andika for lesson target text. All bundled, all cover ẹ ọ ṣ ń ɓ ɗ ƙ. Arabic and Ge'ez fall back to the bundled Noto faces.
- **Icons**: a subset of Phosphor (MIT) bundled as a font and reached only through `JourneyIcon`.
- **Motion**: `cubic-bezier(0.23, 1, 0.32, 1)`, 80 to 300 ms, fade-through with a directional slide, shared greeting between language and first word.

## 9. Build slices

1. Design system in `lib/design/journey/`.
2. Domain, content pack, services.
3. One slice per phase, each with widget and golden tests at 1.0, 1.5 and 2.0.
4. Entry wiring, integration test, full suite, web build.

## 10. As built (2026-01-02)

Changes made after independent review. Tests are in `test/onboarding_v2/recovery_test.dart`.

- The guardian route is one-way. A locked child cannot go back to Welcome or sign in.
- `journey_account_scope.dart` keeps v2 data per account and tags outbox entries with their owner. Providers rebuild on an account switch.
- `journey_age_sync.dart` delivers the birth year to the server with retries and applies the returned tier. `AGE_RETRY_BLOCKED` holds narrow access and resends after 24 h. A second account adopts its server tier or is asked for a year.
- `catchUp()` retries merge, age sync, avatar upload and reminder permission on launch and resume.
- Guest analytics wait on the device (up to 100 events) until sign-in.
- Android manifest declares the scheduled and boot notification receivers.
