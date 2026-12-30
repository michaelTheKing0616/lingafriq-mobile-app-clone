import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/screens/quiz/interactive/interactive_practice.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';

const _vocab = <PracticePair>[
  PracticePair('Ilé', 'house'),
  PracticePair('Omi', 'water'),
  PracticePair('Ata', 'pepper'),
  PracticePair('Owó', 'money'),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late PracticeExercise ex;

  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('practice-review-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall call) async => dir.path,
    );
    await LocalDatabaseService().init();
    ex = buildPracticeRound(language: 'yoruba', vocab: _vocab, seed: 5)
        .firstWhere((e) => e.style == PracticeStyle.choiceCheck);
  });

  setUp(() async {
    await LocalDatabaseService().clearAll();
  });

  Future<void> flush(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
    }
  }

  // Start a storage operation without blocking on a future tied to another
  // test zone, and alternate real I/O with fake-clock frames until it finishes.
  Future<void> storage(WidgetTester tester, Future<void> Function() operation) async {
    var done = false;
    Object? failure;
    operation().then<void>(
      (_) => done = true,
      onError: (Object error) {
        failure = error;
        done = true;
      },
    );
    for (var i = 0; i < 100 && !done; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    await tester.pump();
    if (failure != null) throw failure!;
    expect(done, isTrue, reason: 'Storage operation did not finish');
  }

  Future<void> open(WidgetTester tester, {Locale locale = const Locale('en')}) async {
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: InteractivePracticeScreen(
            language: 'yoruba',
            vocab: _vocab,
            speak: (text, {slow = false}) async {},
            only: const [PracticeStyle.choiceCheck],
            seed: 5,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> answer(WidgetTester tester, {required bool correct}) async {
    final right = ex.data['answer'] as String;
    final pick = correct
        ? right
        : (ex.data['options'] as List).cast<String>().firstWhere((o) => o != right);
    await tester.tap(find.text(pick).last);
    await tester.pumpAndSettle();
    // Start the real database writes in the real asynchronous zone.
    await tester.runAsync(() => tester.tap(find.text('Check')));
    await tester.pumpAndSettle();
    await flush(tester);
  }

  testWidgets('missed words are saved to the review store and remain due', (
    tester,
  ) async {
    final store = VocabularyStore();
    final word = ex.data['prompt'] as String;
    await tester.runAsync(() => store.addWord(LocalVocabulary(
          id: 'existing-word',
          word: word,
          translation: ex.data['answer'] as String,
          language: 'yo',
          interval: 10,
          repetitions: 3,
          nextReviewDate: DateTime.now().add(const Duration(days: 10)),
        )));

    await open(tester);
    await answer(tester, correct: false);

    expect(store.getWordsDueForReview('yoruba').map((w) => w.word), [word]);
    expect(store.getVocabulary('existing-word')!.totalReviews, 1);

    await storage(tester, () => store.deleteVocabulary('existing-word'));
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    await answer(tester, correct: true);

    // Remove the restored word so completion itself must restore the miss.
    await storage(tester, () async {
      for (final w in store.getVocabularyByLanguage('yoruba')) {
        await store.deleteVocabulary(w.id);
      }
    });
    await tester.runAsync(() => tester.tap(find.text('Finish')));
    await tester.pumpAndSettle();
    await flush(tester);

    expect(find.text('Practice complete'), findsOneWidget);
    final due = store.getWordsDueForReview('yoruba');
    expect(due, hasLength(1));
    expect(due.single.word, word);
    expect(due.single.translation, ex.data['answer']);
  });

  testWidgets('last missed question shows a localized review button', (
    tester,
  ) async {
    await open(tester, locale: const Locale('fr'));
    await answer(tester, correct: false);
    expect(find.text('Réviser'), findsOneWidget);
    expect(find.text('Finish'), findsNothing);

    await tester.tap(find.text('Réviser'));
    await tester.pumpAndSettle();
    expect(find.text('Revoir l’erreur'), findsOneWidget);

    await answer(tester, correct: false);
    expect(find.text('Finish'), findsOneWidget);
    expect(find.text('Réviser'), findsNothing);
  });
}
