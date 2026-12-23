// Dynamic Localization Service - Manages app language and localization
// Supports runtime language switching and RTL languages

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'dart:ui' as ui show TextDirection;

enum AppLanguage {
  english('en', 'English'),
  french('fr', 'Français'),
  portuguese('pt', 'Português'),
  spanish('es', 'Español'),
  arabic('ar', 'العربية'),
  yoruba('yo', 'Yorùbá'),
  hausa('ha', 'Hausa'),
  igbo('ig', 'Igbo'),
  swahili('sw', 'Kiswahili'),
  zulu('zu', 'isiZulu'),
  xhosa('xh', 'isiXhosa'),
  amharic('am', 'አማርኛ'),
  twi('tw', 'Twi'),
  afrikaans('af', 'Afrikaans'),
  pidgin('pcm', 'Nigerian Pidgin'),
  wolof('wo', 'Wolof'),
  somali('so', 'Soomaali'),
  tigrinya('ti', 'ትግርኛ'),
  shona('sn', 'ChiShona'),
  lingala('ln', 'Lingála'),
  kinyarwanda('rw', 'Ikinyarwanda'),
  malagasy('mg', 'Malagasy'),
  sesotho('st', 'Sesotho'),
  setswana('tn', 'Setswana');

  final String code;
  final String name;
  const AppLanguage(this.code, this.name);

  /// Display name for the language (alias for name)
  String get displayName => name;
}

class DynamicLocalizationService {
  static const String _prefKey = 'app_language';

  /// Flutter still needs a locale to render widgets. This value is render-only:
  /// it is never written to `app_language` and is not reported as the current
  /// language when no preference is stored.
  static const Locale _technicalRenderLocale = Locale('en');

  static AppLanguage? _currentLanguage;
  static Locale _currentLocale = _technicalRenderLocale;

  // Notifier to trigger UI rebuilds when language changes
  static final ValueNotifier<Locale> _localeNotifier = ValueNotifier<Locale>(
    _technicalRenderLocale,
  );
  static ValueNotifier<Locale> get localeNotifier => _localeNotifier;

  /// Resolve a stored preference to a supported [AppLanguage].
  ///
  /// Matches ISO codes and, when present, enum identifiers such as `english`.
  /// Missing, blank, or unknown values stay unlabeled.
  static AppLanguage? languageFromStoredValue(String? stored) {
    final normalized = stored?.trim().toLowerCase() ?? '';
    if (normalized.isEmpty) {
      return null;
    }
    for (final language in AppLanguage.values) {
      if (language.code.toLowerCase() == normalized) {
        return language;
      }
      final enumId = language.toString().split('.').last.toLowerCase();
      if (enumId == normalized) {
        return language;
      }
    }
    return null;
  }

  /// Initialize localization service (static).
  ///
  /// If the user has never saved a preference, the current language stays
  /// unlabeled and `app_language` is not written so [main] can apply device
  /// locale or onboarding can apply `proficiency_language` first.
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString(_prefKey);
    final resolved = languageFromStoredValue(languageCode);
    if (resolved != null) {
      await setLanguage(resolved.code);
    } else {
      _applyUnlabeledRenderState();
    }
  }

  static void _applyUnlabeledRenderState() {
    _currentLanguage = null;
    _currentLocale = _technicalRenderLocale;
    Intl.defaultLocale = _technicalRenderLocale.languageCode;
    _localeNotifier.value = _currentLocale;
  }

  /// Get current language. Null when no supported preference is stored.
  static AppLanguage? get currentLanguage => _currentLanguage;

  /// Get current locale. When language is unlabeled this is a technical
  /// render locale only and is not persisted as English.
  static Locale get currentLocale => _currentLocale;

  /// Set app language (static).
  ///
  /// Unknown, missing, or blank codes are ignored: they do not fall back to
  /// English and do not persist `en`.
  static Future<void> setLanguage(String languageCode) async {
    final language = languageFromStoredValue(languageCode);
    if (language == null) {
      return;
    }

    _currentLanguage = language;
    _currentLocale = Locale(language.code);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, language.code);

    // Update Intl locale
    Intl.defaultLocale = language.code;

    // Notify listeners to trigger UI rebuild
    _localeNotifier.value = _currentLocale;
  }

  /// Get all supported languages
  static List<AppLanguage> getSupportedLanguages() {
    return AppLanguage.values;
  }

  /// Check if language is RTL
  static bool isRTL(String? languageCode) {
    // Arabic and Hebrew are RTL languages
    if (languageCode == null) return false;
    final rtlLanguages = ['ar', 'he', 'fa', 'ur'];
    return rtlLanguages.contains(languageCode.toLowerCase());
  }

  /// Get text direction for current language
  static ui.TextDirection getTextDirection() {
    final bool isRightToLeft = isRTL(_currentLanguage?.code);
    // Use dart:ui TextDirection to avoid conflict with intl package
    return isRightToLeft ? ui.TextDirection.rtl : ui.TextDirection.ltr;
  }
}
