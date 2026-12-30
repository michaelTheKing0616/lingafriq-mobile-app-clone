import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/avatars/cast/cast_file_cache.dart';
import 'package:lingafriq/avatars/cast/cast_session.dart';
import 'package:lingafriq/avatars/cast/cast_stage.dart';
import 'package:lingafriq/widgets/lingai/lingai_character.dart';
import 'package:rive/rive.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

import '../../golden/golden_harness.dart';

/// P11-040: CharacterChip goldens at 32 / 48 / 64 px for each expression state.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const chipExpressions = <String>[
    'neutral',
    'happy',
    'encouraging',
    'thinking',
    'concerned',
  ];
  const sizes = <double>[32, 48, 64];

  // rootBundle caches string futures; one settled in an earlier test's
  // zone never resumes under this test's fake clock, so start fresh.
  setUp(rootBundle.clear);

  setUpAll(() async {
    await RiveNative.init();
    CastFileCache.instance.renderer = Factory.flutter;
    await CastFileCache.instance.load(); // warm the decoded .riv in real time
    goldenFileComparator = ThresholdGoldenComparator(
      Uri.parse('test/avatars/goldens/chip_golden_test.dart'),
    );
  });

  for (final expression in chipExpressions) {
    for (final size in sizes) {
      testWidgets(
        'CharacterChip $expression at ${size.toInt()}px golden',
        (tester) async {
          final session = CastSession(preset: 'Polie');
          addTearDown(session.dispose);
          session.expression(expression, 0.85);
          session.reducedMotion(true);

          await pinSurface(tester, size: Size.square(size + 8));
          await tester.pumpWidget(
            MaterialApp(
              home: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(disableAnimations: true),
                  child: Center(
                    child: RepaintBoundary(
                      key: ValueKey('chip-$expression-$size'),
                      child: CastChip(session: session, size: size),
                    ),
                  ),
                ),
              ),
            ),
          );
          await _untilMascot(tester);
          session.expression(expression, 0.85);
          await tester.pump();
          await _untilMascot(tester);
          const expected = <String, LingAiMascotPose>{
            'neutral': LingAiMascotPose.idle,
            'happy': LingAiMascotPose.welcome,
            'encouraging': LingAiMascotPose.welcome,
            'thinking': LingAiMascotPose.idle,
            'concerned': LingAiMascotPose.sad,
          };
          expect(find.byType(LingAiCharacter), findsOneWidget);
          expect(
            tester.widget<LingAiCharacter>(find.byType(LingAiCharacter)).pose,
            expected[expression],
          );

          expect(tester.getSize(find.byType(CastChip)), Size.square(size));
          await expectLater(
            find.byKey(ValueKey('chip-$expression-$size')),
            matchesGoldenFile(
              'goldens/chip_${expression}_${size.toInt()}.png',
            ),
          );
        },
      );
    }
  }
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
