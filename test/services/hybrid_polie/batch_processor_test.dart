import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/hybrid_polie/batch_processor.dart';
import 'package:lingafriq/services/hybrid_polie/translation_service.dart';

void main() {
  tearDown(() {
    TranslationBatchProcessor.resetTranslateOne();
    TranslationBatchProcessor.dispose();
  });

  test('batch translate returns the live translation, not the source text', () async {
    TranslationBatchProcessor.translateOne =
        ({
          required String text,
          required String sourceLang,
          required String targetLang,
        }) async {
          return TranslationResult(
            translation: 'Ẹ káàárọ̀',
            sourceText: text,
            sourceLang: sourceLang,
            targetLang: targetLang,
            model: 'test',
            confidence: 1,
          );
        };

    final String translated = await TranslationBatchProcessor.translate(
      text: 'Good morning',
      sourceLang: 'english',
      targetLang: 'yoruba',
    );
    expect(translated, 'Ẹ káàárọ̀');
    expect(translated, isNot('Good morning'));
  });

  test('batch translate fails when the translator returns no text', () async {
    TranslationBatchProcessor.translateOne =
        ({
          required String text,
          required String sourceLang,
          required String targetLang,
        }) async {
          return TranslationResult(
            translation: '  ',
            sourceText: text,
            sourceLang: sourceLang,
            targetLang: targetLang,
            model: 'test',
            confidence: 0,
          );
        };

    expect(
      TranslationBatchProcessor.translate(
        text: 'Good morning',
        sourceLang: 'english',
        targetLang: 'yoruba',
      ),
      throwsA(isA<StateError>()),
    );
  });
}
