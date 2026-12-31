import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/avatars/cast/cast_session.dart';
import 'package:lingafriq/avatars/cast/cast_stage.dart';
import 'package:lingafriq/widgets/animations/polie_reaction_widget.dart';
import 'package:lingafriq/widgets/lingai/lingai_character.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

String shownAsset(WidgetTester tester) {
  final image = tester.widget<Image>(
    find.descendant(
      of: find.byType(LingAiCharacter),
      matching: find.byType(Image),
    ),
  );
  return (image.image as AssetImage).assetName;
}

Offset offset(WidgetTester tester) => tester
    .widget<FractionalTranslation>(
      find.descendant(
        of: find.byType(LingAiCharacter),
        matching: find.byType(FractionalTranslation),
      ),
    )
    .translation;

void main() {
  test('states use friendly, distinct LingAI poses', () {
    expect(
      LingAiCharacter.poseFor(activity: 'speaking', expression: 'focused'),
      LingAiMascotPose.welcome,
    );
    expect(
      LingAiCharacter.poseFor(activity: 'listening', expression: 'curious'),
      LingAiMascotPose.idle,
    );
    expect(
      LingAiCharacter.poseFor(
        activity: 'encouraging',
        expression: 'concerned',
      ),
      LingAiMascotPose.thumbsUp,
    );
    expect(
      LingAiCharacter.poseFor(activity: 'hinting', expression: 'concerned'),
      LingAiMascotPose.sad,
    );
    expect(
      LingAiCharacter.poseFor(activity: 'waving'),
      LingAiMascotPose.wave,
    );
  });

  testWidgets('cast wave and speaking render through LingAI and settle', (
    tester,
  ) async {
    final session = CastSession(preset: 'Learner');
    addTearDown(session.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 120,
            height: 120,
            child: CastStage(session: session),
          ),
        ),
      ),
    );
    session.fire('wave');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(shownAsset(tester), LingAiMascotPose.wave.assetPath);
    await tester.pumpAndSettle();

    session.activity('celebrating');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(shownAsset(tester), LingAiMascotPose.celebrate.assetPath);
    expect(offset(tester).dy, lessThan(0));
    await tester.pumpAndSettle();
    expect(offset(tester), Offset.zero);

    session.activity('speaking');
    session.viseme('aa', 1);
    await tester.pump();
    await tester.pumpAndSettle();
    expect(shownAsset(tester), LingAiMascotPose.welcome.assetPath);
    expect(offset(tester).dy, lessThan(0));
  });

  testWidgets('reduced motion keeps every state still', (tester) async {
    Widget app(String activity) => MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Center(
              child: LingAiCharacter.forState(
                activity: activity,
                expression: 'neutral',
                width: 80,
                height: 80,
                speechLevel: 1,
              ),
            ),
          ),
        );
    await tester.pumpWidget(app('idle'));
    for (final state in [
      'speaking',
      'celebrating',
      'listening',
      'encouraging',
      'idle',
    ]) {
      await tester.pumpWidget(app(state));
      await tester.pump(const Duration(milliseconds: 100));
      expect(offset(tester), Offset.zero);
      final rotation = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(LingAiCharacter),
              matching: find.byType(Transform),
            )
            .first,
      );
      expect(rotation.transform, Matrix4.identity());
    }
    await tester.pumpAndSettle();
  });

  testWidgets('reaction and roleplay characters use LingAI', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                const PolieReactionWidget(state: PolieReactionState.excited),
                LingAiCharacterPortrait(
                  character: LingAiRoleplayCharacter.forSceneAndLanguage(
                    scene: 'market',
                    language: 'Yoruba',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LingAiCharacter), findsNWidgets(2));
    expect(
      tester
          .widgetList<LingAiCharacter>(find.byType(LingAiCharacter))
          .first
          .pose,
      LingAiMascotPose.celebrate,
    );
  });
}
