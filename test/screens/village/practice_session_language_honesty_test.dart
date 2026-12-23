import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/village/practice_session_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Size _kSurface = Size(390, 844);

const _kMockSummaryWords = <String>[
  'Ọmọ — Child',
  'Ilé — House',
  'Omi — Water',
  'Àgbàlagbà — Elder',
  'Ẹ kú àárọ̀ — Good morning',
  'Ọjà — Market',
  'Bá mi sọ̀rọ̀ — Talk to me',
];

Widget _host(Widget home) {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: _kSurface),
        child: ScreenUtilInit(
          designSize: _kSurface,
          builder: (_, __) => home,
        ),
      ),
    ),
  );
}

Future<void> _prepareSurface(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = _kSurface;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await ScreenUtil.ensureScreenSize();
}

Future<void> _pumpSession(
  WidgetTester tester, {
  required Map<String, dynamic> payload,
}) async {
  await _prepareSurface(tester);
  await tester.pumpWidget(
    _host(
      PracticeSessionScreen(
        sessionLoader: ({routeArgs}) async => payload,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

Map<String, dynamic> _livePayload({
  String? language,
  String? goalTitle,
  int? goalIndex,
  List<dynamic>? vocab,
}) {
  return <String, dynamic>{
    'participants': [
      {'name': 'Nia B.', 'isSpeaking': true},
    ],
    if (language != null) 'language': language,
    if (goalTitle != null) 'goalTitle': goalTitle,
    if (goalIndex != null) 'goalIndex': goalIndex,
    if (vocab != null) 'vocab': vocab,
  };
}

void _expectNoInventedSummaryWords() {
  for (final word in _kMockSummaryWords) {
    expect(find.text(word), findsNothing);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('missing stored language, goal, and vocab stay unlabeled', () {
    expect(storedPracticeSessionLabel(null), isNull);
    expect(storedPracticeSessionLabel(''), isNull);
    expect(storedPracticeSessionLabel('  '), isNull);
    expect(storedPracticeSessionLabel('hausa'), 'hausa');
    expect(storedPracticeSessionLabel('Yoruba'), 'Yoruba');
    expect(storedPracticeSessionLabel('yo'), 'yo');
    expect(storedPracticeSessionGoalTitle(), isNull);
    expect(storedPracticeSessionGoalTitle(title: '  '), isNull);
    expect(storedPracticeSessionGoalTitle(title: 'Vocab Drill'), 'Vocab Drill');
    expect(storedPracticeSessionGoalTitle(index: 1), 'Vocab Drill');
    expect(storedPracticeSessionVocabFrom(null), isEmpty);
    expect(storedPracticeSessionVocabFrom(<String, dynamic>{}), isEmpty);
    expect(
      storedPracticeSessionVocabFrom(<String, dynamic>{
        'vocab': ['sannu', '  ', 'gida'],
      }),
      ['sannu', 'gida'],
    );
  });

  testWidgets(
    'missing language is not Yoruba and missing goal is not Practice',
    (tester) async {
      await _pumpSession(tester, payload: _livePayload());

      expect(find.text('Nia B.'), findsOneWidget);
      expect(find.text('Yoruba'), findsNothing);
      expect(find.text('yoruba'), findsNothing);
      expect(find.text('yo'), findsNothing);
      expect(find.text('Practice'), findsNothing);
      expect(find.text('Casual Conversation'), findsNothing);

      await _unmount(tester);
    },
  );

  testWidgets('stored hausa still shows hausa', (tester) async {
    await _pumpSession(
      tester,
      payload: _livePayload(language: 'hausa'),
    );

    expect(find.text('hausa'), findsOneWidget);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('Hausa'), findsNothing);

    await _unmount(tester);
  });

  testWidgets('stored Yoruba, yoruba, yo, and Hausa still show', (tester) async {
    for (final language in <String>['Yoruba', 'yoruba', 'yo', 'Hausa']) {
      await _pumpSession(
        tester,
        payload: _livePayload(language: language),
      );
      expect(find.text(language), findsOneWidget);
      await _unmount(tester);
    }
  });

  testWidgets('stored goal title still shows', (tester) async {
    await _pumpSession(
      tester,
      payload: _livePayload(goalTitle: 'Pronunciation Lab'),
    );

    expect(find.text('Pronunciation Lab'), findsOneWidget);
    expect(find.text('Practice'), findsNothing);

    await _unmount(tester);
  });

  testWidgets('stored goal index still shows that stored goal', (tester) async {
    SharedPreferences.setMockInitialValues({
      'practice_room_goal_index': 1,
    });
    await _pumpSession(tester, payload: _livePayload());

    expect(find.text('Vocab Drill'), findsOneWidget);
    expect(find.text('Practice'), findsNothing);
    expect(find.text('Casual Conversation'), findsNothing);

    await _unmount(tester);
  });

  testWidgets(
    'summary vocab comes only from payload and missing vocab stays unlabeled',
    (tester) async {
      await _pumpSession(
        tester,
        payload: _livePayload(vocab: ['sannu', 'gida']),
      );

      await tester.tap(find.text('End'));
      await tester.pump();

      expect(find.text('sannu'), findsOneWidget);
      expect(find.text('gida'), findsOneWidget);
      _expectNoInventedSummaryWords();

      await _unmount(tester);

      await _pumpSession(tester, payload: _livePayload());
      await tester.tap(find.text('End'));
      await tester.pump();

      expect(find.text('sannu'), findsNothing);
      expect(find.text('gida'), findsNothing);
      _expectNoInventedSummaryWords();

      await _unmount(tester);
    },
  );
}
