# Build cards for onboarding v2 (from docs/build/cards; status as of 2027-01-02)

Statuses may be stale: the 12-step app flow already has an age gate and placement, so VERIFY each card against the code before building, and mark Done with evidence where it's already met. Tope's blueprint widens the epic's 'eight steps' to 6 phases / ~15-18 adaptive screens: keep the cards' evidence-based order (first spoken word early, account later, age assurance, guardian route) and record the merge in CONFLICTS.md.

## E-P3-ONBOARDING — Onboarding v2 in eight steps [Draft] (`docs/build/cards/P3/E-P3-ONBOARDING.yaml`)
- AC1: Every member card of this epic is Done with Tester evidence and Reviewer PASS
- AC2: The epic integration test(s) are green in CI
- AC3: All RTM rows owned by member cards are Verified-Done, Blocked-External or Waived-by-Tope
- AC4: LEDGER.csv shows the epic within budget; routing notes written to 04_ROUTING.md

## P3-075 — Build onboarding step 1: language tiles with greeting audio [Draft] (`docs/build/cards/P3/P3-075.yaml`)
- AC1: Given the language list, when it shows, then each tile plays a native speaker greeting on tap
- AC2: Given a language with no recorded greeting, when shown, then the tile has no audio button and a label says audio coming, with no synthetic voice
- AC3: Given the heritage chip, when tapped, then My family speaks this saves as an optional flag
- AC4: Given step 1, when completed, then no account is requested

## P3-076 — Build onboarding step 2: first spoken word screen [Draft] (`docs/build/cards/P3/P3-076.yaml`)
- AC1: Given the learner picks a language, when step 2 opens, then Polie greets in that language with the Tone Lens visible
- AC2: Given a new install on the reference low-end device, when measured from launch, then the first spoken word completes in <=60 s at the median of 10 runs
- AC3: Given microphone permission is denied, when step 2 opens, then a state explains and offers listen-and-repeat without recording
- AC4: Given the learner skips, when Skip is tapped, then the flow continues to step 3 and the skip is logged as an event

## P3-077 — Give honest scorer feedback on the first syllable [Draft] (`docs/build/cards/P3/P3-077.yaml`)
- AC1: Given the real scorer returns a result, when shown, then the feedback is encouraging and honest and names the one syllable
- AC2: Given the scorer is unsure, when shown, then an unsure state appears and no score number is invented
- AC3: Given the scorer is unavailable, when the step runs, then the AI-unavailable state shows and the learner can continue
- AC4: Given feedback text, when scored, then grade level is <=7

## P3-078 — Build onboarding step 3: disguised micro-placement [Draft] (`docs/build/cards/P3/P3-078.yaml`)
- AC1: Given step 3, when run, then it presents 3 or 4 items chosen by item response theory and takes 2 to 3 minutes
- AC2: Given listening and speaking items, when scored, then they are estimated separately
- AC3: Given Skip, when tapped, then the learner starts at A1 and the skip is saved
- AC4: Given an item pool below the IRT minimum, when the step runs, then it falls back to a fixed ladder and logs the fallback
- AC5: Given the result, when saved, then it sets the starting unit and is editable later in Me

## P3-079 — Build onboarding step 4: goal and daily time [Draft] (`docs/build/cards/P3/P3-079.yaml`)
- AC1: Given one screen, when shown, then it asks why (heritage or family, travel, partner, work and others from the source) and time per day with options 5, 10, 15, 20 minutes
- AC2: Given a learning-styles question exists in the old flow, when the flow is built, then it is removed
- AC3: Given heritage is chosen, when the first unit is built, then family vocabulary comes first
- AC4: Given the answers, when saved, then they feed the plan provider as typed fields

## P3-080 — Replace village questionnaire copy with grade-7 strings [Draft] (`docs/build/cards/P3/P3-080.yaml`)
- AC1: Given the old strings (Welcome Elder, Weaver, Elder's Question and the knowledge prompt), when replaced, then ARB keys from the copy deck are used
- AC2: Given every onboarding string, when scored, then grade level is <=7
- AC3: Given the unified flow, when searched, then the old phrases appear 0 times

## P3-081 — Build onboarding step 5: neutral age assurance [Draft] (`docs/build/cards/P3/P3-081.yaml`)
- AC1: Given step 5, when shown before any social feature, then a neutral date-of-birth picker appears with no hint of a cut-off age
- AC2: Given the date of birth, when saved, then it sets an age band used by the minor gates and has a consequence
- AC3: Given a date in the future or before 1900, when entered, then a typed validation error shows
- AC4: Given the age band, when stored, then only the band and a hashed check are sent to the server and the raw date stays on device or server per the privacy spec

## P3-082 — Route under-13 learners to the guardian flow [Draft] (`docs/build/cards/P3/P3-082.yaml`)
- AC1: Given an age under 13, when step 5 completes, then the learner is routed to the guardian flow and cannot reach social features
- AC2: Given the guardian flow, when started, then it asks for a guardian contact and stops until consent is recorded
- AC3: Given the guardian flow is not available server-side, when routed, then a typed unavailable state shows and the account stays in a no-social mode
- AC4: Given a client bypass attempt, when a social call is made, then the server rejects it

## P3-083 — Build step 6: account later after lesson 1 [Draft] (`docs/build/cards/P3/P3-083.yaml`)
- AC1: Given the learner has not finished lesson 1, when using the app, then no account prompt appears
- AC2: Given lesson 1 finishes, when the prompt shows, then Save progress offers passkey, Google, Apple and email magic link
- AC3: Given the learner declines, when dismissed, then progress stays on device and the prompt returns at most once per day
- AC4: Given sign-up succeeds, when linked, then local progress merges into the account with no loss and a failure shows a retry state

## P3-084 — Ask for notifications in context after lesson 1 [Draft] (`docs/build/cards/P3/P3-084.yaml`)
- AC1: Given lesson 1 finishes, when the ask shows, then it explains the one daily reminder before the system prompt
- AC2: Given permission is denied, when asked again, then the app does not re-prompt and offers a settings link
- AC3: Given no permission, when the lesson ends, then the app works with in-app reminders only

## P3-085 — Unlock optional avatar creation after lesson 2 [Draft] (`docs/build/cards/P3/P3-085.yaml`)
- AC1: Given lesson 2 is not done, when Me opens, then avatar creation shows locked with unlocks at text
- AC2: Given lesson 2 is done, when the prompt shows, then avatar creation is optional and Skip leaves a default avatar
- AC3: Given avatar creation fails, when saving, then an error state shows and the default stays

## P3-086 — Track onboarding funnel and time to first word [Draft] (`docs/build/cards/P3/P3-086.yaml`)
- AC1: Given each onboarding step, when entered or left, then a typed funnel event is recorded
- AC2: Given the first spoken word, when completed, then time-to-first-spoken-word in seconds is recorded
- AC3: Given D1 and D7 retention, when reported, then they are split by entry path
- AC4: Given the user declined analytics, when events fire, then none are sent

## F-148 — Elevate Onboarding & Placement [Draft] (`docs/build/cards/P10/F-148.yaml`)
- AC1: Given first launch, when onboarding runs, then user speaks a greeting within about ninety seconds.
- AC2: Given placement answers, when submission completes, then answers persist in structured schema not Map.toString per P0-21.
- AC3: Given skip tapped, when user continues, then app proceeds without blocking on optional steps.

## F-012 — Elevate Placement test [Draft] (`docs/build/cards/P7/F-012.yaml`)
- AC1: Given onboarding, when placement runs, then listening, reading, and speaking items adapt within ~3 minutes.
- AC2: Given beginner skip, when chosen, then learner lands on A1 start without fake scores.
- AC3: Given retake from Path, when completed, then Path position updates from server-validated results.

## F-150 — Elevate Features Guide & First-use Tips [Draft] (`docs/build/cards/P10/F-150.yaml`)
- AC1: Given Me → All features, when user searches, then A–Z directory returns hub-grouped entries with icons.
- AC2: Given a locked feature, when row opens, then unlock stage and preview show honestly.
- AC3: Given first open of Polie or games, when tip triggers, then three-card bottom sheet appears once.

## P1-020 — Add age gate before account creation [Draft] (`docs/build/cards/P1/P1-020.yaml`)
- AC1: Given a new user in onboarding, when they have not provided a birth year, then account creation waits and the age gate asks for the year only
- AC2: Given a birth year under the country child threshold, when consent is missing, then no account data is stored, and after verifiable parental consent the account is child mode with social, chat, marketplace, and ads gated off, moderated AI only, and Historical Personas free chat still available under child-safe moderation
- AC3: Given a birth year in the teen band for that country, when the account is created, then the profile is private and direct messages from adults are gated off, and no feature is removed
- AC4: Given a client posting an age band or a date of birth, when the server validates it, then the server computes the band from the birth year and the per-country config and rejects a band that does not match
- AC5: Given a child without consent, when the same device sends another birth year or band, then no account data is stored before consent and the second request cannot widen access

## P9-912 — Assess age at sign-up and enforce age tiers [Draft] (`docs/build/cards/P9/P9-912.yaml`)
- AC1: Given a new sign-up, when the user enters a date of birth, then the server assigns exactly one tier (under-13, 13-15, 16-17, adult) using the jurisdiction table reviewed by counsel and stores the tier, not the raw birth date beyond the retention schedule
- AC2: Given the tier is under-13 or below the local digital-consent age, when sign-up continues, then the account is created in a pending-guardian state with no social, chat or purchase capability
- AC3: Given a user who changes the entered date of birth after a failed gate, when they retry on the same device within 24 h, then the original answer is kept and a typed AGE_RETRY_BLOCKED state is shown
- AC4: Given any social endpoint, when called by an account without a tier, then it returns AGE_TIER_REQUIRED and no data

## P3-099 — Review G3 design gate with UX and UI Scorecards [Draft] (`docs/build/cards/P3/P3-099.yaml`)
- AC1: Given the UX Scorecard and UI Scorecard in docs/build/05_UX_DESIGN_BAR.md, when scored on the shell and onboarding, then both meet or beat the targets and the baselines in BENCHMARK.md
- AC2: Given the 12 signature screens, when reviewed, then each is approved in light and dark with evidence in docs/build/gate/G3/
- AC3: Given ADR-010 and ADR-012, when checked, then both are accepted and the EXT-14 sign-off state is recorded
- AC4: Given the token-compliance and honest-copy lints, when run, then new design code shows 0 violations
- AC5: Given every P3 card, when listed, then each is Done or Blocked-External with a reason
- AC6: Given any scorecard below target, when found, then the gate fails and lists the remediation cards

## P3-001 — Benchmark Duolingo and three rivals into baselines [Draft] (`docs/build/cards/P3/P3-001.yaml`)
- AC1: Given a cap of 12 web searches total, when the benchmark runs on Duolingo plus Speak, Babbel and Memrise, then docs/build/design/BENCHMARK.md lists the queries used and stops at the cap
- AC2: Given each product, when measured, then BENCHMARK.md holds >=12 numeric baselines (taps to first lesson, seconds to first spoken output, onboarding step count, min text sp, feedback latency ms) each with value, unit, source and date
- AC3: Given a baseline without a primary source, when recorded, then it carries the [Unverified] tag and no number is invented
- AC4: Given docs/build/benchmark/ exists, when screenshots are cited, then only files from that folder are used; if absent, entries say no-screenshot
- AC5: Given the baselines, when G3 is reviewed, then every later UX or UI Scorecard target cites the baseline row it must meet or beat

## P3-018 — Design hi-fi Profile, level-up and first spoken word [Draft] (`docs/build/cards/P3/P3-018.yaml`)
- AC1: Given the celebration and level-up screens, when drawn, then the rare-tier motion frames are marked and the reduced-motion variant is gentler and not removed
- AC2: Given the onboarding first spoken word screen, when drawn, then the Tone Lens is visible with the greeting and the time-to-first-word target of 60 s is annotated
- AC3: Given Profile and avatar wardrobe, when drawn, then the wardrobe is reached from Me and avatar creation is shown as optional
- AC4: Given the screen, when drawn, then light and dark frames exist at 390 px width and a 200% text frame, exported to docs/build/design/screens/
- AC5: Given every colour, size, font and radius, when audited, then each references a token and none is hard-coded
- AC6: Given the state kit, when the screen has data, then skeleton, empty, error, offline and reduced-motion frames are included
- AC7: Given the T4 reviewer, when the visual evidence is checked, then the approval is recorded in the card report

## P12-021 — Conduct accessibility audit with disabled users [Draft] (`docs/build/cards/P12/P12-021.yaml`)
- AC1: Given the audit scope covering onboarding, Learn, Speak and Play, when sessions run with disabled users, then every finding is logged with severity and WCAG 2.2 criterion
- AC2: Given findings of severity high or above, when the release readiness check runs, then each has a fix card or a Waived-by-Tope record
- AC3: Given fixes ship, when re-tested by the same users, then the report states pass or fail per finding and WCAG 2.2 AA status honestly

