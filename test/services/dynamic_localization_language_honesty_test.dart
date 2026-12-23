import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/localization/dynamic_localization_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _expectUnlabeledLanguage() {
  expect(DynamicLocalizationService.currentLanguage, isNull);
  expect(
    DynamicLocalizationService.currentLanguage,
    isNot(AppLanguage.english),
  );
  expect(DynamicLocalizationService.currentLanguage?.name, isNot('English'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await DynamicLocalizationService.initialize();
  });

  test(
    'missing saved preference stays unlabeled and is not persisted as en',
    () async {
      _expectUnlabeledLanguage();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_language'), isNull);
      expect(prefs.containsKey('app_language'), isFalse);
    },
  );

  test('null or blank saved preference stays unlabeled', () async {
    for (final stored in <String?>[null, '', '   ', '\t']) {
      SharedPreferences.setMockInitialValues(
        stored == null
            ? <String, Object>{}
            : <String, Object>{'app_language': stored},
      );
      await DynamicLocalizationService.initialize();
      _expectUnlabeledLanguage();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_language'), stored);
      expect(prefs.getString('app_language'), isNot('en'));
    }
  });

  test(
    'unknown language code does not fall back to English or persist en',
    () async {
      await DynamicLocalizationService.setLanguage('xx-not-a-locale');
      _expectUnlabeledLanguage();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_language'), isNull);
      expect(prefs.getString('app_language'), isNot('en'));
    },
  );

  test('initialize with an unknown stored code stays unlabeled', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'app_language': 'xx-not-a-locale',
    });
    await DynamicLocalizationService.initialize();
    _expectUnlabeledLanguage();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_language'), 'xx-not-a-locale');
    expect(prefs.getString('app_language'), isNot('en'));
  });

  test('stored supported codes still load as those languages', () async {
    const storedCodes = <String, AppLanguage>{
      'en': AppLanguage.english,
      'yo': AppLanguage.yoruba,
      'sw': AppLanguage.swahili,
      'ha': AppLanguage.hausa,
      'ig': AppLanguage.igbo,
      'fr': AppLanguage.french,
    };

    for (final entry in storedCodes.entries) {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'app_language': entry.key,
      });
      await DynamicLocalizationService.initialize();
      expect(DynamicLocalizationService.currentLanguage, entry.value);
      expect(DynamicLocalizationService.currentLocale.languageCode, entry.key);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_language'), entry.key);
    }
  });

  test(
    'stored english maps to English when the identifier is stored',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'app_language': 'english',
      });
      await DynamicLocalizationService.initialize();
      expect(DynamicLocalizationService.currentLanguage, AppLanguage.english);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_language'), 'en');
    },
  );

  test('source does not invent English for missing or unknown language', () {
    final source = File(
      'lib/services/localization/dynamic_localization_service.dart',
    ).readAsStringSync();
    expect(source, isNot(contains('orElse: () => AppLanguage.english')));
    expect(source, isNot(contains('_currentLanguage = AppLanguage.english')));
    expect(source, contains('AppLanguage? _currentLanguage'));
  });

  test(
    'main still applies onboarding or device language when app_language is missing',
    () {
      final source = File('lib/main.dart').readAsStringSync();
      expect(source, contains("prefs.getString('app_language')"));
      expect(source, contains("prefs.getString('proficiency_language')"));
      expect(source, contains('_detectLanguageFromLocale'));
      expect(
        source,
        contains('await DynamicLocalizationService.setLanguage(profLang)'),
      );
      expect(
        source,
        contains(
          'await DynamicLocalizationService.setLanguage(detectedLanguage.code)',
        ),
      );
    },
  );
}
