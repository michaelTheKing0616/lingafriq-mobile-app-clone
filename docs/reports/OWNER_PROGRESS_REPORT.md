# Owner progress report

Date: 22 Dec 2026 (Africa/Lagos). Branch: `grokbuild/fix-critical-games`. Base: `cloud-handoff`.

## What learners can do now
- Play shelves list every built catalog game and open the real game screen.
- Village School opens Live Classroom for allowed ages. Under-13 sees the guardian consent path.
- Village circles, square, status, clips, radio, elder hut, corrections, and create open the real screens after the existing age and level gates.
- Polie conversation shows the English line by default.
- Dead buttons on Polie, snaps, feed, search, market, and share now do a real action or an honest save.
- Point and Say asks for camera permission with a rationale. The 15MB model is downloaded after install. The 40MB APK gate is unchanged.
- Live Translate tries websocket, then polling.

## Still open
- Groq `llama-3.3` is still the named client default in several AI controllers. Gemini-via-backend is used for some African-language dialogue, then falls back to the dialogue gateway.
- Pronunciation karaoke now opens Echo Karaoke, which scores when the scorer is available. Pronunciation duel and the tutor banner still say scoring is coming soon.
- Batch translate still returns the source text.
- Yoruba and other African locale ARBs still leave most UI strings in English.
- UI_PASS FAIL screens are not yet reworked.
- Backend safety holes (classroom join, unknown-age DMs, reply room checks) cannot be fixed from this mobile checkout.

## Verification
- `flutter test test/navigation/hub_village_test.dart test/screens/social_audio/social_audio_test.dart` passed.
- Analyze of the High-fix Dart files: no warnings after the unused import and context-gap fixes.
- Device, nginx, LiveKit token, hosted model URL, and measured APK size are unverified here.

## Blocked
Admin and backend repos are not visible. No PAT, SSH, or copied keys were used.
