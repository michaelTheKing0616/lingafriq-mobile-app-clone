import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/quiz/interactive/interactive_practice.dart';
import 'package:lingafriq/screens/quiz/interactive/picture_vocab.dart';

const _yorubaLesson = <PracticePair>[
  PracticePair('Omi', 'water'),
  PracticePair('Oúnjẹ', 'food'),
  PracticePair('Ilé', 'house'),
  PracticePair('Mọ́tò', 'car'),
  PracticePair('Ọjà', 'market'),
  PracticePair('Owó', 'money'),
  PracticePair('Ìyá', 'mother'),
  PracticePair('Bàbá', 'father'),
  PracticePair('Ẹ̀bí', 'family'),
  PracticePair('ọmọ', 'child'),
  PracticePair('ọ̀nà', 'road'),
  PracticePair('Ata', 'pepper'),
  PracticePair('Aṣọ', 'clothing'),
  PracticePair('ẹran', 'meat'),
  PracticePair('àgbàdo', 'corn'),
  PracticePair('adiye', 'chicken'),
];

const _smallLesson = <PracticePair>[
  PracticePair('Ilé', 'house'),
  PracticePair('Omi', 'water'),
  PracticePair('Ata', 'pepper'),
  PracticePair('Owó', 'money'),
];

List<String> _sig(List<PracticeExercise> r) => [
  for (final e in r) '${e.style.name}:${e.data}',
];

PracticeExercise? _find(List<PracticeExercise> r, PracticeStyle s) {
  for (final e in r) {
    if (e.style == s) return e;
  }
  return null;
}

String _n(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');

void main() {
  group('smart distractors', () {
    test('every picture concept has a semantic category', () {
      for (final c in kPictureVocab.keys) {
        expect(pictureCategoryOf(c), isNotNull, reason: c);
      }
    });

    test('picture distractors exclude same word or same photo', () {
      final words = pictureWordsFor('yoruba');
      final photos = {
        for (final c in words.keys) c: 'photo/$c.jpg',
        'chicken': 'photo/meat.jpg', // pretend identical photo
      };
      final d = pictureDistractorConcepts('meat', words, photos);
      expect(d, isNot(contains('meat')));
      expect(d, isNot(contains('chicken')));
      final sameWord = {...words, 'food': words['water']!};
      expect(
        pictureDistractorConcepts('water', sameWord, const {}),
        isNot(contains('food')),
      );
    });

    test('meat and chicken stay distinct concepts with distinct words', () {
      final words = pictureWordsFor('yoruba');
      expect(words['meat'], 'ẹran');
      expect(words['chicken'], 'adiye');
      expect(
        pictureDistractorConcepts('meat', words, const {}),
        contains('chicken'),
      );
    });

    test('image-choice tiles are distinct concepts of the language', () {
      var checked = 0;
      for (var seed = 0; seed < 25; seed++) {
        final r = buildPracticeRound(
          language: 'yoruba',
          vocab: _yorubaLesson,
          seed: seed,
        );
        final ex = _find(r, PracticeStyle.imageChoice);
        expect(ex, isNotNull, reason: 'imageChoice missing for seed $seed');
        if (ex == null) continue;
        checked++;
        final answer = ex.data['answer'] as String;
        final tiles = (ex.data['tiles'] as List).cast<String>();
        expect(tiles, contains(answer));
        expect(tiles.toSet().length, tiles.length);
        final pics = pictureWordsFor('yoruba');
        final seen = <String>{};
        for (final t in tiles) {
          expect(pics.containsKey(t), isTrue, reason: t);
          expect(seen.add(_n(pics[t]!)), isTrue, reason: 'dup word $t');
        }
      }
      expect(checked, greaterThan(0));
    });

    test('picture prompts always match their concept word', () {
      final pics = pictureWordsFor('yoruba');
      for (var seed = 0; seed < 20; seed++) {
        final r = buildPracticeRound(
          language: 'yoruba',
          vocab: _yorubaLesson,
          seed: seed,
        );
        expect(_find(r, PracticeStyle.pictureChoice), isNotNull,
            reason: 'pictureChoice missing for seed $seed');
        expect(_find(r, PracticeStyle.imageChoice), isNotNull,
            reason: 'imageChoice missing for seed $seed');
        for (final e in r) {
          final concept = e.data['concept'];
          if (e.style == PracticeStyle.pictureChoice ||
              e.style == PracticeStyle.pictureBuild ||
              e.style == PracticeStyle.speakPhoto) {
            expect(concept, isA<String>(),
                reason: 'Missing concept for seed $seed');
          }
          if (concept is! String) continue;
          if (e.style == PracticeStyle.pictureChoice ||
              e.style == PracticeStyle.pictureBuild) {
            expect(e.data['answer'], pics[concept]);
            final opts = e.data['options'];
            if (opts is List) expect(opts, contains(pics[concept]));
          }
          if (e.style == PracticeStyle.speakPhoto) {
            expect(e.data['word'], pics[concept]);
          }
        }
        final ic = _find(r, PracticeStyle.imageChoice);
        if (ic != null) {
          expect(ic.data['prompt'], pics[ic.data['answer']]);
        }
      }
    });

    test('confusability ranks minimal pairs above unrelated words', () {
      expect(
        practiceConfusability('owó', 'ọwọ̀'),
        greaterThan(practiceConfusability('owó', 'àgbàdo')),
      );
      expect(
        practiceConfusability('ilé', 'ilẹ̀'),
        greaterThan(practiceConfusability('ilé', 'bàtà')),
      );
    });

    test('distractors are deduplicated and choices never single', () {
      for (var seed = 0; seed < 20; seed++) {
        final r = buildPracticeRound(
          language: 'yoruba',
          vocab: const [
            PracticePair('Ilé', 'house'),
            PracticePair('ilé!', 'home'),
            PracticePair('ILÉ', 'a house'),
            PracticePair('Omi', 'water'),
            PracticePair('Ata', 'pepper'),
          ],
          seed: seed,
        );
        expect(_find(r, PracticeStyle.choiceCheck), isNotNull,
            reason: 'choiceCheck missing for seed $seed');
        var checkedChoices = 0;
        for (final e in r) {
          for (final key in const ['options', 'tiles']) {
            final opts = e.data[key];
            if (opts is! List) continue;
            checkedChoices++;
            final keys = [for (final o in opts.cast<String>()) _n(o)];
            expect(keys.toSet().length, keys.length, reason: '${e.style} $opts');
            expect(opts.length, greaterThanOrEqualTo(2));
          }
        }
        expect(checkedChoices, greaterThan(0));
      }
    });

    test('match pairs never repeat a meaning', () {
      final r = buildPracticeRound(
        language: 'yoruba',
        vocab: const [
          PracticePair('Ilé', 'house'),
          PracticePair('Ilé wa', 'house'),
          PracticePair('Omi', 'water'),
          PracticePair('Ata', 'pepper'),
        ],
        seed: 3,
      );
      final ex = _find(r, PracticeStyle.matchPairs)!;
      final right = (ex.data['right'] as List).cast<String>();
      expect(right.map(_n).toSet().length, right.length);
    });
  });

  group('seeding', () {
    test('explicit seed is deterministic', () {
      final a = buildPracticeRound(
        language: 'yoruba',
        vocab: _yorubaLesson,
        seed: 11,
      );
      final b = buildPracticeRound(
        language: 'yoruba',
        vocab: _yorubaLesson,
        seed: 11,
      );
      expect(_sig(a), _sig(b));
    });

    test('explicit seeds vary the round', () {
      final sigs = {
        for (var s = 0; s < 12; s++)
          _sig(
            buildPracticeRound(language: 'yoruba', vocab: _yorubaLesson, seed: s),
          ).join('|'),
      };
      expect(sigs.length, greaterThan(1));
    });

    test('null seed varies across sessions and rotates pictures', () {
      final sigs = <String>{};
      final firstPics = <String>{};
      for (var i = 0; i < 30; i++) {
        final r = buildPracticeRound(language: 'yoruba', vocab: _yorubaLesson);
        sigs.add(_sig(r).join('|'));
        final pc = _find(r, PracticeStyle.pictureChoice);
        expect(pc, isNotNull, reason: 'pictureChoice missing in unseeded round');
        if (pc != null) firstPics.add(pc.data['concept'] as String);
      }
      expect(sigs.length, greaterThan(1));
      expect(firstPics.length, greaterThan(1));
    });

    test('lesson pictures still come before non-lesson pictures', () {
      for (var s = 0; s < 15; s++) {
        final r = buildPracticeRound(
          language: 'yoruba',
          vocab: const [
            PracticePair('adiye', 'chicken'),
            PracticePair('Ilé', 'house'),
          ],
          seed: s,
        );
        final pc = _find(r, PracticeStyle.pictureChoice);
        expect(pc, isNotNull, reason: 'pictureChoice missing for seed $s');
        if (pc != null) {
          expect(['chicken', 'house'], contains(pc.data['concept']));
        }
      }
    });
  });

  group('near-miss and combo', () {
    test('diacritic-only differences are near misses', () {
      expect(isDiacriticNearMiss('owo', 'owó'), isTrue);
      expect(isDiacriticNearMiss('ọwọ', 'owó'), isTrue);
      expect(isDiacriticNearMiss('ile', 'ilé'), isTrue);
      expect(isDiacriticNearMiss('omo', 'ọmọ'), isTrue);
      expect(isDiacriticNearMiss('omi', 'owó'), isFalse);
      expect(isDiacriticNearMiss('owó', 'owó'), isFalse);
      expect(isDiacriticNearMiss('', 'owó'), isFalse);
    });

    test('combo bonus is small and capped', () {
      expect(practiceComboBonus(1), 0);
      expect(practiceComboBonus(2), 0);
      expect(practiceComboBonus(3), 1);
      expect(practiceComboBonus(20), 5);
    });
  });

  group('screen: re-queue, review badge and SRS hook', () {
    Future<void> pump(
      WidgetTester tester, {
      void Function(PracticeOutcome)? onResult,
      void Function(PracticeRoundSummary)? onDone,
    }) async {
      tester.view.physicalSize = const Size(420, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: InteractivePracticeScreen(
              language: 'yoruba',
              vocab: _smallLesson,
              speak: (text, {slow = false}) async {},
              only: const [PracticeStyle.choiceCheck],
              seed: 5,
              onExerciseResult: onResult,
              onRoundComplete: onDone,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> answerChoice(
      WidgetTester tester, {
      required bool correct,
    }) async {
      final round = buildPracticeRound(
        language: 'yoruba',
        vocab: _smallLesson,
        seed: 5,
      );
      final ex = _find(round, PracticeStyle.choiceCheck)!;
      final answer = ex.data['answer'] as String;
      final options = (ex.data['options'] as List).cast<String>();
      final pick = correct ? answer : options.firstWhere((o) => o != answer);
      await tester.tap(find.text(pick).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();
    }

    testWidgets('wrong answer is re-queued once with Review mistake badge', (
      tester,
    ) async {
      final results = <PracticeOutcome>[];
      PracticeRoundSummary? summary;
      await pump(tester, onResult: results.add, onDone: (s) => summary = s);
      expect(find.text('Review mistake'), findsNothing);
      await answerChoice(tester, correct: false);
      expect(results.single.correct, isFalse);
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.text('Review mistake'), findsOneWidget);
      await answerChoice(tester, correct: false);
      expect(results.length, 2);
      expect(results.last.review, isTrue);
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      expect(find.text('Practice complete'), findsOneWidget);
      expect(summary, isNotNull);
      expect(summary!.missedItems, isNotEmpty);
    });

    testWidgets('correct answer is not re-queued and reports outcome', (
      tester,
    ) async {
      final results = <PracticeOutcome>[];
      await pump(tester, onResult: results.add);
      await answerChoice(tester, correct: true);
      expect(results.single.correct, isTrue);
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      expect(find.text('Practice complete'), findsOneWidget);
    });
  });
}
