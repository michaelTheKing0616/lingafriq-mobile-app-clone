import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/translation_quality_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _feedbackJson({
  Object? sourceLang = 'en',
  Object? targetLang = 'yo',
  bool includeSourceLang = true,
  bool includeTargetLang = true,
  String rating = 'good',
}) {
  return <String, dynamic>{
    'id': 'feedback-1',
    'sourceText': 'Hello',
    'translatedText': 'Sannu',
    if (includeSourceLang) 'sourceLang': sourceLang,
    if (includeTargetLang) 'targetLang': targetLang,
    'model': 'google-translate',
    'rating': rating,
    'timestamp': '2026-12-01T10:00:00.000Z',
  };
}

void _expectUnlabeledLanguage(String language) {
  expect(language, isEmpty);
  expect(language, isNot('en'));
  expect(language, isNot('yo'));
  expect(language, isNot('English'));
  expect(language, isNot('Yoruba'));
  expect(language, isNot('yoruba'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('missing sourceLang and targetLang stay empty and do not become en or yo', () {
    final missing = TranslationFeedback.fromJson(
      _feedbackJson(includeSourceLang: false, includeTargetLang: false),
    );
    final nullLangs = TranslationFeedback.fromJson(
      _feedbackJson(sourceLang: null, targetLang: null),
    );

    _expectUnlabeledLanguage(missing.sourceLang);
    _expectUnlabeledLanguage(missing.targetLang);
    _expectUnlabeledLanguage(nullLangs.sourceLang);
    _expectUnlabeledLanguage(nullLangs.targetLang);
  });

  test('blank sourceLang and targetLang stay empty and do not become en or yo', () {
    final empty = TranslationFeedback.fromJson(
      _feedbackJson(sourceLang: '', targetLang: ''),
    );
    final whitespace = TranslationFeedback.fromJson(
      _feedbackJson(sourceLang: '   ', targetLang: '\t'),
    );

    _expectUnlabeledLanguage(empty.sourceLang);
    _expectUnlabeledLanguage(empty.targetLang);
    _expectUnlabeledLanguage(whitespace.sourceLang);
    _expectUnlabeledLanguage(whitespace.targetLang);
  });

  test('stored yo, yoruba, hausa, ha, and en still round-trip', () {
    const storedPairs = <List<String>>[
      <String>['en', 'yo'],
      <String>['en', 'yoruba'],
      <String>['en', 'hausa'],
      <String>['en', 'ha'],
      <String>['yoruba', 'en'],
      <String>['hausa', 'en'],
    ];

    for (final pair in storedPairs) {
      final loaded = TranslationFeedback.fromJson(
        _feedbackJson(sourceLang: pair[0], targetLang: pair[1]),
      );
      expect(loaded.sourceLang, pair[0]);
      expect(loaded.targetLang, pair[1]);

      final roundTrip = TranslationFeedback.fromJson(loaded.toJson());
      expect(roundTrip.sourceLang, pair[0]);
      expect(roundTrip.targetLang, pair[1]);
    }
  });

  test('existing translation quality rating and payload fields still load', () {
    final loaded = TranslationFeedback.fromJson(
      _feedbackJson(sourceLang: 'en', targetLang: 'yo', rating: 'excellent'),
    );

    expect(loaded.id, 'feedback-1');
    expect(loaded.sourceText, 'Hello');
    expect(loaded.translatedText, 'Sannu');
    expect(loaded.model, 'google-translate');
    expect(loaded.rating, TranslationRating.excellent);
    expect(loaded.ratingScore, 1.0);
    expect(loaded.toJson()['sourceLang'], 'en');
    expect(loaded.toJson()['targetLang'], 'yo');
  });

  test('persisted feedback with missing languages stays unlabeled after load', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'translation_feedback': json.encode(<Map<String, dynamic>>[
        _feedbackJson(includeSourceLang: false, includeTargetLang: false),
      ]),
    });

    final service = TranslationQualityService();
    await service.initialize();
    final exported = service.exportFeedback();

    expect(exported, hasLength(1));
    _expectUnlabeledLanguage(exported.single['sourceLang'] as String);
    _expectUnlabeledLanguage(exported.single['targetLang'] as String);
  });

  test('feedback widget and service do not invent en or yo for missing languages', () {
    final service = File(
      'lib/services/translation_quality_service.dart',
    ).readAsStringSync();
    final widget = File(
      'lib/widgets/translation_feedback_widget.dart',
    ).readAsStringSync();

    expect(service, isNot(contains("json['sourceLang'] ?? 'en'")));
    expect(service, isNot(contains("json['targetLang'] ?? 'yo'")));
    expect(widget, isNot(contains("?? 'en'")));
    expect(widget, isNot(contains("?? 'yo'")));
    expect(widget, isNot(contains('Try again')));
  });
}
