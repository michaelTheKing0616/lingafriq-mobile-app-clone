import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/hybrid_polie/translation_service.dart';
import 'package:lingafriq/services/media_import_service.dart';

class _RecordingTranslationService extends TranslationService {
  final List<String> sourceLangs = <String>[];

  @override
  Future<TranslationResult> translate({
    required String text,
    required String sourceLang,
    required String targetLang,
    bool useCache = true,
    bool includePhraseBreakdown = true,
    bool allowOffline = true,
    String? llmModel,
  }) async {
    sourceLangs.add(sourceLang);
    return TranslationResult(
      translation: 'stored-translation',
      sourceText: text,
      sourceLang: sourceLang,
      targetLang: targetLang,
      model: 'test-nllb',
      confidence: 1.0,
    );
  }
}

void _expectUnlabeled(String? language) {
  expect(language, isNull);
  expect(language, isNot('english'));
  expect(language, isNot('English'));
  expect(language, isNot('yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('swahili'));
  expect(language, isNot('Swahili'));
  expect(language, isNot('unknown'));
  expect(language, isNot('Unknown'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('missing, null, or blank detected language stays unlabeled', () {
    _expectUnlabeled(storedMediaImportDetectedLanguage(null));
    _expectUnlabeled(storedMediaImportDetectedLanguage(''));
    _expectUnlabeled(storedMediaImportDetectedLanguage('   '));
    _expectUnlabeled(storedMediaImportDetectedLanguage('\t'));
  });

  test(
    'stored yoruba, yo, hausa, or english still uses that stored language',
    () {
      expect(storedMediaImportDetectedLanguage('yoruba'), 'yoruba');
      expect(storedMediaImportDetectedLanguage('yo'), 'yo');
      expect(storedMediaImportDetectedLanguage('hausa'), 'hausa');
      expect(storedMediaImportDetectedLanguage('english'), 'english');
      expect(storedMediaImportDetectedLanguage('  yoruba  '), 'yoruba');
      expect(storedMediaImportDetectedLanguage('  yo  '), 'yo');
      expect(storedMediaImportDetectedLanguage('  hausa  '), 'hausa');
      expect(storedMediaImportDetectedLanguage('  english  '), 'english');
    },
  );

  test(
    'media import source does not invent english for a missing detected language',
    () {
      final String source = File(
        'lib/services/media_import_service.dart',
      ).readAsStringSync();
      expect(source, isNot(contains("detectedLanguage ?? 'english'")));
      expect(source, isNot(contains('detectedLanguage ?? "english"')));
      expect(source, isNot(contains("?? 'english'")));
      expect(source, isNot(contains('?? "english"')));
      expect(source, isNot(contains("return 'english'")));
      expect(source, isNot(contains("return 'unknown'")));
      expect(source, contains('storedMediaImportDetectedLanguage'));
    },
  );

  test(
    'missing or blank detected language skips translation and is not sent as english',
    () async {
      for (final String? missing in <String?>[null, '', '   ']) {
        final _RecordingTranslationService translator =
            _RecordingTranslationService();
        final MediaImportService service = MediaImportService(
          translationService: translator,
        );

        final String? translated = await service.translateExtractedText(
          extractedText: 'Mo n lo si oja',
          detectedLanguage: missing,
          targetLang: 'english',
        );

        expect(translated, isNull);
        expect(translator.sourceLangs, isEmpty);
      }
    },
  );

  test('stored yoruba, yo, hausa, or english is sent to translation', () async {
    for (final String stored in <String>['yoruba', 'yo', 'hausa', 'english']) {
      final _RecordingTranslationService translator =
          _RecordingTranslationService();
      final MediaImportService service = MediaImportService(
        translationService: translator,
      );

      final String? translated = await service.translateExtractedText(
        extractedText: 'Mo n lo si oja',
        detectedLanguage: stored,
        targetLang: 'igbo',
      );

      expect(translator.sourceLangs, <String>[stored]);
      expect(translated, 'stored-translation');
    }
  });

  test(
    'missing detected language stays unlabeled on the import result and prompt',
    () {
      final MediaImportResult missing = MediaImportResult(
        extractedText: 'Mo n lo si oja',
        detectedLanguage: storedMediaImportDetectedLanguage(null),
        success: true,
      );
      _expectUnlabeled(missing.detectedLanguage);

      final String prompt = MediaImportService().buildAIPrompt(missing);
      expect(prompt, isNot(contains('Detected language:')));
      expect(
        prompt.toLowerCase(),
        isNot(contains('detected language: english')),
      );
      expect(
        prompt.toLowerCase(),
        isNot(contains('detected language: yoruba')),
      );
      expect(
        prompt.toLowerCase(),
        isNot(contains('detected language: swahili')),
      );
    },
  );
}
