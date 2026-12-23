import 'package:shared_preferences/shared_preferences.dart';

/// Cached target-language greeting shown on splash, including offline launch.
class SplashGreeting {
  const SplashGreeting({required this.languageCode, required this.text});

  final String languageCode;
  final String text;

  static const cacheKey = 'splash_greeting_cache';
  static const languageKey = 'learning_language';

  static const Map<String, String> byLanguage = {
    'yo': 'Báwo',
    'ha': 'Sannu',
    'ig': 'Ndewo',
    'sw': 'Habari',
    'zu': 'Sawubona',
    'am': 'ሰላም',
  };

  /// Stored slug forms this app writes for languages that already have a
  /// greeting. Profile sync and older onboarding can persist these slugs.
  static const Map<String, String> _slugToIso = {
    'yoruba': 'yo',
    'hausa': 'ha',
    'igbo': 'ig',
    'swahili': 'sw',
    'zulu': 'zu',
    'amharic': 'am',
  };

  /// Greeting for a stored language code or slug, or null when the value is
  /// missing, blank, or not a stored language with a greeting. Does not invent
  /// Yoruba for a missing or unknown language.
  static String? textFor(String? languageCode) {
    final code = languageCode?.trim().toLowerCase() ?? '';
    if (code.isEmpty) return null;
    final iso = _slugToIso[code] ?? code;
    return byLanguage[iso];
  }

  /// Reads the last greeting, or builds one from the stored learning language.
  ///
  /// Returns null when no greeting can be shown honestly. Missing or blank
  /// language is not cached as Yoruba.
  static Future<SplashGreeting?> load(SharedPreferences prefs) async {
    final cached = prefs.getString(cacheKey);
    if (cached != null && cached.contains('|')) {
      final split = cached.split('|');
      if (split.length >= 2 && split[1].trim().isNotEmpty) {
        return SplashGreeting(languageCode: split[0], text: split[1]);
      }
    }
    final language = prefs.getString(languageKey)?.trim() ?? '';
    if (language.isEmpty) return null;
    final text = textFor(language);
    if (text == null || text.isEmpty) return null;
    final greeting = SplashGreeting(
      languageCode: language.toLowerCase(),
      text: text,
    );
    await prefs.setString(cacheKey, '${greeting.languageCode}|${greeting.text}');
    return greeting;
  }
}
