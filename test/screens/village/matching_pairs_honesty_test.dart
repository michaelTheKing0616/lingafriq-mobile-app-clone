import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
import 'package:lingafriq/screens/village/matching_pairs_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 40,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
  tester.takeException();
}

void _expectNoHardcodedPairs() {
  expect(find.text('Ọmọ'), findsNothing);
  expect(find.text('Child'), findsNothing);
  expect(find.text('Ilé'), findsNothing);
  expect(find.text('House'), findsNothing);
  expect(find.text('Omi'), findsNothing);
  expect(find.text('Water'), findsNothing);
  expect(find.text('Oúnjẹ'), findsNothing);
  expect(find.text('Food'), findsNothing);
  expect(find.text('Ẹ̀gbọ́n'), findsNothing);
  expect(find.text('Sibling'), findsNothing);
  expect(find.text('Ọjà'), findsNothing);
  expect(find.text('Market'), findsNothing);
}

void _expectNoPointScore() {
  expect(find.textContaining('pts'), findsNothing);
  expect(find.textContaining('Score:'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
}

MatchingPairsReviewedPair _reviewedFixture({
  required String id,
  required String target,
  required String gloss,
}) {
  return MatchingPairsReviewedPair(
    id: id,
    target: target,
    gloss: gloss,
    language: 'Stored language',
    glossLanguage: 'Stored gloss language',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'parser skips unreviewed Matching Pairs rows and keeps expert_reviewed packs',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "matching_pairs",
      "label": "draft",
      "word": "Ọmọ",
      "translation": "Child"
    },
    {
      "id": "yo.match.reviewed",
      "kind": "matching_pairs",
      "label": "expert_reviewed",
      "word": "Stored target",
      "translation": "Stored gloss"
    }
  ]
}
''';
      final pairs = parseMatchingPairsReviewedPairsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(pairs, hasLength(1));
      expect(pairs.single.target, 'Stored target');
      expect(pairs.single.gloss, 'Stored gloss');
    },
  );

  test(
    'parser skips reviewed rows that omit a stored target or gloss',
    () {
      const raw = '''
{
  "language": "yoruba",
  "pairs": [
    {
      "id": "missing.gloss",
      "kind": "matching_pairs",
      "label": "expert_reviewed",
      "word": "Stored target"
    },
    {
      "id": "missing.target",
      "kind": "matching_pairs",
      "label": "expert_reviewed",
      "translation": "Stored gloss"
    }
  ]
}
''';
      final pairs = parseMatchingPairsReviewedPairsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(pairs, isEmpty);
    },
  );

  testWidgets(
    'missing reviewed content shows content under review with Retry and no hardcoded pairs',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await tester.pumpWidget(
        _host(
          MatchingPairsScreen(
            language: 'yoruba',
            reviewedPairsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(MatchingPairsScreen.emptyKey));

      expect(find.byKey(MatchingPairsScreen.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsWidgets);
      expect(find.text('Retry'), findsWidgets);
      _expectNoHardcodedPairs();
      _expectNoPointScore();

      tester
          .widget<LingEmptyState>(find.byKey(MatchingPairsScreen.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(MatchingPairsScreen.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(MatchingPairsScreen.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsWidgets);
      _expectNoHardcodedPairs();
      _expectNoPointScore();
      await _unmount(tester);
    },
  );

  testWidgets(
    'live play without a reviewed pack shows under review and no hardcoded pairs',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_host(const MatchingPairsScreen()));
      await _pumpUntil(tester, find.byKey(MatchingPairsScreen.emptyKey));

      expect(find.byKey(MatchingPairsScreen.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsWidgets);
      expect(find.text('Retry'), findsWidgets);
      _expectNoHardcodedPairs();
      _expectNoPointScore();
      await _unmount(tester);
    },
  );

  testWidgets(
    'load failure shows Retry and no hardcoded pairs or point score',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          MatchingPairsScreen(
            language: 'yoruba',
            reviewedPairsResolver: (_) async {
              throw StateError('pack closed');
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(MatchingPairsScreen.unavailableKey));

      expect(find.byKey(MatchingPairsScreen.unavailableKey), findsOneWidget);
      expect(find.text('Retry'), findsWidgets);
      _expectNoHardcodedPairs();
      _expectNoPointScore();
      await _unmount(tester);
    },
  );

  testWidgets(
    'a finished reviewed round opens mastery results without a point score',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          MatchingPairsScreen(
            language: 'yoruba',
            reviewedPairsResolver: (_) async => [
              _reviewedFixture(
                id: 'pair.one',
                target: 'Stored target one',
                gloss: 'Stored gloss one',
              ),
              _reviewedFixture(
                id: 'pair.two',
                target: 'Stored target two',
                gloss: 'Stored gloss two',
              ),
            ],
          ),
        ),
      );
      await _pumpUntil(tester, find.text('Stored target one'));

      expect(find.text('Stored target one'), findsOneWidget);
      expect(find.text('Stored gloss one'), findsOneWidget);
      expect(find.text('Stored target two'), findsOneWidget);
      expect(find.text('Stored gloss two'), findsOneWidget);
      _expectNoHardcodedPairs();
      _expectNoPointScore();

      Future<void> tapLabel(String label) async {
        final finder = find.text(label);
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pump();
      }

      await tapLabel('Stored target one');
      await tapLabel('Stored gloss one');
      await tapLabel('Stored target two');
      await tapLabel('Stored gloss two');
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byType(GameMasteryResultsScreen));

      expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
      expect(find.byKey(GameMasteryResultsScreen.scoreKey), findsNothing);
      expect(find.textContaining('pts'), findsNothing);
      expect(find.textContaining('Accuracy:'), findsNothing);
      expect(find.text('Game Complete!'), findsNothing);
      await _unmount(tester);
    },
  );
}
