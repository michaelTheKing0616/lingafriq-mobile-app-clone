import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/village/session_summary_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _mockVocab = <String>[
  'Ọmọ — Child',
  'Ilé — House',
  'Omi — Water',
  'Àgbàlagbà — Elder',
  'Ẹ kú àárọ̀ — Good morning',
  'Ọjà — Market',
  'Bá mi sọ̀rọ̀ — Talk to me',
];

const Size _kSurface = Size(390, 844);

Widget _host(Widget home, {Object? arguments}) {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: _kSurface),
        child: ScreenUtilInit(
          designSize: _kSurface,
          builder: (_, __) => Navigator(
            onGenerateRoute: (_) {
              return MaterialPageRoute<void>(
                settings: RouteSettings(arguments: arguments),
                builder: (_) => home,
              );
            },
          ),
        ),
      ),
    ),
  );
}

Future<void> _pumpSummary(
  WidgetTester tester, {
  SessionSummaryLoader? loader,
  Object? arguments,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = _kSurface;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.binding.setSurfaceSize(_kSurface);
  await ScreenUtil.ensureScreenSize();
  await tester.pumpWidget(
    _host(
      SessionSummaryScreen(
        summaryLoader: loader ?? defaultSessionSummaryLoader,
      ),
      arguments: arguments,
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void _expectNoInventedSummary() {
  for (final word in _mockVocab) {
    expect(find.text(word), findsNothing);
  }
  expect(find.text('First Yoruba joke!'), findsNothing);
  expect(find.text('Pronunciation challenge'), findsNothing);
  expect(find.text('Group role-play'), findsNothing);
  expect(find.text('Tonal drill win'), findsNothing);
  expect(find.text('18m'), findsNothing);
  expect(find.text('7'), findsNothing);
  expect(find.text('+120'), findsNothing);
  expect(find.text('Silver Tongue'), findsNothing);
  expect(find.text('Try again'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'no stored payload hides mock vocab, moments, and stats',
    (tester) async {
      await _pumpSummary(tester);

      _expectNoInventedSummary();
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Finish & Exit'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'failed load shows Retry and keeps Finish & Exit',
    (tester) async {
      await _pumpSummary(
        tester,
        loader: ({routeArgs}) async {
          throw Exception('summary unavailable');
        },
      );

      _expectNoInventedSummary();
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Finish & Exit'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'stored vocab, duration, word count, and XP still show',
    (tester) async {
      await _pumpSummary(
        tester,
        loader: ({routeArgs}) async => <String, dynamic>{
          'vocab': <String>['Ẹ káàsán', 'Oúnjẹ'],
          'duration': '12m',
          'wordsPracticed': 4,
          'xpEarned': '+40',
          'moments': <String>['Stored greeting round'],
        },
      );

      expect(find.text('Ẹ káàsán'), findsOneWidget);
      expect(find.text('Oúnjẹ'), findsOneWidget);
      expect(find.text('12m'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('+40'), findsOneWidget);
      expect(find.text('Stored greeting round'), findsOneWidget);
      expect(find.text('Finish & Exit'), findsOneWidget);
      _expectNoInventedSummary();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'route args supply stored summary fields without inventing missing ones',
    (tester) async {
      await _pumpSummary(
        tester,
        arguments: <String, dynamic>{
          'vocabCovered': <String>['Stored route word'],
          'duration': '9m',
          'wordCount': 0,
          'xp': 0,
        },
      );

      expect(find.text('Stored route word'), findsOneWidget);
      expect(find.text('9m'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(2));
      expect(find.text('Finish & Exit'), findsOneWidget);
      expect(find.text('First Yoruba joke!'), findsNothing);
      expect(find.text('18m'), findsNothing);
      expect(find.text('+120'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'stored session payload shows saved fields and omits missing moments',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'practice_session_payload': jsonEncode(<String, dynamic>{
          'vocabulary': <String>['Stored payload word'],
          'durationLabel': '6m',
          'word_count': 2,
          'xp_earned': 15,
        }),
      });

      await _pumpSummary(tester);

      expect(find.text('Stored payload word'), findsOneWidget);
      expect(find.text('6m'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('15'), findsOneWidget);
      expect(find.text('First Yoruba joke!'), findsNothing);
      expect(find.text('Finish & Exit'), findsOneWidget);
      _expectNoInventedSummary();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
