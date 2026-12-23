import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/splash/splash_greeting.dart';
import 'package:lingafriq/screens/splash/splash_screen_material3.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpSplash(WidgetTester tester, Future<void> ready) {
    return tester.pumpWidget(
      ProviderScope(
        child: ScreenUtilInit(
          designSize: const Size(428, 926),
          minTextAdapt: true,
          builder: (context, _) {
            return MaterialApp(
              builder: (context, child) {
                ScreenUtil.init(context, designSize: const Size(428, 926));
                return child ?? const SizedBox.shrink();
              },
              home: SplashScreenMaterial3(ready: ready),
            );
          },
        ),
      ),
    );
  }

  Future<void> settleGreeting(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  test('missing language does not become yo or Báwo', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    expect(SplashGreeting.textFor(null), isNull);
    expect(SplashGreeting.textFor(''), isNull);
    expect(SplashGreeting.textFor('   '), isNull);

    final greeting = await SplashGreeting.load(prefs);
    expect(greeting, isNull);
    expect(prefs.getString(SplashGreeting.cacheKey), isNull);
    expect(prefs.getString(SplashGreeting.languageKey), isNull);
  });

  test('blank stored language does not cache yo', () async {
    SharedPreferences.setMockInitialValues({
      SplashGreeting.languageKey: '   ',
    });
    final prefs = await SharedPreferences.getInstance();

    final greeting = await SplashGreeting.load(prefs);
    expect(greeting, isNull);
    expect(prefs.getString(SplashGreeting.cacheKey), isNull);
  });

  test('unknown stored language does not fall back to Yoruba', () async {
    SharedPreferences.setMockInitialValues({
      SplashGreeting.languageKey: 'xx',
    });
    final prefs = await SharedPreferences.getInstance();

    expect(SplashGreeting.textFor('xx'), isNull);
    final greeting = await SplashGreeting.load(prefs);
    expect(greeting, isNull);
    expect(prefs.getString(SplashGreeting.cacheKey), isNull);
  });

  test('stored yo still shows Báwo', () async {
    SharedPreferences.setMockInitialValues({
      SplashGreeting.languageKey: 'yo',
    });
    final prefs = await SharedPreferences.getInstance();

    expect(SplashGreeting.textFor('yo'), 'Báwo');
    final greeting = await SplashGreeting.load(prefs);
    expect(greeting, isNotNull);
    expect(greeting!.languageCode, 'yo');
    expect(greeting.text, 'Báwo');
    expect(prefs.getString(SplashGreeting.cacheKey), 'yo|Báwo');
  });

  test('stored yoruba shows Báwo', () async {
    SharedPreferences.setMockInitialValues({
      SplashGreeting.languageKey: 'yoruba',
    });
    final prefs = await SharedPreferences.getInstance();

    expect(SplashGreeting.textFor('yoruba'), 'Báwo');
    expect(SplashGreeting.textFor('Yoruba'), 'Báwo');
    final greeting = await SplashGreeting.load(prefs);
    expect(greeting, isNotNull);
    expect(greeting!.languageCode, 'yoruba');
    expect(greeting.text, 'Báwo');
    expect(prefs.getString(SplashGreeting.cacheKey), 'yoruba|Báwo');
    expect(prefs.getString(SplashGreeting.languageKey), 'yoruba');
  });

  test('stored greeting slugs map only to existing greetings', () {
    expect(SplashGreeting.textFor('hausa'), 'Sannu');
    expect(SplashGreeting.textFor('igbo'), 'Ndewo');
    expect(SplashGreeting.textFor('swahili'), 'Habari');
    expect(SplashGreeting.textFor('zulu'), 'Sawubona');
    expect(SplashGreeting.textFor('amharic'), 'ሰላም');
    expect(SplashGreeting.textFor('pidgin'), isNull);
    expect(SplashGreeting.textFor('xhosa'), isNull);
  });

  test('cached yo greeting still loads Báwo', () async {
    SharedPreferences.setMockInitialValues({
      SplashGreeting.cacheKey: 'yo|Báwo',
    });
    final prefs = await SharedPreferences.getInstance();

    final greeting = await SplashGreeting.load(prefs);
    expect(greeting, isNotNull);
    expect(greeting!.languageCode, 'yo');
    expect(greeting.text, 'Báwo');
  });

  testWidgets('missing splash language does not show Báwo', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final ready = Completer<void>();
    await pumpSplash(tester, ready.future);
    await settleGreeting(tester);

    expect(find.text('Báwo'), findsNothing);
    expect(find.byKey(const Key('splash-greeting')), findsNothing);
    expect(find.text('Connecting Africa Through Language'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SplashGreeting.cacheKey), isNull);

    ready.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('stored yo on splash still shows Báwo', (tester) async {
    SharedPreferences.setMockInitialValues({
      SplashGreeting.languageKey: 'yo',
    });
    final ready = Completer<void>();
    await pumpSplash(tester, ready.future);
    await settleGreeting(tester);

    expect(find.byKey(const Key('splash-greeting')), findsOneWidget);
    expect(find.text('Báwo'), findsOneWidget);

    ready.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('stored yoruba on splash shows Báwo', (tester) async {
    SharedPreferences.setMockInitialValues({
      SplashGreeting.languageKey: 'yoruba',
    });
    final ready = Completer<void>();
    await pumpSplash(tester, ready.future);
    await settleGreeting(tester);

    expect(find.byKey(const Key('splash-greeting')), findsOneWidget);
    expect(find.text('Báwo'), findsOneWidget);

    ready.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('stored Yoruba on splash shows Báwo', (tester) async {
    SharedPreferences.setMockInitialValues({
      SplashGreeting.languageKey: 'Yoruba',
    });
    final ready = Completer<void>();
    await pumpSplash(tester, ready.future);
    await settleGreeting(tester);

    expect(find.byKey(const Key('splash-greeting')), findsOneWidget);
    expect(find.text('Báwo'), findsOneWidget);

    ready.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('unknown stored language does not show Báwo', (tester) async {
    SharedPreferences.setMockInitialValues({
      SplashGreeting.languageKey: 'xx',
    });
    final ready = Completer<void>();
    await pumpSplash(tester, ready.future);
    await settleGreeting(tester);

    expect(find.text('Báwo'), findsNothing);
    expect(find.byKey(const Key('splash-greeting')), findsNothing);

    ready.complete();
    await tester.pumpAndSettle();
  });
}
