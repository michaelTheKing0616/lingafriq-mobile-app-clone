import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/screens/games/word_match_audio_game.dart';

LocalVocabulary _word({
  required String id,
  required String word,
  required String translation,
  String? audioPath,
}) {
  return LocalVocabulary(
    id: id,
    word: word,
    translation: translation,
    language: 'Hausa',
    audioPath: audioPath,
    lastReviewedAt: DateTime.utc(2026, 1, 1),
    totalReviews: 1,
  );
}

PhraseCard _fallbackCard() {
  return PhraseCard(
    cardId: 'hausa_card_0',
    language: 'Hausa',
    text: 'Sannu',
    ascii: 'Sannu',
    gloss: 'Hello',
    level: 'A0',
    tags: const ['universal-fallback'],
    audioNativeUrl: 'https://cdn.example/sannu.mp3',
  );
}

void main() {
  test('missing due and reviewed words stay empty and ignore fallback cards', () {
    final result = selectWordMatchAudioPairs(
      due: const [],
      reviewed: const [],
      loadedCards: [_fallbackCard()],
    );

    expect(result.kind, WordMatchAudioLoadKind.empty);
    expect(result.pairs, isEmpty);
  });

  test('learner words without real audio are unavailable and invent no playback', () {
    final result = selectWordMatchAudioPairs(
      due: [
        _word(id: '1', word: 'Ruwa', translation: 'Water'),
        _word(id: '2', word: 'Abinci', translation: 'Food'),
      ],
      reviewed: const [],
      loadedCards: const [],
    );

    expect(result.kind, WordMatchAudioLoadKind.audioUnavailable);
    expect(result.pairs, isEmpty);
    expect(wordMatchAudioHasRealAudio(null), isFalse);
    expect(wordMatchAudioHasRealAudio(''), isFalse);
  });
}
