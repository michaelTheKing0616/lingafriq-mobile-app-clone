import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/my_app.dart';
import 'package:lingafriq/navigation/hub_learn.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/learn/words_tab.dart';
import 'package:lingafriq/screens/learning/learn_hub_pages.dart';
import 'package:lingafriq/screens/review/gamified_review_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Widget> _app(
  Widget home, {
  Map<String, Object> prefsValues = const <String, Object>{},
}) async {
  SharedPreferences.setMockInitialValues(prefsValues);
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(prefs),
      ),
    ],
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
}

Future<void> _pumpRush(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Review Rush from Learn Words uses the stored language and does not default to Yoruba',
    (tester) async {
      final List<String> seen = <String>[];
      await tester.pumpWidget(
        await _app(
          WordsTab(dueWordsCount: (_) => 0),
          prefsValues: const {'learning_language': 'hausa'},
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('learn_words_review_rush')));
      await _pumpRush(tester);
      final GamifiedReviewScreen screen = tester.widget<GamifiedReviewScreen>(
        find.byType(GamifiedReviewScreen),
      );
      expect(screen.languageCode, 'hausa');
      expect(screen.languageCode, isNot('yo'));
      expect(screen.wordReview, isTrue);

      await tester.pumpWidget(
        await _app(
          GamifiedReviewScreen(
            languageCode: 'hausa',
            wordReview: true,
            reviewWords: (String language) {
              seen.add(language);
              return <LocalVocabulary>[
                LocalVocabulary(
                  id: 'ha-1',
                  word: 'sannu',
                  translation: 'hello',
                  language: language,
                ),
              ];
            },
          ),
          prefsValues: const {'learning_language': 'hausa'},
        ),
      );
      await _pumpRush(tester);
      expect(seen, <String>['hausa']);
      expect(seen, isNot(contains('yo')));
      expect(find.text('sannu'), findsOneWidget);
      expect(find.textContaining('Yoruba'), findsNothing);
    },
  );

  testWidgets(
    'Review Rush from /learn/review-rush uses the stored language and does not default to Yoruba',
    (tester) async {
      final List<String> seen = <String>[];
      late Widget built;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              final Route<dynamic>? route = generateAppRoute(
                const RouteSettings(name: '/learn/review-rush'),
              );
              built = (route! as MaterialPageRoute<dynamic>).builder(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(built, isA<GamifiedReviewScreen>());
      expect((built as GamifiedReviewScreen).wordReview, isTrue);
      expect((built as GamifiedReviewScreen).languageCode, isNull);

      await tester.pumpWidget(
        await _app(
          GamifiedReviewScreen(
            wordReview: true,
            reviewWords: (String language) {
              seen.add(language);
              return <LocalVocabulary>[
                LocalVocabulary(
                  id: 'ha-2',
                  word: 'nagode',
                  translation: '',
                  language: language,
                ),
              ];
            },
          ),
          prefsValues: const {'learning_language': 'hausa'},
        ),
      );
      await _pumpRush(tester);
      expect(seen, <String>['hausa']);
      expect(seen, isNot(contains('yo')));
      expect(find.text('nagode'), findsOneWidget);
      expect(find.byKey(const Key('review_rush_language_missing')), findsNothing);
    },
  );

  testWidgets(
    'Learn hub Review Rush entry uses the stored language the same way Learn Words does',
    (tester) async {
      await tester.pumpWidget(
        await _app(
          const LearnOpenExistingPage(
            route: LearnRoutes.reviewRush,
            place: LearnPlace.reviewRush,
          ),
          prefsValues: const {'learning_language': 'hausa'},
        ),
      );
      await tester.tap(find.byKey(LearnHubKeys.row(LearnPlace.reviewRush)));
      await _pumpRush(tester);
      final GamifiedReviewScreen screen = tester.widget<GamifiedReviewScreen>(
        find.byType(GamifiedReviewScreen),
      );
      expect(screen.wordReview, isTrue);
      expect(find.textContaining('Yoruba'), findsNothing);
      expect(find.text('yo'), findsNothing);
    },
  );

  testWidgets('Review Rush with no stored language does not become Yoruba', (
    tester,
  ) async {
    final List<String> seen = <String>[];
    await tester.pumpWidget(
      await _app(
        GamifiedReviewScreen(
          wordReview: true,
          reviewWords: (String language) {
            seen.add(language);
            return const <LocalVocabulary>[];
          },
        ),
      ),
    );
    await _pumpRush(tester);
    expect(find.byKey(const Key('review_rush_language_missing')), findsOneWidget);
    expect(find.text(kReviewRushLanguageMissing), findsOneWidget);
    expect(seen, isEmpty);
    expect(find.textContaining('Yoruba'), findsNothing);
  });

  testWidgets('Review Rush empty stored words stay empty', (tester) async {
    await tester.pumpWidget(
      await _app(
        GamifiedReviewScreen(
          languageCode: 'hausa',
          wordReview: true,
          reviewWords: (_) => const <LocalVocabulary>[],
        ),
        prefsValues: const {'learning_language': 'hausa'},
      ),
    );
    await _pumpRush(tester);
    expect(find.byKey(const Key('review_rush_empty')), findsOneWidget);
    expect(find.text(kReviewRushEmpty), findsOneWidget);
    expect(find.textContaining('Yoruba'), findsNothing);
  });

  testWidgets('failed Review Rush language load shows Retry', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      await _app(
        GamifiedReviewScreen(
          wordReview: true,
          reviewWords: (_) => const <LocalVocabulary>[],
          loadStoredLanguage: () async {
            attempts += 1;
            if (attempts == 1) {
              throw Exception('prefs unavailable');
            }
            return 'igbo';
          },
        ),
      ),
    );
    await _pumpRush(tester);
    expect(find.byKey(const Key('review_rush_language_error')), findsOneWidget);
    expect(find.text(kReviewRushLanguageRetry), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Try Again'), findsNothing);
    await tester.tap(find.byKey(const Key('review_rush_language_retry')));
    await _pumpRush(tester);
    expect(find.byKey(const Key('review_rush_empty')), findsOneWidget);
    expect(attempts, 2);
  });
}
