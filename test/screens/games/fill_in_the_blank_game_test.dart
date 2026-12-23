import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/screens/games/fill_in_the_blank_game.dart';
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Language _yoruba() {
  return Language(
    id: 1,
    total_score: 0,
    total_count: 0,
    completed: 0,
    name: 'Yoruba',
    background: '',
    Inrtoduction: '',
    is_published: true,
    is_featured: false,
    level_language: 'beginner',
  );
}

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('missing reviewed cloze items show empty retry and no sample pool',
      (tester) async {
    await tester.pumpWidget(
      _host(
        FillInTheBlankGame(
          language: _yoruba(),
          itemsResolver: (_) => const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(FillInTheBlankGame.emptyKey), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Hello'), findsNothing);
    expect(find.text('Sannu'), findsNothing);
    expect(find.text('Score'), findsNothing);
    expect(find.textContaining('Game Complete'), findsNothing);
    expect(find.textContaining('I want to learn'), findsNothing);
  });

  testWidgets('item source failure shows unavailable with retry', (tester) async {
    await tester.pumpWidget(
      _host(
        FillInTheBlankGame(
          language: _yoruba(),
          itemsResolver: (_) => throw StateError('cloze source closed'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(FillInTheBlankGame.unavailableKey), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Hello'), findsNothing);
    expect(find.text('Score'), findsNothing);
  });

  testWidgets('typed answers keep diacritics and a real round opens shared results',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(
        FillInTheBlankGame(
          language: _yoruba(),
          itemsResolver: (_) => const [
            FillInTheBlankItem(
              sentenceWithBlank: 'Mo ń _____ èdè Yorùbá',
              expectedAnswer: 'kọ́',
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Score'), findsNothing);
    expect(find.textContaining('Mo ń _____ èdè Yorùbá'), findsOneWidget);

    await tester.tap(find.byKey(FillInTheBlankGame.hintKey));
    await tester.pump();
    expect(find.byKey(FillInTheBlankGame.audioMissingKey), findsOneWidget);
    expect(find.text('kọ́'), findsNothing);

    await tester.enterText(find.byKey(FillInTheBlankGame.answerFieldKey), 'ko');
    await tester.tap(find.byKey(FillInTheBlankGame.checkKey));
    await tester.pump();
    expect(find.textContaining('You typed "ko"'), findsOneWidget);
    expect(find.textContaining('kọ́'), findsWidgets);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
    expect(find.textContaining('Game Complete'), findsNothing);
    expect(find.byKey(GameMasteryResultsScreen.scoreKey), findsNothing);
  });

  testWidgets('default reviewed pattern items play hint audio without revealing the blank',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final played = <String>[];

    await tester.pumpWidget(
      _host(
        FillInTheBlankGame(
          language: _yoruba(),
          playHintAudio: (path) async => played.add(path),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(FillInTheBlankGame.emptyKey), findsNothing);
    expect(find.textContaining('_____'), findsOneWidget);

    await tester.tap(find.byKey(FillInTheBlankGame.hintKey));
    await tester.pump();
    expect(played, hasLength(1));
    expect(played.single, startsWith('https://'));
    expect(find.byKey(FillInTheBlankGame.audioMissingKey), findsNothing);
    expect(find.textContaining('_____'), findsOneWidget);
  });
}
