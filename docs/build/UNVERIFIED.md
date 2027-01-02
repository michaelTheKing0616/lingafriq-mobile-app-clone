charter: v2

# UNVERIFIED.md — claims that stay marked until verified

Every `[verify] [purchase] [quote] [Unverified] [estimate]` tag in the sources is an RTM row (`UNV-*`) and becomes a **verification card** (`P0-VER-nn`, T0/T1, S). Nothing here is promoted to fact without the card's evidence.

| RTM id | Anchor | Claim to verify | Verification card does | Owner |
|---|---|---|---|---|
| UNV-E01 | ELEVATION §2:L583 | which live-translate path is live in prod | read deployed config/env (EXT-23) | Tope |
| UNV-E02 | ELEVATION §2:L652 | social audio rooms status | route + socket trace on staging | agent |
| UNV-E03 | ELEVATION §3.2:L786 | Yoruba diacritics mis-render in fallback fonts on device | golden test on reference device with bundled font off/on | agent |
| UNV-E04 | ELEVATION §6.1:L1124 | `assets/audio` absent from pubspec; media stripped | **Not-verified (P0-VER-04)**: now in `pubspec.yaml:222`; no audio in the built manifest; stripping unproven. `docs/build/verification/P0-VER-04.md` | agent (T0) |
| UNV-E05 | ELEVATION §7.4:L1447 | Omnilingual 300M on-device performance | benchmark on Tecno/Infinix class | agent |
| UNV-E06 | ELEVATION §13.2:L1881 | DPIA thresholds for voice data | counsel (EXT-18) | Tope |
| UNV-E07 | ELEVATION §17.6:L2366 | Latin-only OCR mangles stacked diacritics | **Verified (P7-944)** — fixture ledger mean per-mark error 1.0; device re-capture via `integration_test/p7_944_ml_kit_ocr_capture_test.dart` | agent |
| UNV-E08 | ELEVATION §18.4:L4270 | same, in Point & Say | **Verified via UNV-E07 / P7-944** | agent |
| UNV-E09 | ELEVATION §18.5:L4573 | whether Pronunciation Game records audio | code trace + device test | agent |
| UNV-E10 | ELEVATION §18.6:L5260 | micro-mentor verification/safeguarding/payment flow | **Verified (P0-VER-10)**: verification and payment ABSENT; no client age gate; safeguarding partial (report, consent). Gaps are G9 blockers for minors. `docs/build/verification/P0-VER-10.md` | agent |
| UNV-E11 | ELEVATION §18.6:L5402 | consent/licensing of UGC recordings | ToS + model inspection; counsel if unclear | Tope |
| UNV-E12 | ELEVATION §18.7:L5608 | content of the wait/loading screen | **Verified (P0-VER-12)**: splash shows logo, tagline and at most one untranslated greeting; in-app loader shows a random greeting and fact. `docs/build/verification/P0-VER-12.md` | agent (T1) |
| UNV-E13 | ELEVATION §18.7:L5637 | role checks on staff tooling | authz test | agent |
| UNV-C01 | CURRICULUM §2.4:L312 | Igbo Ọnwụ orthography citation | linguist (EXT-11) | external |
| UNV-C02…C06 | CURRICULUM §2.4 | grammar purchases (Newman, Faraclas, Ashton, Poulos & Msimang, Emenanjo) | purchase list (EXT-22) | Tope |
| UNV-C04 | CURRICULUM §2.4:L392 | BAKITA Kiswahili Sanifu citation | linguist | external |
| UNV-C07 | CURRICULUM §2.4:L461 | no mature open Xhosa analyser | **Candidate found, maturity unconfirmed (P0-VER-20)**: CTexT/SADiLaR analyser (ctextcore v1.0.1); model licence and learner-text accuracy unchecked. Search log: 9 queries in `docs/build/verification/P0-VER-20.md` | agent |
| UNV-C08 | CURRICULUM §9.1:L789 | Studio effort 10–14 eng-weeks [estimate] | P4-080 card sum 11.5 eng-weeks (2026-10-25); calendar actuals after G4 | agent |
| UNV-C09 | CURRICULUM §9.4:L840 | isiXhosa voice $10k–25k [quote] | RFQ (EXT-12) | Tope |
| UNV-C10 | CURRICULUM §9.4:L844 | data licence costs [quotes] | RFQs (EXT-04…10) | Tope |
| — | CURRICULUM §2.4 (in CP rows) | NERDC Yoruba edition; ZulMorph local-use terms; NSC licence; Leipzig corpus sizes; Zulu/Xhosa Common Voice hours; Peace Corps per-item PD status; classic-dictionary copyright | one verification card each (`P0-VER-*`), capped web check, result into the licence register | agent / counsel |
