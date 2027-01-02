charter: v2

# ADR-040 — Onboarding v2 typography, icons and motion

| Field | Value |
|---|---|
| Status | Builder default, Tope may override |
| Date | 2027-01-02 |
| Cards | E-P3-ONBOARDING, P3-075 to P3-086 |
| RTM ids | OB-step1 to OB-step8 |
| Sources | `docs/build/onboarding-v2-pack/02_DESIGN_RULES.md`, `docs/build/design/ADR-012.md`, `docs/build/design/MOTION_SPEC.md` |

## Decision
Headlines and hero greetings use Brygada 1918. Interface text uses Onest. Lesson target text keeps Andika at 18 sp or more.
Both new faces are static, subset, bundled OFL fonts with full Yoruba, Igbo, Hausa and Twi coverage. Arabic and Ge'ez fall back to bundled Noto.
Icons are a bundled subset of Phosphor Regular and Fill (MIT), reached only through `JourneyIcon`.
Motion uses cubic-bezier(0.23, 1, 0.32, 1) at 80 to 300 ms: fade-through with a 24 dp directional slide and a shared greeting.
Colours are named `journey*` tokens in `design/tokens/tokens.json`.

## Options considered
| Option | For | Against | Cost |
|---|---|---|---|
| Playfair Display + Plus Jakarta Sans | Already in repo | Missing ɓ ɗ ƙ; Playfair also lacks ṣ | None |
| Nunito + Noto Sans (ADR-012) | Approved, full coverage in Noto | Rounded Nunito reads playful; subset lacks ƙ | None |
| Fraunces, Literata, Source Serif | Refined | Missing ɓ ɗ ƙ ɛ ɔ | New files |
| **Brygada 1918 + Onest** | Warm editorial serif, calm sans, full coverage | New files | About 400 KB |
| `phosphor_flutter` package | Drop-in | Extends final `IconData`, fails on Flutter 3.47 | Blocked |
| `LingIcon` set | In house | 14 icons only | Drawing 40 more |
| **Bundled Phosphor subset** | Consistent stroke, no dependency | Regenerate subset to add icons | About 30 KB |

## Consequences
Scoped to onboarding v2. The rest of the app keeps ADR-012.
`scripts/lint/token_baseline.json` grows by the number of new tokens.
Reduced motion keeps a short fade and drops travel.

## Verification
`test/onboarding_v2/design_test.dart` checks glyph coverage for every shipped word, contrast of every text pair, and motion limits. Goldens at 1.0, 1.5 and 2.0 show stacked diacritics.
