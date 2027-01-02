# Onboarding v2 — mission card (read first)

## Why this exists
On 2027-01-01 Tope (founder) reviewed the current onboarding (12 steps; screen 1 = `current-onboarding-screen1.png`) and called it "very basic". He wants a premium, world-class first-run experience that makes someone genuinely excited to learn an African language. It must feel like the start of a journey, not a registration form.

## Inputs, in priority order (higher wins on conflict)
1. Tope's explicit rules (below, 2027-01-01).
2. Standing brand/design rules in `02_DESIGN_RULES.md` (newer than the 05_UX bar; e.g. NO adire/kente even though `05_UX_DESIGN_BAR.md` allows it).
3. Safety/legal rules (child safety, privacy) — never traded away.
4. Build cards in `01_CARDS.md` (what to build + acceptance criteria).
5. Tope's blueprint `BLUEPRINT_raw.txt` (6 phases, ~15–18 adaptive screens; Duolingo engagement + Busuu assessment/pathways + Headway premium presentation + Apple minimalism + authentic African identity).
6. Reference images `reference-images/` (see INDEX.md) — starting points only.

## Tope's explicit rules (2027-01-01)
- Use ONLY the most premium UI elements: icons, fonts, components, motion. Nothing default-looking (no stock Material icons, no default widgets).
- ELEVATE the references; they are not perfect. Image from Dialogue Africa has amateurish, cartoonish flags: never use cartoon flags. Represent languages through refined typography, native-script greetings, real voices, tasteful illustration/photography.
- Build like the senior principal engineer who owns the app's success.

## Definition of done
- Every Draft onboarding card in `01_CARDS.md` is implemented or explicitly justified as merged/superseded (update its YAML status + evidence), and epic E-P3-ONBOARDING AC1–AC4 can be ticked.
- Learner speaks a first greeting within ~90 s of first launch (F-148 AC1); skip never blocks; account creation after lesson 1; age assurance + under-13 guardian route intact.
- Adaptive flow: screens skipped based on answers; progress persisted (typed JSON, existing `P3-074` model) and resumable after kill.
- Works offline, on low-end Android (Tecno/Infinix class), at 200% text, with screen readers, reduced motion, RTL (Arabic), all shipped locales (new strings in ARB; en/fr/ar at minimum human-quality).
- Tests: unit + widget + goldens (1.0/1.5/2.0 text scale) + the onboarding→first lesson→sync integration test (P2-022) green; full suite green.
- Funnel analytics events (P3-086) fire per step.
- Screenshots of every screen (light, and dark if supported) reviewed against the UX/UI scorecards in `docs/build/05_UX_DESIGN_BAR.md`, score ≥ 90.
