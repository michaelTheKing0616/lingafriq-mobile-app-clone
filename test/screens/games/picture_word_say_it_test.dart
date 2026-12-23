import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/games/picture_word_association_screen.dart';

void main() {
  test('scorer unavailable, error, unsure, or fallback gives no numeric score',
      () {
    expect(
      pictureWordSayItOutcomeFromResponse(503, {'score': 0.9}).verifiedScore,
      isNull,
    );
    expect(
      pictureWordSayItOutcomeFromResponse(200, {
        'retryable': true,
        'score': 0.9,
      }).verifiedScore,
      isNull,
    );
    expect(
      pictureWordSayItOutcomeFromResponse(200, {
        'status': 'unsure',
        'score': 0.9,
      }).verifiedScore,
      isNull,
    );
    expect(
      pictureWordSayItOutcomeFromResponse(200, {
        'model': 'fallback',
        'score': 0.9,
      }).verifiedScore,
      isNull,
    );
    expect(
      pictureWordSayItOutcomeFromResponse(200, {
        'syllables': [
          {'correct': true},
        ],
      }).verifiedScore,
      isNull,
    );
  });

  test('verified server score is passed through unchanged', () {
    expect(
      pictureWordSayItOutcomeFromResponse(200, {'score': 0.82}).verifiedScore,
      0.82,
    );
    expect(
      pictureWordSayItOutcomeFromResponse(200, {'overall_score': 74})
          .verifiedScore,
      74,
    );
  });
}
