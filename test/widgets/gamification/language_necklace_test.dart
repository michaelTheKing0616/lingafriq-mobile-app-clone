import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/widgets/gamification/language_necklace.dart';

import '../../compliance/golden_kit.dart';

List<NecklaceUnit> _yoruba({required int mastered}) {
  final out = <NecklaceUnit>[];
  var i = 0;
  for (final level in ['A1', 'A2', 'B1', 'B2', 'C1', 'C2']) {
    for (var u = 0; u < 7; u++) {
      out.add(NecklaceUnit(mastered: i < mastered, milestone: u == 6, level: level));
      i++;
    }
  }
  return out;
}

Widget _app(Widget child, {Brightness brightness = Brightness.light}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: brightness, fontFamily: 'Roboto'),
      home: Scaffold(
        backgroundColor: brightness == Brightness.dark ? const Color(0xFF161412) : Colors.white,
        body: Center(
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );

Future<void> _save(WidgetTester t, GlobalKey key, String path) async {
  await t.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() => loadComplianceFonts('test/widgets/gamification/language_necklace_test.dart'));

  testWidgets('labels the necklace with mastered units', (t) async {
    await t.pumpWidget(SizedBox(width: 390, height: 250, child: _app(LanguageNecklace(languageName: "Yoruba", units: _yoruba(mastered: 9)))));
    expect(find.bySemanticsLabel('Yoruba necklace: 9 of 42 units'), findsOneWidget);
    expect(find.text('9 of 42 units'), findsOneWidget);
  });

  testWidgets('new learner sees the empty state', (t) async {
    await t.pumpWidget(SizedBox(width: 390, height: 250, child: _app(LanguageNecklace(languageName: 'Yoruba', units: _yoruba(mastered: 0)))));
    expect(find.bySemanticsLabel('Yoruba necklace: 0 of 42 units'), findsOneWidget);
    expect(find.textContaining('Master a unit to add your first bead'), findsOneWidget);
  });

  testWidgets('render necklace light and dark', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 800);
    addTearDown(t.view.reset);
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: key,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 390, height: 250, child: _app(LanguageNecklace(languageName: 'Yoruba', units: _yoruba(mastered: 9)))),
          SizedBox(width: 390, height: 250, child: _app(LanguageNecklace(languageName: 'Yoruba', units: _yoruba(mastered: 0)))),
          SizedBox(width: 390, height: 250, child: _app(LanguageNecklace(languageName: 'Yoruba', units: _yoruba(mastered: 16)), brightness: Brightness.dark)),
        ],
      ),
    ));
    await t.pumpAndSettle();
    Directory('/workspace/badge-concepts/rollout').createSync(recursive: true);
    await _save(t, key, '/workspace/badge-concepts/rollout/necklace.png');
  });
}
