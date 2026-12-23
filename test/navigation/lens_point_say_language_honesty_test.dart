import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/navigation/app_shell.dart';
import 'package:lingafriq/navigation/lens_entry.dart';
import 'package:lingafriq/navigation/stored_learner_language.dart';
import 'package:lingafriq/navigation/tab_routes.dart';
import 'package:lingafriq/screens/ar/point_and_say_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(Widget child) {
  return ProviderScope(
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

Widget _shell() {
  return _host(
    Builder(
      builder: (BuildContext context) {
        return AppShell(
          onLens: () {
            LensEntry.open(
              context,
              camera: LensCameraAccess.allowed,
              recognizerPresent: true,
            );
          },
        );
      },
    ),
  );
}

void _expectNotYoruba(String? language) {
  expect(language, isNot('yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('Yoruba'));
}

String? _openedPointSayLanguage(WidgetTester tester) {
  final Finder finder = find.byType(PointAndSayScreen);
  if (finder.evaluate().isEmpty) return null;
  return tester.widget<PointAndSayScreen>(finder).language;
}

Future<void> _openPointSay(WidgetTester tester) async {
  await tester.pumpWidget(_shell());
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(AppShell.toolKey(ShellTool.lens)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(LensSheet.actionKey(LensAction.pointSay)));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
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

  test('lensDestination missing language does not default to yoruba', () {
    final Widget missing = lensDestination(
      action: LensAction.pointSay,
      offline: false,
      recognizerPresent: true,
    );
    expect(missing, isA<NamedRouteStoredLanguageGate>());
    expect(missing, isNot(isA<PointAndSayScreen>()));

    final Widget blank = lensDestination(
      action: LensAction.pointSay,
      offline: false,
      recognizerPresent: true,
      pointSayLanguage: '  ',
    );
    expect(blank, isA<NamedRouteStoredLanguageGate>());
    expect(blank, isNot(isA<PointAndSayScreen>()));
  });

  test('lensDestination stored-style explicit languages stay themselves', () {
    expect(
      (lensDestination(
            action: LensAction.pointSay,
            offline: false,
            recognizerPresent: true,
            pointSayLanguage: 'hausa',
          )
          as PointAndSayScreen)
          .language,
      'hausa',
    );
    expect(
      (lensDestination(
            action: LensAction.pointSay,
            offline: false,
            recognizerPresent: true,
            pointSayLanguage: 'yoruba',
          )
          as PointAndSayScreen)
          .language,
      'yoruba',
    );
    expect(
      (lensDestination(
            action: LensAction.pointSay,
            offline: false,
            recognizerPresent: true,
            pointSayLanguage: 'yo',
          )
          as PointAndSayScreen)
          .language,
      'yo',
    );
  });

  testWidgets(
    'Lens Point and Say with no stored language does not open as yoruba',
    (WidgetTester tester) async {
      await _openPointSay(tester);
      _expectNotYoruba(_openedPointSayLanguage(tester));
      expect(find.byType(PointAndSayScreen), findsNothing);
      expect(find.text('Yoruba'), findsNothing);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    },
  );

  testWidgets(
    'Lens Point and Say stored hausa still opens hausa',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'hausa',
      });
      await _openPointSay(tester);
      expect(_openedPointSayLanguage(tester), 'hausa');
      _expectNotYoruba(_openedPointSayLanguage(tester));
      await tester.pump();
      expect(find.text('Hausa'), findsWidgets);
      expect(find.text('Yoruba'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'Lens Point and Say stored yoruba still opens yoruba',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'yoruba',
      });
      await _openPointSay(tester);
      expect(_openedPointSayLanguage(tester), 'yoruba');
      await _unmount(tester);
    },
  );

  testWidgets(
    'Lens Point and Say stored yo still opens yo',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'yo',
      });
      await _openPointSay(tester);
      expect(_openedPointSayLanguage(tester), 'yo');
      await _unmount(tester);
    },
  );

  testWidgets(
    'Lens Point and Say failed language load shows Retry',
    (WidgetTester tester) async {
      var loads = 0;
      await tester.pumpWidget(
        _host(
          NamedRouteStoredLanguageGate(
            loadLanguage: () async {
              loads += 1;
              if (loads == 1) {
                throw StateError('language load failed');
              }
              return 'hausa';
            },
            builder: (String language) => PointAndSayScreen(language: language),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.byType(PointAndSayScreen), findsNothing);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();
      expect(loads, 2);
      expect(_openedPointSayLanguage(tester), 'hausa');
      await _unmount(tester);
    },
  );
}
