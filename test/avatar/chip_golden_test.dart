import 'dart:io' as io;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/avatars/cast/cast_file_cache.dart';
import 'package:lingafriq/avatars/cast/cast_session.dart';
import 'package:lingafriq/avatars/cast/cast_stage.dart';
import 'package:lingafriq/widgets/lingai/lingai_character.dart';
import 'package:rive/rive.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // rootBundle caches string futures; one settled in an earlier test's
  // zone never resumes under this test's fake clock, so start fresh.
  setUp(rootBundle.clear);

  setUpAll(() async {
    await RiveNative.init();
    CastFileCache.instance.renderer = Factory.flutter;
    await CastFileCache.instance.load(); // warm the decoded .riv in real time
  });

  for (final size in [32.0, 48.0, 64.0]) {
    testWidgets('chip golden at ${size.toInt()} px', (tester) async {
      final session = CastSession(preset: 'Polie');
      addTearDown(session.dispose);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: Center(
                child: RepaintBoundary(
                  key: const Key('chip-golden'),
                  child: CastChip(session: session, size: size),
                ),
              ),
            ),
          ),
        ),
      );
      await _untilMascot(tester);
      expect(find.byType(LingAiCharacter), findsOneWidget);
      final character = tester.widget<LingAiCharacter>(find.byType(LingAiCharacter));
      expect(character.pose, LingAiMascotPose.idle);
      expect(
        tester.getSize(find.byType(LingAiCharacter)),
        Size.square(size),
      );
      expect(tester.getSize(find.byType(CastChip)), Size.square(size));
      final golden =
          'goldens/${io.Platform.operatingSystem}/chip_${size.toInt()}.png';
      await expectLater(
        find.byKey(const Key('chip-golden')),
        matchesGoldenFile(golden),
      );
    });
  }

  testWidgets('expression change is announced', (tester) async {
    final session = CastSession(preset: 'Polie');
    addTearDown(session.dispose);
    await tester.pumpWidget(MaterialApp(home: CastStage(session: session)));
    expect(find.bySemanticsLabel('Polie looks neutral'), findsOneWidget);
    session.onPersonaEmotion('proud');
    session.onMic(true);
    await tester.pump();
    expect(
      find.bySemanticsLabel('Polie looks proud and is listening'),
      findsOneWidget,
    );
  });

  testWidgets('offscreen chip pauses its controller', (tester) async {
    final session = CastSession(preset: 'Polie');
    addTearDown(session.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 200,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 400),
                  CastChip(session: session, size: 48),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await _untilMascot(tester);
    // The bundled LingAI image is static, including while offscreen.
    expect(tester.binding.transientCallbackCount, 0);

    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pump();
    final chip = tester.getRect(find.byType(CastChip, skipOffstage: true));
    final view = tester.getRect(find.byType(SingleChildScrollView));
    expect(view.contains(chip.center), isTrue);
    expect(find.byType(LingAiCharacter), findsOneWidget);
    expect(tester.binding.transientCallbackCount, 0);

    session.expression('concerned');
    await tester.pump();
    expect(
      tester.widget<LingAiCharacter>(find.byType(LingAiCharacter)).pose,
      LingAiMascotPose.sad,
    );
  });
}

Future<void> _untilMascot(WidgetTester tester) async {
  final mascot = find.descendant(
    of: find.byType(CastStage),
    matching: find.byType(LingAiCharacter),
  );
  for (var i = 0; i < 40; i++) {
    if (mascot.evaluate().isNotEmpty) {
      final images = find
          .descendant(of: mascot, matching: find.byType(Image))
          .evaluate()
          .toList();
      await tester.runAsync(() async {
        for (final e in images) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await tester.pump();
      final raw = find.descendant(of: mascot, matching: find.byType(RawImage));
      if (raw.evaluate().isNotEmpty &&
          tester.widget<RawImage>(raw).image != null) {
        return;
      }
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  fail('CharacterChip did not produce a decoded LingAI mascot');
}
