import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/my_app.dart';
import 'package:lingafriq/screens/ar/point_and_say_screen.dart';
import 'package:lingafriq/screens/learning/phrase_dna/phrase_dna_templates_screen.dart';
import 'package:lingafriq/screens/learning/tone_rhythm/tone_rhythm_trainer_screen.dart';
import 'package:lingafriq/screens/settings/synthetic_voice_styles_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const List<String> _honestLanguageRoutes = <String>[
  'tone-rhythm-trainer',
  'synthetic-voice-styles',
  'point-and-say',
];

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (BuildContext context, Widget? _) {
        return MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        );
      },
    ),
  );
}

Widget _routeWidget(String name, {Object? arguments}) {
  final Route<dynamic>? route = generateAppRoute(
    RouteSettings(name: name, arguments: arguments),
  );
  expect(route, isA<MaterialPageRoute<dynamic>>());
  return (route! as MaterialPageRoute<dynamic>).builder(
    _RouteBuildContext.instance,
  );
}

class _RouteBuildContext {
  static late BuildContext instance;
}

Future<void> _captureBuildContext(WidgetTester tester) async {
  await tester.pumpWidget(
    _host(
      Builder(
        builder: (BuildContext context) {
          _RouteBuildContext.instance = context;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
}

String? _openedLanguage(WidgetTester tester, String routeName) {
  switch (routeName) {
    case 'tone-rhythm-trainer':
      final Finder finder = find.byType(ToneRhythmTrainerScreen);
      if (finder.evaluate().isEmpty) return null;
      return tester.widget<ToneRhythmTrainerScreen>(finder).language;
    case 'synthetic-voice-styles':
      final Finder finder = find.byType(SyntheticVoiceStylesScreen);
      if (finder.evaluate().isEmpty) return null;
      return tester.widget<SyntheticVoiceStylesScreen>(finder).language;
    case 'point-and-say':
      final Finder finder = find.byType(PointAndSayScreen);
      if (finder.evaluate().isEmpty) return null;
      return tester.widget<PointAndSayScreen>(finder).language;
    default:
      fail('unexpected route $routeName');
  }
}

void _expectNotYoruba(String? language) {
  expect(language, isNot('yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('Yoruba'));
}

Future<void> _pumpRoute(
  WidgetTester tester,
  String name, {
  Object? arguments,
}) async {
  await tester.pumpWidget(
    _host(
      Builder(
        builder: (BuildContext context) {
          final Route<dynamic>? route = generateAppRoute(
            RouteSettings(name: name, arguments: arguments),
          );
          return (route! as MaterialPageRoute<dynamic>).builder(context);
        },
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Future<void> _unmountRoute(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 4));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('namedRouteLanguageArg keeps missing and blank language unlabeled', () {
    expect(namedRouteLanguageArg(null), isNull);
    expect(namedRouteLanguageArg(<String, dynamic>{}), isNull);
    expect(namedRouteLanguageArg(<String, dynamic>{'language': ''}), isNull);
    expect(namedRouteLanguageArg(<String, dynamic>{'language': '   '}), isNull);
    expect(
      namedRouteLanguageArg(<String, dynamic>{'language': 'hausa'}),
      'hausa',
    );
    expect(namedRouteLanguageArg(<String, dynamic>{'language': 'yo'}), 'yo');
  });

  test('stored learner language stays missing when nothing is stored', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    expect(await resolveNamedRouteStoredLearnerLanguage(), isNull);

    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': '   ',
    });
    expect(await resolveNamedRouteStoredLearnerLanguage(), isNull);
  });

  test('stored hausa is read and missing fields stay unlabeled', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'hausa',
    });
    expect(await resolveNamedRouteStoredLearnerLanguage(), 'hausa');
  });

  for (final String routeName in _honestLanguageRoutes) {
    testWidgets(
      '$routeName missing route language does not open as yoruba',
      (WidgetTester tester) async {
        await _pumpRoute(tester, routeName);
        _expectNotYoruba(_openedLanguage(tester, routeName));
        expect(find.byType(ToneRhythmTrainerScreen), findsNothing);
        expect(find.byType(SyntheticVoiceStylesScreen), findsNothing);
        expect(find.byType(PointAndSayScreen), findsNothing);
        expect(find.text('Yoruba'), findsNothing);
        expect(find.text('Unavailable'), findsOneWidget);
      },
    );

    testWidgets(
      '$routeName blank route language does not open as yoruba',
      (WidgetTester tester) async {
        await _pumpRoute(
          tester,
          routeName,
          arguments: <String, dynamic>{'language': '  '},
        );
        _expectNotYoruba(_openedLanguage(tester, routeName));
        expect(find.byType(ToneRhythmTrainerScreen), findsNothing);
        expect(find.byType(SyntheticVoiceStylesScreen), findsNothing);
        expect(find.byType(PointAndSayScreen), findsNothing);
        expect(find.text('Yoruba'), findsNothing);
        expect(find.text('Unavailable'), findsOneWidget);
      },
    );

    testWidgets(
      '$routeName stored hausa still opens hausa',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'learning_language': 'hausa',
        });
        await _pumpRoute(tester, routeName);
        expect(_openedLanguage(tester, routeName), 'hausa');
        _expectNotYoruba(_openedLanguage(tester, routeName));
        expect(find.text('Yoruba'), findsNothing);
        await _unmountRoute(tester);
      },
    );

    testWidgets(
      '$routeName explicit yoruba still opens Yoruba',
      (WidgetTester tester) async {
        await _captureBuildContext(tester);
        final Widget built = _routeWidget(
          routeName,
          arguments: <String, dynamic>{'language': 'yoruba'},
        );
        switch (routeName) {
          case 'tone-rhythm-trainer':
            expect(built, isA<ToneRhythmTrainerScreen>());
            expect((built as ToneRhythmTrainerScreen).language, 'yoruba');
          case 'synthetic-voice-styles':
            expect(built, isA<SyntheticVoiceStylesScreen>());
            expect((built as SyntheticVoiceStylesScreen).language, 'yoruba');
          case 'point-and-say':
            expect(built, isA<PointAndSayScreen>());
            expect((built as PointAndSayScreen).language, 'yoruba');
        }
      },
    );

    testWidgets(
      '$routeName explicit yo still opens Yoruba',
      (WidgetTester tester) async {
        await _captureBuildContext(tester);
        final Widget built = _routeWidget(
          routeName,
          arguments: <String, dynamic>{'language': 'yo'},
        );
        switch (routeName) {
          case 'tone-rhythm-trainer':
            expect(built, isA<ToneRhythmTrainerScreen>());
            expect((built as ToneRhythmTrainerScreen).language, 'yo');
          case 'synthetic-voice-styles':
            expect(built, isA<SyntheticVoiceStylesScreen>());
            expect((built as SyntheticVoiceStylesScreen).language, 'yo');
          case 'point-and-say':
            expect(built, isA<PointAndSayScreen>());
            expect((built as PointAndSayScreen).language, 'yo');
        }
      },
    );
  }

  testWidgets(
    'phrase-dna-templates missing language stays null',
    (WidgetTester tester) async {
      await _captureBuildContext(tester);
      final Widget missing = _routeWidget('phrase-dna-templates');
      expect(missing, isA<PhraseDnaTemplatesScreen>());
      expect((missing as PhraseDnaTemplatesScreen).language, isNull);

      final Widget blank = _routeWidget(
        'phrase-dna-templates',
        arguments: <String, dynamic>{'language': '  '},
      );
      expect(blank, isA<PhraseDnaTemplatesScreen>());
      expect((blank as PhraseDnaTemplatesScreen).language, isNull);
    },
  );

  testWidgets(
    'phrase-dna-templates explicit yoruba stays yoruba',
    (WidgetTester tester) async {
      await _captureBuildContext(tester);
      final Widget built = _routeWidget(
        'phrase-dna-templates',
        arguments: <String, dynamic>{'language': 'yoruba'},
      );
      expect(built, isA<PhraseDnaTemplatesScreen>());
      expect((built as PhraseDnaTemplatesScreen).language, 'yoruba');
    },
  );
}
