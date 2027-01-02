charter: v2

# ADR-042 — Commercial replacements for TTS and machine translation

| Field | Value |
|---|---|
| Status | Builder default, Tope may override |
| Date | 2027-01-02 |
| Cards | P1-041 |
| RTM ids | P0-24, RM-P0-11 |
| Sources | `ELEVATION.md#§1:L359-L375`, `ELEVATION.md#§16.1:L2054-L2056`, `docs/plan/LINGAFRIQ_AI_MODEL_STACK.md` |

## Decision
Every TTS and translation call goes through the AI gateway to a provider below. ADR-008 stays the authority for per-language TTS routing.

| Need | Provider | Licence terms | Source |
|---|---|---|---|
| Dynamic TTS for yo, ig, ha, pcm | Intron TTS | Commercial API, priced by quote | §1.1, §2.2, §3.5 |
| Fallback TTS for yo, ig, ha, pcm | Spitch TTS | Commercial API, $0.0014 per second | §2.2, §3.5 |
| Dynamic TTS for zu, fallback for sw | Azure TTS (Neural) | Commercial API, $16 per million characters | §2.2, §3.5 |
| Dynamic TTS for xh | Custom isiXhosa voice | Buy-out licence from the voice actors, MIT or Apache training stack, LingAfriq owns the weights | §2.2, §3.5 |
| Translation for yo, ig, ha, sw, xh, zu | Google Cloud Translation | Commercial API under paid contract | §1.1, §2.3, §3.7 |
| Fallback translation for the same six | Azure Translator | Commercial API | §2.3, §3.7 |
| Translation for pcm and controlled register | Gemini 3 Flash | Commercial API, paid tier is not used for training | §0, §3.7 |
| Drafts and glosses for long-tail languages | MADLAD-400, self-hosted | Apache-2.0. The model card calls it a research model, so evaluate first | §2.3, §3.7, §6 |

## Excluded
MMS-TTS and NLLB or AfriNLLB (CC-BY-NC 4.0), XTTS-v2 (Coqui Public Model Licence), and the unofficial Google Translate scraper (breaks Google's terms).

## Consequences
- Machine translation never reaches curriculum text without native review (§3.7).
- A provider goes live in a language only after that language's eval (§8). TTS for tonal languages also needs the tone gate (H9).
- Each provider needs a `licence_register.csv` entry and legal sign-off before use (H7).

## Verification
`test/content/test_adr_042.py` and `test/content/test_adr_008.py`.
