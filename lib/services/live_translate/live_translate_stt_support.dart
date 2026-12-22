import 'package:lingafriq/utils/supported_languages.dart';

/// Languages the live-translate picker may send. English is a source/target
/// even though it is not in [SupportedLanguages].
List<String> liveTranslateLanguageChoices() {
  return <String>['english', ...SupportedLanguages.allLanguages];
}

/// Canonical picker key, or null when [raw] is not on the allowlist.
String? normalizeLiveTranslateLanguage(String? raw) {
  final trimmed = raw?.trim().toLowerCase();
  if (trimmed == null || trimmed.isEmpty) return null;
  if (trimmed == 'english' || trimmed == 'en') return 'english';
  if (SupportedLanguages.allLanguages.contains(trimmed)) return trimmed;
  return SupportedLanguages.getKeyFromCode(trimmed);
}

/// On-device [speech_to_text] is treated as English-only. African source
/// languages need server ASR; this client does not invent a transcript.
bool liveTranslateOnDeviceSttSupports(String languageCode) {
  return normalizeLiveTranslateLanguage(languageCode) == 'english';
}
