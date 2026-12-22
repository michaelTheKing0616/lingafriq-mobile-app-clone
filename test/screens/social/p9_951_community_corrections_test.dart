import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/social/community_corrections_screen.dart';

void main() {
  test('P9-951 feed item parses native verification fields', () {
    final item = NativeCorrectionFeedItem.fromJson({
      'id': 'ncs_1',
      'language': 'yo',
      'originalText': 'Báwo ni?',
      'correctedText': 'Báwo ni?',
      'status': 'answered',
      'native_verified': true,
      'reputation_score': 0.82,
      'helpful_count': 2,
      'content_qa_routed': true,
    });
    expect(item.nativeVerified, isTrue);
    expect(item.reputationScore, 0.82);
    expect(item.contentQaRouted, isTrue);
    expect(item.helpfulCount, 2);
    expect(item.status, 'answered');
    expect(item.language, 'yo');
    expect(item.hasStoredLanguage, isTrue);
  });

  test('P9-951 feed item does not invent pending, zero counts, or reputation', () {
    final item = NativeCorrectionFeedItem.fromJson({
      'id': 'ncs_missing',
      'language': 'yo',
      'originalText': 'Bawo ni',
      'correctedText': 'Báwo ni?',
    });
    expect(item.status, isNull);
    expect(item.status, isNot('pending'));
    expect(item.helpfulCount, isNull);
    expect(item.reputationScore, isNull);
    expect(item.hasStoredCorrectionText, isTrue);
  });

  test('P9-951 missing or blank language stays unlabeled', () {
    final missing = NativeCorrectionFeedItem.fromJson({
      'id': 'ncs_missing_language',
      'originalText': 'Bawo ni',
      'correctedText': 'Báwo ni?',
    });
    final blank = NativeCorrectionFeedItem.fromJson({
      'id': 'ncs_blank_language',
      'language': '   ',
      'originalText': 'Bawo ni',
      'correctedText': 'Báwo ni?',
    });
    final empty = NativeCorrectionFeedItem.fromJson({
      'id': 'ncs_empty_language',
      'language': '',
      'originalText': 'Bawo ni',
      'correctedText': 'Báwo ni?',
    });

    expect(missing.language, isEmpty);
    expect(missing.hasStoredLanguage, isFalse);
    expect(missing.language, isNot('General'));
    expect(missing.language, isNot('Yoruba'));
    expect(missing.language, isNot('yo'));
    expect(blank.language, isEmpty);
    expect(blank.hasStoredLanguage, isFalse);
    expect(blank.language, isNot('General'));
    expect(blank.language, isNot('Yoruba'));
    expect(empty.language, isEmpty);
    expect(empty.hasStoredLanguage, isFalse);
  });

  test('P9-951 stored language is kept', () {
    final item = NativeCorrectionFeedItem.fromJson({
      'id': 'ncs_stored_language',
      'language': 'yo',
      'originalText': 'Bawo ni',
      'correctedText': 'Báwo ni?',
    });
    expect(item.language, 'yo');
    expect(item.hasStoredLanguage, isTrue);
  });

  test('P9-951 stored zero helpful count is kept', () {
    final item = NativeCorrectionFeedItem.fromJson({
      'id': 'ncs_zero',
      'language': 'yo',
      'originalText': 'Bawo ni',
      'correctedText': 'Báwo ni?',
      'helpful_count': 0,
    });
    expect(item.helpfulCount, 0);
  });
}
