import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/quiz_model.dart';
import 'package:lingafriq/screens/learning/dialect_preference_screen.dart';
import 'package:lingafriq/screens/village/tonal_lesson_screen.dart';
import 'package:lingafriq/services/learning/dialect_preference_service.dart';
import 'package:lingafriq/services/learning/phrase_dna_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget home) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: home,
      routes: {
        'tone-rhythm-trainer': (_) => const Scaffold(body: Text('tone-gym')),
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dialect preference persists locally and reads back', () async {
    SharedPreferences.setMockInitialValues({});
    final svc = DialectPreferenceService();
    await svc.put(umbrellaLanguage: 'yo', preferredDialectTag: 'yo-lagos');
    expect(await svc.readCachedPreferredTag('yo'), 'yo-lagos');
    final got = await svc.get(umbrellaLanguage: 'yo');
    expect(got?['preferredDialectTag'], 'yo-lagos');
  });

  test('a Phrase DNA template titled with a normal phrase is kept', () {
    expect(
      PhraseDnaService.isServableTemplate({
        'title': 'Ẹ káàsán, {name}',
        'pattern': 'Ẹ káàsán, {name}',
      }),
      isTrue,
    );
    expect(
      PhraseDnaService.isServableTemplate({
        'title': 'Example greeting for practice',
        'pattern': 'Sample frame {slot}',
      }),
      isTrue,
    );
    expect(
      PhraseDnaService.isServableTemplate({'title': '', 'pattern': ''}),
      isFalse,
    );
    expect(
      PhraseDnaService.isServableTemplate({
        'title': 'Ẹ káàsán',
        'pattern': 'Ẹ káàsán',
        'reviewStatus': 'unreviewed',
      }),
      isFalse,
    );
  });

  test('placeholder quiz prompts are not servable', () {
    expect(QuizModel.isPlaceholder('Sample MCQ'), isTrue);
    final built = QuizModel.fromChoice(
      system: 'language_quiz',
      id: '1',
      prompt: 'Sample MCQ',
      choices: [
        {'text': 'A', 'correct_answer': true},
        {'text': 'B', 'correct_answer': false},
      ],
    );
    expect(built, isNull);
  });

  test('passport session source has no canned item score', () {
    final source = File(
      'lib/screens/passport/passport_proctored_session_screen.dart',
    ).readAsStringSync();
    expect(source.contains('0.72'), isFalse);
    expect(source.contains('itemScore = 0.72'), isFalse);
  });

  testWidgets('tonal lesson shows honest empty state without invented items',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    await tester.pumpWidget(_app(const TonalLessonScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Ọkọ̀'), findsNothing);
    expect(find.text('A hoe used for farming'), findsNothing);
    expect(find.text('Native content review'), findsOneWidget);
    expect(find.text('Unavailable'), findsOneWidget);
  });

  testWidgets('dialect preference screen loads saved tag', (tester) async {
    SharedPreferences.setMockInitialValues({
      'learning_language': 'yo',
      'learning_dialect_preferred_tag_v1_yo': 'yo-lagos',
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    await tester.pumpWidget(_app(const DialectPreferenceScreen()));
    await tester.pumpAndSettle();
    expect(find.text('yo-lagos'), findsWidgets);
    expect(find.text('Unavailable'), findsOneWidget);
  });
}
