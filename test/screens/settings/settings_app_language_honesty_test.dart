import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/settings/settings_screen_material3.dart';
import 'package:lingafriq/services/localization/dynamic_localization_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

Future<void> _pumpSettings(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(_host(const SettingsScreenMaterial3()));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  final Finder tile = find.text('App language');
  await tester.scrollUntilVisible(
    tile,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump();
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 4));
}

void _drainKnownPickerExceptions(WidgetTester tester) {
  Object? exception = tester.takeException();
  while (exception != null) {
    final String message = exception.toString();
    final bool isKnownPickerIssue =
        message.contains('ListTile background color or ink splashes') ||
        message.contains('Multiple exceptions');
    if (!isKnownPickerIssue) {
      fail('Unexpected exception: $exception');
    }
    exception = tester.takeException();
  }
}

void _expectUnlabeledAppLanguage() {
  expect(find.text('english'), findsNothing);
  expect(find.text('English'), findsNothing);
  expect(DynamicLocalizationService.currentLanguage, isNull);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await DynamicLocalizationService.initialize();
  });

  test('Settings source does not invent an English app language', () {
    final String source = File(
      'lib/screens/settings/settings_screen_material3.dart',
    ).readAsStringSync();
    expect(source, isNot(contains("useState('english')")));
    expect(source, isNot(contains('useState("english")')));
    expect(source, isNot(contains('orElse: () => AppLanguage.english')));
    expect(source, contains('useState<String?>(null)'));
    expect(source, contains('DynamicLocalizationService.currentLanguage'));
    expect(source, contains("prefs.getString('app_language')"));
    expect(
      source,
      contains('DynamicLocalizationService.setLanguage(appLang.code)'),
    );
  });

  testWidgets('missing stored app language stays unlabeled on Settings', (
    WidgetTester tester,
  ) async {
    await _pumpSettings(tester);
    expect(find.text('App language'), findsOneWidget);
    _expectUnlabeledAppLanguage();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_language'), isNull);
    expect(prefs.getString('app_language'), isNot('en'));
    await _unmount(tester);
  });

  testWidgets(
    'unknown stored app language stays unlabeled and is not persisted as en',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'app_language': 'xx-not-a-locale',
      });
      await DynamicLocalizationService.initialize();
      await _pumpSettings(tester);
      expect(find.text('english'), findsNothing);
      expect(find.text('English'), findsNothing);
      expect(DynamicLocalizationService.currentLanguage, isNull);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_language'), 'xx-not-a-locale');
      expect(prefs.getString('app_language'), isNot('en'));
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored DynamicLocalizationService language name is shown on Settings',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'app_language': 'yo',
      });
      await DynamicLocalizationService.initialize();
      expect(DynamicLocalizationService.currentLanguage, AppLanguage.yoruba);
      await _pumpSettings(tester);
      expect(find.text(AppLanguage.yoruba.name), findsOneWidget);
      expect(find.text('english'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored SharedPreferences app language codes and identifiers are shown',
    (WidgetTester tester) async {
      const Map<String, AppLanguage> stored = <String, AppLanguage>{
        'en': AppLanguage.english,
        'yo': AppLanguage.yoruba,
        'sw': AppLanguage.swahili,
        'ha': AppLanguage.hausa,
        'english': AppLanguage.english,
        'yoruba': AppLanguage.yoruba,
      };

      for (final MapEntry<String, AppLanguage> entry in stored.entries) {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'app_language': entry.key,
        });
        await DynamicLocalizationService.initialize();
        await _pumpSettings(tester);
        expect(
          find.text(entry.value.name),
          findsOneWidget,
          reason: 'stored ${entry.key}',
        );
        expect(find.text('english'), findsNothing);
        await _unmount(tester);
      }
    },
  );

  testWidgets('choosing a listed language persists that language code', (
    WidgetTester tester,
  ) async {
    await _pumpSettings(tester);
    _expectUnlabeledAppLanguage();

    await tester.tap(find.text('App language'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    _drainKnownPickerExceptions(tester);
    expect(find.text('Select Language'), findsOneWidget);

    final Finder hausa = find.text(AppLanguage.hausa.name);
    await tester.scrollUntilVisible(
      hausa,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pump();
    _drainKnownPickerExceptions(tester);
    await tester.tap(hausa);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    _drainKnownPickerExceptions(tester);

    expect(DynamicLocalizationService.currentLanguage, AppLanguage.hausa);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_language'), 'ha');
    expect(prefs.getString('app_language'), isNot('en'));
    expect(find.text(AppLanguage.hausa.name), findsOneWidget);
    await _unmount(tester);
  });
}
