import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/navigation/hub_me.dart';
import 'package:lingafriq/screens/tabs_view/profile/about_us_screen.dart';
import 'package:lingafriq/screens/tabs_view/profile/app_policy_screen.dart';

const String _marketing = 'be the first to know when the app is out';
const String _loveAfrika = 'We love Afrika';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('repo has no stored or API About or App Policy source', () {
    expect(
      File('docs/privacy/PRIVACY_POLICY.md').existsSync(),
      isTrue,
      reason: 'Privacy policy is a Settings legal doc, not App Policy.',
    );
    expect(File('assets/content/about.json').existsSync(), isFalse);
    expect(File('assets/content/app_policy.json').existsSync(), isFalse);
    expect(File('app-policy.html').existsSync(), isFalse);

    final String about = File(
      'lib/screens/tabs_view/profile/about_us_screen.dart',
    ).readAsStringSync();
    final String policy = File(
      'lib/screens/tabs_view/profile/app_policy_screen.dart',
    ).readAsStringSync();
    expect(about, isNot(contains(_marketing)));
    expect(about, isNot(contains(_loveAfrika)));
    expect(policy, isNot(contains(_marketing)));
    expect(policy, isNot(contains(_loveAfrika)));
    expect(about, isNot(contains('Our Mission')));
    expect(policy, isNot(contains('Our Mission')));
  });

  test('live About and Policy routes mount screens with no loader', () {
    final String app = File('lib/my_app.dart').readAsStringSync();
    expect(app, contains('AboutUsScreen.routeKey: (_) => const AboutUsScreen()'));
    expect(app, contains("'policy': (_) => const AppPolicyScreen()"));
    expect(AboutUsScreen.routeKey, 'me/about');
    expect(AppPolicyScreen.routeKey, 'policy');
  });

  test('Me hub still marks About not available', () {
    final MePlace? about = MeRoutes.find(MeRoutes.about);
    expect(about, isNotNull);
    expect(about!.kind, MePlaceKind.notAvailable);
    expect(MeRoutes.openingFor(MeRoutes.about), isA<MeGapOpening>());
  });

  testWidgets('Me About tap opens MeNotAvailablePage, not AboutUsScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_host(const MeHub()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(MeHub.placeKey('about')));
    await tester.tap(find.byKey(MeHub.placeKey('about')));
    await tester.pumpAndSettle();

    expect(find.byType(MeNotAvailablePage), findsOneWidget);
    expect(find.byType(AboutUsScreen), findsNothing);
    expect(find.textContaining(_marketing), findsNothing);
    expect(find.textContaining(_loveAfrika), findsNothing);
    final ModalRoute<dynamic> route = ModalRoute.of(
      tester.element(find.byType(MeNotAvailablePage)),
    )!;
    expect(route.settings.name, '/me/about');
  });

  testWidgets('live named About route with no args stays empty', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_routes());
    await tester.tap(find.byKey(const ValueKey<String>('open-about')));
    await tester.pumpAndSettle();

    expect(find.byType(AboutUsScreen), findsOneWidget);
    expect(find.byKey(AboutUsScreen.emptyKey), findsOneWidget);
    expect(find.text('No story is saved.'), findsOneWidget);
    expect(find.byKey(AboutUsScreen.storyKey), findsNothing);
    expect(find.textContaining(_marketing), findsNothing);
    expect(find.textContaining(_loveAfrika), findsNothing);
    expect(find.textContaining('Our Story'), findsNothing);
    expect(find.textContaining('AI transparency'), findsNothing);
  });

  testWidgets('live named Policy route with no args stays unavailable', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_routes());
    await tester.tap(find.byKey(const ValueKey<String>('open-policy')));
    await tester.pumpAndSettle();

    expect(find.byType(AppPolicyScreen), findsOneWidget);
    expect(find.byKey(AppPolicyScreen.emptyKey), findsOneWidget);
    expect(find.text('Unavailable'), findsWidgets);
    expect(find.byKey(AppPolicyScreen.bodyKey), findsNothing);
    expect(find.textContaining(_marketing), findsNothing);
    expect(find.textContaining(_loveAfrika), findsNothing);
  });

  testWidgets('About failed load with nothing stored shows Retry', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(AboutUsScreen(load: () async => const AboutView.error())),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AboutUsScreen.errorKey), findsOneWidget);
    expect(find.text('Retry'), findsWidgets);
    expect(find.byKey(AboutUsScreen.storyKey), findsNothing);
    expect(find.textContaining(_marketing), findsNothing);
  });

  testWidgets('About stored story still shows after a failed load', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        AboutUsScreen(
          stored: 'Saved reviewed story',
          load: () async => const AboutView.error(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AboutUsScreen.storyKey), findsOneWidget);
    expect(find.text('Saved reviewed story'), findsOneWidget);
    expect(find.byKey(AboutUsScreen.errorKey), findsNothing);
    expect(find.textContaining(_marketing), findsNothing);
  });

  testWidgets('Policy failed load with nothing stored shows Retry', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(AppPolicyScreen(load: () async => const PolicyView.error())),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AppPolicyScreen.errorKey), findsOneWidget);
    expect(find.text('Retry'), findsWidgets);
    expect(find.byKey(AppPolicyScreen.bodyKey), findsNothing);
    expect(find.textContaining(_marketing), findsNothing);
    expect(find.textContaining(_loveAfrika), findsNothing);
  });

  testWidgets('Policy stored text still shows after a failed load', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        AppPolicyScreen(
          stored: 'Saved reviewed policy',
          load: () async => const PolicyView.error(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AppPolicyScreen.bodyKey), findsOneWidget);
    expect(find.text('Saved reviewed policy'), findsOneWidget);
    expect(find.byKey(AppPolicyScreen.errorKey), findsNothing);
    expect(find.textContaining(_marketing), findsNothing);
  });

  testWidgets('About and Policy at 200% text stay honest', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_host(const AboutUsScreen(), scale: 2));
    await tester.pumpAndSettle();
    expect(find.byKey(AboutUsScreen.emptyKey), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_host(const AppPolicyScreen(), scale: 2));
    await tester.pumpAndSettle();
    expect(find.byKey(AppPolicyScreen.emptyKey), findsOneWidget);
    expect(find.textContaining(_marketing), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Widget _host(Widget child, {double scale = 1}) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (BuildContext context, Widget? child) {
      final MediaQueryData data = MediaQuery.of(context);
      return MediaQuery(
        data: data.copyWith(textScaler: TextScaler.linear(scale)),
        child: child ?? const SizedBox.shrink(),
      );
    },
    home: child,
  );
}

Widget _routes() {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    onGenerateRoute: (RouteSettings settings) {
      final String raw = settings.name ?? '';
      final String key = raw.startsWith('/') ? raw.substring(1) : raw;
      if (key == AboutUsScreen.routeKey) {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AboutUsScreen(),
        );
      }
      if (key == AppPolicyScreen.routeKey) {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AppPolicyScreen(),
        );
      }
      return null;
    },
    home: Builder(
      builder: (BuildContext context) {
        return Column(
          children: <Widget>[
            TextButton(
              key: const ValueKey<String>('open-about'),
              onPressed: () {
                Navigator.of(context).pushNamed(AboutUsScreen.routePath);
              },
              child: const Text('open-about'),
            ),
            TextButton(
              key: const ValueKey<String>('open-policy'),
              onPressed: () {
                Navigator.of(context).pushNamed(AppPolicyScreen.routeKey);
              },
              child: const Text('open-policy'),
            ),
          ],
        );
      },
    ),
  );
}
