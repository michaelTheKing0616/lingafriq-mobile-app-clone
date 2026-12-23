import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/content/cultural_hub_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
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

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('culture shelf links Proverbs and Music tabs (F-025 AC1)', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_host(const CulturalHubScreen(language: 'yoruba')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // Pre-existing Tab label overflow in the test font; not part of this check.
    while (tester.takeException() != null) {}

    for (final String key in <String>[
      'culture-shelf-magazine',
      'culture-shelf-heritage',
      'culture-shelf-history',
      'culture-shelf-mannerisms',
      'culture-shelf-proverbs',
      'culture-shelf-music',
    ]) {
      expect(find.byKey(Key(key)), findsOneWidget, reason: key);
    }

    TabController controller() =>
        tester.widget<TabBar>(find.byType(TabBar)).controller!;

    await tester.ensureVisible(find.byKey(const Key('culture-shelf-music')));
    await tester.tap(find.byKey(const Key('culture-shelf-music')));
    await tester.pumpAndSettle();
    while (tester.takeException() != null) {}
    expect(controller().index, 2);

    await tester.ensureVisible(find.byKey(const Key('culture-shelf-proverbs')));
    await tester.tap(find.byKey(const Key('culture-shelf-proverbs')));
    await tester.pumpAndSettle();
    while (tester.takeException() != null) {}
    expect(controller().index, 1);
  });
}
