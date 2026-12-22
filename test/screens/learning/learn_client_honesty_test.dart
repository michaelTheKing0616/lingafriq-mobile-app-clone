import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/curriculum/authentic_curriculum_entry_screen.dart';
import 'package:lingafriq/screens/curriculum/level_certificate_screen.dart';
import 'package:lingafriq/screens/learning/lesson_recap_screen.dart';

Widget _app(Widget home) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(LessonRecapSession.clear);

  testWidgets('certificate with no completions does not claim evidence', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const LevelCertificateScreen(
          language: 'Yoruba',
          level: 'A1',
          lessonsCompleted: 0,
        ),
      ),
    );
    expect(find.byKey(LevelCertificateScreen.emptyKey), findsOneWidget);
    expect(find.textContaining('certifies'), findsNothing);
    expect(find.textContaining('authentic'), findsNothing);
  });

  testWidgets('certificate records local completion only', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const LevelCertificateScreen(
          language: 'Yoruba',
          level: 'A1',
          lessonsCompleted: 3,
        ),
      ),
    );
    expect(find.byKey(LevelCertificateScreen.contentKey), findsOneWidget);
    expect(find.textContaining('Lessons marked complete on this device: 3'), findsOneWidget);
    expect(find.textContaining('not a verified can-do'), findsOneWidget);
    expect(find.textContaining('authentic LingAfriq curriculum'), findsNothing);
  });

  testWidgets('recap retrieval accepts only a word from the finished lesson', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _app(
        LessonRecapScreen(
          load: () async => const LessonRecapView.ready(
            LessonRecapData(title: 'Market greetings', words: <String>['ẹkáàbọ']),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(LessonRecapScreen.retrievalKey), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'hello');
    await tester.tap(find.text('Check recall'));
    await tester.pump();
    expect(find.text('That word is not in this lesson.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ẹkáàbọ');
    await tester.tap(find.text('Check recall'));
    await tester.pump();
    expect(find.text('That word is from this lesson.'), findsOneWidget);
  });

  testWidgets('bundled path entry does not claim 14 verified languages', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(const AuthenticCurriculumEntryScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('14 African languages'), findsNothing);
    expect(find.textContaining('Authentic Path'), findsNothing);
    expect(find.text('Bundled lesson track'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
