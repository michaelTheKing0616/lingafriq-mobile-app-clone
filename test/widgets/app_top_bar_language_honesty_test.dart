import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/lens/lens_screen.dart';
import 'package:lingafriq/screens/lens/see_it_in_the_wild.dart';
import 'package:lingafriq/widgets/app_top_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

const LensAvailability _ready = LensAvailability(
  available: true,
  reason: LensAvailabilityReason.ready,
);

Widget _host(Widget child) {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void _expectNotInventedYoruba() {
  expect(find.text('Yoruba'), findsNothing);
  expect(find.text('YO'), findsNothing);
  expect(find.text('yo'), findsNothing);
}

String? _openedLensFallback(WidgetTester tester) {
  final Finder finder = find.byType(LensScreen);
  if (finder.evaluate().isEmpty) return null;
  return tester.widget<LensScreen>(finder).fallbackLanguage;
}

Future<void> _pumpTopBar(
  WidgetTester tester, {
  String? language,
  Future<String?> Function()? loadLanguage,
}) async {
  await tester.pumpWidget(
    _host(
      Scaffold(
        appBar: AppTopBar(
          title: 'Today',
          language: language,
          lensPreflight: _ready,
          loadLanguage: loadLanguage,
        ),
      ),
    ),
  );
}

Future<void> _tapLens(WidgetTester tester) async {
  await tester.tap(find.byType(LensTopBarButton));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 4));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('AppTopBar missing language stays unlabeled', () {
    const AppTopBar bar = AppTopBar();
    expect(bar.language, isNull);
    expect(bar.language, isNot('yoruba'));
    expect(bar.language, isNot('yo'));
  });

  testWidgets(
    'AppTopBar with no stored or passed language does not open Lens as Yoruba',
    (WidgetTester tester) async {
      await _pumpTopBar(tester);
      await _tapLens(tester);
      expect(_openedLensFallback(tester), isNull);
      expect(find.byType(LensScreen), findsNothing);
      _expectNotInventedYoruba();
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    },
  );

  testWidgets(
    'blank AppTopBar language does not open Lens as Yoruba',
    (WidgetTester tester) async {
      await _pumpTopBar(tester, language: '  ');
      await _tapLens(tester);
      expect(find.byType(LensScreen), findsNothing);
      _expectNotInventedYoruba();
      expect(find.text('Unavailable'), findsOneWidget);
    },
  );

  testWidgets(
    'AppTopBar stored hausa still opens Lens as hausa',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'hausa',
      });
      await _pumpTopBar(tester);
      await _tapLens(tester);
      expect(_openedLensFallback(tester), 'hausa');
      expect(find.text('Hausa'), findsOneWidget);
      _expectNotInventedYoruba();
      await _unmount(tester);
    },
  );

  testWidgets(
    'AppTopBar stored yoruba still opens Lens as yoruba',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'yoruba',
      });
      await _pumpTopBar(tester);
      await _tapLens(tester);
      expect(_openedLensFallback(tester), 'yoruba');
      expect(find.text('Yoruba'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets(
    'AppTopBar stored yo still opens Lens as yo',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'yo',
      });
      await _pumpTopBar(tester);
      await _tapLens(tester);
      expect(_openedLensFallback(tester), 'yo');
      expect(find.text('Yoruba'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets(
    'explicit AppTopBar language still wins when nothing is stored',
    (WidgetTester tester) async {
      await _pumpTopBar(tester, language: 'hausa');
      await _tapLens(tester);
      expect(_openedLensFallback(tester), 'hausa');
      expect(find.text('Hausa'), findsOneWidget);
      _expectNotInventedYoruba();
      await _unmount(tester);
    },
  );

  testWidgets(
    'LensTopBarButton stored hausa still opens Lens as hausa',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'hausa',
      });
      await tester.pumpWidget(
        _host(
          const Scaffold(
            body: LensTopBarButton(preflight: _ready),
          ),
        ),
      );
      await _tapLens(tester);
      expect(_openedLensFallback(tester), 'hausa');
      expect(find.text('Hausa'), findsOneWidget);
      _expectNotInventedYoruba();
      await _unmount(tester);
    },
  );

  testWidgets(
    'failed AppTopBar language load shows Retry',
    (WidgetTester tester) async {
      var loads = 0;
      await _pumpTopBar(
        tester,
        loadLanguage: () async {
          loads += 1;
          if (loads == 1) {
            throw StateError('language load failed');
          }
          return 'hausa';
        },
      );
      await _tapLens(tester);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.byType(LensScreen), findsNothing);
      _expectNotInventedYoruba();

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(loads, 2);
      expect(_openedLensFallback(tester), 'hausa');
      expect(find.text('Retry'), findsNothing);
      await _unmount(tester);
    },
  );
}
