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

  static String textFor(String? languageCode) {
    final code = (languageCode ?? 'yo').toLowerCase();
    return byLanguage[code] ?? byLanguage['yo']!;
  }

  /// Reads the last greeting, or builds one from the stored learning language.
  static Future<SplashGreeting> load(SharedPreferences prefs) async {
    final cached = prefs.getString(cacheKey);
    if (cached != null && cached.contains('|')) {
      final split = cached.split('|');
      if (split.length >= 2 && split[1].trim().isNotEmpty) {
        return SplashGreeting(languageCode: split[0], text: split[1]);
      }
    }
    final language = prefs.getString(languageKey) ?? 'yo';
    final greeting = SplashGreeting(
      languageCode: language,
      text: textFor(language),
    );
    await prefs.setString(cacheKey, '${greeting.languageCode}|${greeting.text}');
    return greeting;
  }
}
