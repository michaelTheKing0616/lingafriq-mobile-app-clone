import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/screens/games/memory_map_screen.dart';

LocalVocabulary _word({
  required String id,
  required String word,
  required String translation,
  String? audioPath,
  String? category,
}) {
  return LocalVocabulary(
    id: id,
    word: word,
    translation: translation,
    language: 'Hausa',
    audioPath: audioPath,
    category: category,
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

PhraseCard _sampleCard() {
  return PhraseCard(
    cardId: 'sample_hausa_1',
    language: 'Hausa',
    text: 'Ruwa',
    ascii: 'Ruwa',
    gloss: 'Water',
    level: 'A0',
    tags: const ['sample'],
    audioNativeUrl: 'https://cdn.example/ruwa.mp3',
  );
}

void main() {
  test('missing reviewed words stay empty and ignore fallback and sample cards', () {
    final result = selectMemoryMapPairs(
      reviewed: const [],
      loadedCards: [_fallbackCard(), _sampleCard()],
    );

    expect(result.kind, MemoryMapLoadKind.empty);
    expect(result.pairs, isEmpty);
    expect(memoryMapIsFallbackCard(_fallbackCard()), isTrue);
    expect(memoryMapIsFallbackCard(_sampleCard()), isTrue);
  });

  test('family deck without reviewed kinship items is unavailable', () {
    final result = selectMemoryMapPairs(
      reviewed: [
        _word(id: '1', word: 'Ruwa', translation: 'Water'),
        _word(id: '2', word: 'Abinci', translation: 'Food'),
        _word(id: '3', word: 'Gida', translation: 'House'),
      ],
      loadedCards: const [],
      deck: MemoryMapDeck.family,
    );

    expect(result.kind, MemoryMapLoadKind.familyUnavailable);
    expect(result.pairs, isEmpty);
  });

  test('missing audio is reported and invents no playback path', () {
    expect(memoryMapHasRealAudio(null), isFalse);
    expect(memoryMapHasRealAudio(''), isFalse);
    expect(memoryMapHasRealAudio('   '), isFalse);

    final result = selectMemoryMapPairs(
      reviewed: [
        _word(id: '1', word: 'Ruwa', translation: 'Water'),
        _word(id: '2', word: 'Abinci', translation: 'Food'),
        _word(id: '3', word: 'Gida', translation: 'House'),
      ],
      loadedCards: const [],
    );

    expect(result.kind, MemoryMapLoadKind.ready);
    expect(result.pairs, hasLength(3));
    expect(
      result.pairs.every((pair) => !memoryMapHasRealAudio(pair.audioPath)),
      isTrue,
    );
  });
}
