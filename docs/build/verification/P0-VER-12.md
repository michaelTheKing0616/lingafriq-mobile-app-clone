charter: v2

# P0-VER-12: Wait and loading screen content (2027-01-02)

Claim (`docs/source/ELEVATION.md:5612`): the splash is a plain wait screen. `lib/screens/splash/splash_screen.dart:11` renders `SplashScreenMaterial3`.

## Splash (the anchored screen)

| Content | Where | Learner-useful |
|---|---|---|
| Animated logo on a gradient | `lib/screens/splash/splash_screen_material3.dart:164` | No |
| One greeting in the target language, no translation | `lib/screens/splash/splash_screen_material3.dart:186` | Limited |
| Progress spinner after 1.2 s | `lib/screens/splash/splash_ready_gate.dart:11` | No |
| Tagline "Connecting Africa Through Language" | `lib/screens/splash/splash_screen_material3.dart:200` | No |
| Error text and Retry | `lib/screens/splash/splash_screen_material3.dart:222` | No |

The greeting covers six languages (`lib/screens/splash/splash_greeting.dart:13`). It is omitted for other or missing languages (`lib/screens/splash/splash_greeting.dart:58`) and on the bootstrap splash (`lib/main.dart:207`). A cached greeting wins over the current language (`lib/screens/splash/splash_greeting.dart:52`) and nothing else clears that cache. The offline note (`lib/screens/splash/splash_screen_material3.dart:214`) is never enabled in `lib/`.

## In-app loading screen

`DynamicLoadingScreen` is used by five screens and `lib/widgets/screen_wrapper.dart:25`.

| Content | Where | Learner-useful |
|---|---|---|
| Country flag and name | `lib/screens/loading/dynamic_loading_screen.dart:381` | No |
| Greeting with English translation | `lib/screens/loading/dynamic_loading_screen.dart:403` | Partly |
| "Did you know?" fact | `lib/screens/loading/dynamic_loading_screen.dart:470` | Partly |
| Status text and progress percentage | `lib/screens/loading/dynamic_loading_screen.dart:501`, `lib/screens/loading/dynamic_loading_screen.dart:545` | No |

Content comes from the backend first (`lib/providers/loading_screen_provider.dart:46`; backend content not inspected), then from 34 local entries in 12 languages (`lib/models/loading_screen_content.dart:54`). Limits: the pick ignores the learner's language (`lib/providers/loading_screen_provider.dart:93`; `setContentByLanguage` has no caller); local Yoruba greetings lack tone marks (`lib/models/loading_screen_content.dart:83`); facts conflict (Swahili 200 million at `lib/models/loading_screen_content.dart:74`, 100 million at `lib/screens/loading/dynamic_loading_screen.dart:120`); local images are missing, so a placeholder shows (`lib/screens/loading/dynamic_loading_screen.dart:353`).

**Verdict: Verified.** The splash is still mostly a plain wait, with one untranslated greeting at best.
