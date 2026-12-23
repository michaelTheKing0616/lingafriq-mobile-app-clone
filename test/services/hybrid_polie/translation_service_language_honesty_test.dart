import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/hybrid_polie/cache_service.dart';
import 'package:lingafriq/services/hybrid_polie/translation_language_codes.dart';
import 'package:lingafriq/services/hybrid_polie/translation_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _expectUnlabeledNllb(String? code) {
  expect(code, isNull);
  expect(code, isNot('eng_Latn'));
  expect(code, isNot('english'));
  expect(code, isNot('en'));
  expect(code, isNot('yor_Latn'));
  expect(code, isNot('yo'));
}

void _expectUnlabeledOffline(String? name) {
  expect(name, isNull);
  expect(name, isNot('english'));
  expect(name, isNot('en'));
  expect(name, isNot('yoruba'));
  expect(name, isNot('yo'));
  expect(name, isNot('swahili'));
}

void _expectHonestTranslationFailure(
  TranslationResult result, {
  required String sourceLang,
  required String targetLang,
}) {
  expect(result.translation, isEmpty);
  expect(result.translation, isNot('Hello'));
  expect(result.sourceLang, sourceLang);
  expect(result.targetLang, targetLang);
  expect(result.error, isNotNull);
  expect(result.model, isNot('NLLB-200-cached'));
  expect(result.model, isNot('MyMemory'));
  expect(result.model, isNot('fallback'));
  if (sourceLang.trim().isEmpty ||
      resolveTranslationToNllbCode(sourceLang) == null) {
    expect(result.sourceLang, isNot('eng_Latn'));
    if (sourceLang.trim().toLowerCase() != 'english') {
      expect(result.sourceLang, isNot('english'));
    }
  }
  if (targetLang.trim().isEmpty ||
      resolveTranslationToNllbCode(targetLang) == null) {
    expect(result.targetLang, isNot('eng_Latn'));
    if (targetLang.trim().toLowerCase() != 'english') {
      expect(result.targetLang, isNot('english'));
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('missing or blank language does not resolve to eng_Latn or english', () {
    for (final String missing in <String>['', '   ', '\t']) {
      _expectUnlabeledNllb(resolveTranslationToNllbCode(missing));
      _expectUnlabeledOffline(normalizeTranslationLanguageForOffline(missing));
    }
  });

  test('unmapped language does not resolve to eng_Latn or english', () {
    _expectUnlabeledNllb(resolveTranslationToNllbCode('Klingon'));
    _expectUnlabeledNllb(resolveTranslationToNllbCode('not-a-language'));
    expect(normalizeTranslationLanguageForOffline('Klingon'), 'klingon');
    expect(normalizeTranslationLanguageForOffline('Klingon'), isNot('english'));
  });

  test(
    'unrecognized FLORES-like code stays stored and does not become english',
    () {
      expect(resolveTranslationToNllbCode('lin_Latn'), 'lin_Latn');
      expect(normalizeTranslationLanguageForOffline('lin_Latn'), 'lin_Latn');
      expect(
        normalizeTranslationLanguageForOffline('lin_Latn'),
        isNot('english'),
      );
      expect(resolveTranslationToNllbCode('xyz_Latn'), 'xyz_Latn');
      expect(normalizeTranslationLanguageForOffline('xyz_Latn'), 'xyz_Latn');
      expect(
        normalizeTranslationLanguageForOffline('xyz_Latn'),
        isNot('english'),
      );
    },
  );

  test('stored mapped names and codes keep their existing mapped values', () {
    expect(resolveTranslationToNllbCode('yoruba'), 'yor_Latn');
    expect(resolveTranslationToNllbCode('yo'), 'yor_Latn');
    expect(resolveTranslationToNllbCode('hausa'), 'hau_Latn');
    expect(resolveTranslationToNllbCode('ha'), 'hau_Latn');
    expect(resolveTranslationToNllbCode('english'), 'eng_Latn');
    expect(resolveTranslationToNllbCode('en'), 'eng_Latn');
    expect(resolveTranslationToNllbCode('swahili'), 'swh_Latn');
    expect(resolveTranslationToNllbCode('sw'), 'swh_Latn');
    expect(resolveTranslationToNllbCode('Yoruba'), 'yor_Latn');
    expect(resolveTranslationToNllbCode('eng_Latn'), 'eng_Latn');
    expect(resolveTranslationToNllbCode('yor_Latn'), 'yor_Latn');
    expect(resolveTranslationToNllbCode('hau_Latn'), 'hau_Latn');
    expect(resolveTranslationToNllbCode('swh_Latn'), 'swh_Latn');

    expect(normalizeTranslationLanguageForOffline('yoruba'), 'yoruba');
    expect(normalizeTranslationLanguageForOffline('yo'), 'yoruba');
    expect(normalizeTranslationLanguageForOffline('hausa'), 'hausa');
    expect(normalizeTranslationLanguageForOffline('ha'), 'hausa');
    expect(normalizeTranslationLanguageForOffline('english'), 'english');
    expect(normalizeTranslationLanguageForOffline('en'), 'english');
    expect(normalizeTranslationLanguageForOffline('swahili'), 'swahili');
    expect(normalizeTranslationLanguageForOffline('sw'), 'swahili');
    expect(normalizeTranslationLanguageForOffline('eng_Latn'), 'english');
    expect(normalizeTranslationLanguageForOffline('yor_Latn'), 'yoruba');
  });

  test(
    'translate with missing or unmapped source or target fails without inventing English',
    () async {
      final TranslationService service = TranslationService();

      Future<void> expectFailed({
        required String sourceLang,
        required String targetLang,
      }) async {
        final TranslationResult result = await service.translate(
          text: 'Hello',
          sourceLang: sourceLang,
          targetLang: targetLang,
          useCache: false,
          allowOffline: false,
        );
        _expectHonestTranslationFailure(
          result,
          sourceLang: sourceLang,
          targetLang: targetLang,
        );
      }

      await expectFailed(sourceLang: '', targetLang: 'yoruba');
      await expectFailed(sourceLang: '   ', targetLang: 'yoruba');
      await expectFailed(sourceLang: 'english', targetLang: '');
      await expectFailed(sourceLang: 'english', targetLang: '   ');
      await expectFailed(sourceLang: 'Klingon', targetLang: 'yoruba');
      await expectFailed(sourceLang: 'english', targetLang: 'Klingon');
    },
  );

  test(
    'MyMemory and batch translate fail honestly for missing or unmapped languages',
    () async {
      final TranslationService service = TranslationService();

      expect(
        await service.translateWithMyMemory('Hello', '', 'yoruba'),
        isNull,
      );
      expect(
        await service.translateWithMyMemory('Hello', 'english', 'Klingon'),
        isNull,
      );

      final List<TranslationResult> batch = await service.translateBatch(
        texts: <String>['Hello'],
        sourceLang: '',
        targetLang: 'yo',
        useCache: false,
      );
      expect(batch, hasLength(1));
      _expectHonestTranslationFailure(
        batch.single,
        sourceLang: '',
        targetLang: 'yo',
      );
    },
  );

  test(
    'stored mapped languages still translate with those stored languages',
    () async {
      const List<List<String>> pairs = <List<String>>[
        <String>['english', 'yoruba', 'eng_Latn', 'yor_Latn'],
        <String>['en', 'yo', 'eng_Latn', 'yor_Latn'],
        <String>['hausa', 'ha', 'hau_Latn', 'hau_Latn'],
        <String>['swahili', 'sw', 'swh_Latn', 'swh_Latn'],
        <String>['eng_Latn', 'yor_Latn', 'eng_Latn', 'yor_Latn'],
      ];

      for (final List<String> pair in pairs) {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        await HybridPolieCache.cacheTranslation(
          text: 'Hello',
          sourceLang: pair[2],
          targetLang: pair[3],
          result: 'cached-${pair[0]}-${pair[1]}',
        );

        final TranslationResult result = await TranslationService().translate(
          text: 'Hello',
          sourceLang: pair[0],
          targetLang: pair[1],
          allowOffline: false,
        );

        expect(result.translation, 'cached-${pair[0]}-${pair[1]}');
        expect(result.sourceLang, pair[0]);
        expect(result.targetLang, pair[1]);
        expect(result.model, 'NLLB-200-cached');
      }
    },
  );

  test(
    'translation service no longer defaults missing languages to English',
    () {
      final String service = File(
        'lib/services/hybrid_polie/translation_service.dart',
      ).readAsStringSync();
      final String codes = File(
        'lib/services/hybrid_polie/translation_language_codes.dart',
      ).readAsStringSync();

      expect(service, isNot(contains("return 'eng_Latn'")));
      expect(service, isNot(contains("?? 'eng_Latn'")));
      expect(service, isNot(contains("return 'english'")));
      expect(codes, isNot(contains("return 'eng_Latn'")));
      expect(codes, isNot(contains("?? 'eng_Latn'")));
      expect(codes, isNot(contains("return 'english'")));
      expect(service, contains('resolveTranslationToNllbCode'));
      expect(service, contains('_missingLanguageResult'));
    },
  );
}
