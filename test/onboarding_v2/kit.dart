import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/journey/journey.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:riverpod/misc.dart' show Override;

import '../compliance/golden_kit.dart';

const phone = Size(390, 844);
const smallPhone = Size(320, 568);
const shotKey = Key('journey-shot');

/// Set JOURNEY_SHOTS to a folder to also write 2x review captures.
final _shots = Platform.environment['JOURNEY_SHOTS'];

Future<void> loadJourneyFonts(String testPath) async {
  await loadComplianceFonts(testPath, tolerance: 0.02);
  const j = 'assets/fonts/journey';
  const l = 'assets/fonts/lingafriq';
  const families = {
    JourneyType.displayFamily: [
      '$j/Brygada1918-Medium',
      '$j/Brygada1918-SemiBold',
      '$j/Brygada1918-MediumItalic',
    ],
    JourneyType.textFamily: [
      '$j/Onest-Regular',
      '$j/Onest-Medium',
      '$j/Onest-SemiBold',
      '$j/Onest-Bold',
    ],
    JourneyType.targetFamily: [
      'assets/google_fonts/Andika-Regular',
      'assets/google_fonts/Andika-Bold',
    ],
    'JourneyIcons': ['$j/JourneyIcons-Regular'],
    'JourneyIconsFill': ['$j/JourneyIcons-Fill'],
    'NotoSansEthiopic': ['$l/NotoSansEthiopic-Regular'],
    'NotoSansTifinagh': ['$l/NotoSansTifinagh-Regular'],
  };
  for (final e in families.entries) {
    final loader = FontLoader(e.key);
    for (final f in e.value) {
      loader.addFont(File('$f.ttf').readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  }
}

Future<void> pumpJourney(
  WidgetTester tester,
  Widget home, {
  List<Override> overrides = const [],
  ProviderContainer? container,
  double scale = 1,
  bool dark = false,
  String locale = 'en',
  Size size = phone,
  bool reduced = false,
  bool settle = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    RepaintBoundary(
      key: shotKey,
      child: _scope(
        container,
        overrides,
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: dark ? Brightness.dark : Brightness.light,
          ),
          locale: Locale(locale),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          // Mirrors the app root, which pins the scale to 1.
          builder: (ctx, child) => MediaQuery(
            data: MediaQuery.of(ctx).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: reduced,
            ),
            child: child!,
          ),
          home: home,
        ),
      ),
    ),
  );
  if (settle) await settleJourney(tester);
}

Future<void> settleJourney(WidgetTester tester) async {
  await tester.pumpAndSettle();
  final images = find.byType(Image).evaluate().toList();
  if (images.isEmpty) return;
  await tester.runAsync(() async {
    for (final e in images) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pumpAndSettle();
}

Future<void> golden(WidgetTester tester, String name) async {
  expect(tester.takeException(), isNull);
  if (_shots != null) {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(shotKey),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }
  await expectLater(
    find.byKey(shotKey),
    matchesGoldenFile('goldens/$name.png'),
  );
}

Future<void> tapOn(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

Widget _scope(ProviderContainer? c, List<Override> o, Widget child) => c == null
    ? ProviderScope(overrides: o, retry: (_, _) => null, child: child)
    : UncontrolledProviderScope(container: c, child: child);
