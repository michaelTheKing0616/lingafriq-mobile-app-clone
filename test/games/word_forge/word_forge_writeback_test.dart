import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lingafriq/games/word_forge/morphology_slots.dart';
import 'package:lingafriq/games/word_forge/word_forge_game.dart';
import 'package:lingafriq/games/word_forge/word_forge_screen.dart';
import 'package:lingafriq/games/word_forge/yoruba_serial_verbs.dart';
import 'package:lingafriq/learning/learner_model/learner_model_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'p8_926_word_forge_test.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('finished Word Forge session writes grammar skill for stored pattern',
      (tester) async {
    final model = LearnerModelService.instance;
    await model.initialize();
    final template = kWordForgeTemplatesYo.first;
    final solved = WordForgeSelection({
      for (final slot in template.slots)
        slot.kind: optionById(
          template,
          template.solutionBySlotKind[slot.kind]!,
        ),
    });
    await pumpWordForge(
      tester,
      WordForgeScreen(
        language: 'yo',
        initialPhase: WordForgePhase.playing,
        initialRound: WordForgeRound(
          template: template,
          selection: solved,
          roundIndex: 0,
        ),
        learnerIdResolver: () => 'learner-66',
        learnerModel: model,
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Check form'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Check form'));
    await tester.pumpAndSettle();
    expect(find.text('Well built'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    expect(find.textContaining('You forged'), findsOneWidget);

    final skill = template.patternRef;
    final state = model.getState(learnerId: 'learner-66', skillId: skill);
    expect(state.skillId, skill);
    expect(state.totalAttempts, greaterThan(0));
  });
}
