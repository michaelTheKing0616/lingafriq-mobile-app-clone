import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/navigation/unlock_stages.dart';
import 'package:lingafriq/services/age_band_service.dart';
import 'package:lingafriq/services/onboarding_metrics.dart';

import 'harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('content', () {
    test('every offered language has full, translated content', () {
      for (final l in pack.languages.where((l) => l.available)) {
        if (l.art != null) expect(File(l.art!).existsSync(), isTrue);
        final plan = LearningPlan.build(adult, l);
        expect(plan.units, hasLength(4), reason: l.code);
        for (final u in plan.units) {
          for (final e in buildLesson(u, l)) {
            if (e.isChoice) {
              expect(e.options, hasLength(3));
              expect(e.options, contains(e.word));
            }
          }
        }
        expect(buildLadder(l), hasLength(4));
      }
      final raw = jsonDecode(File(starterPackAsset).readAsStringSync());
      for (final l in raw['languages']) {
        for (final w in l['words'] ?? []) {
          expect((w['gloss'] as Map).keys, containsAll(['en', 'fr', 'ar']));
        }
      }
    });

    test('coming-soon languages cannot be chosen', () {
      expect(pack.find('ber'), isNull);
      expect(pack.find('ar-maghreb'), isNull);
    });

    test('broken content is a FormatException', () {
      expect(() => StarterPack.parse('[]'), throwsFormatException);
      expect(
        () => StarterPack.parse('{"languages":[{}]}'),
        throwsFormatException,
      );
    });
  });

  group('flow', () {
    test('a child stops at the guardian step', () {
      final p = adult.copyWith(ageBand: AgeBand.child);
      expect(stepsFor(p).last, JourneyStep.guardian);
      expect(
        guard(JourneyStep.home, p, const FlowContext()),
        JourneyStep.guardian,
      );
    });

    test('required answers cannot be bypassed', () {
      const c = FlowContext();
      expect(
        guard(JourneyStep.home, const LearnerProfile(), c),
        JourneyStep.language,
      );
      expect(
        guard(JourneyStep.goal, const LearnerProfile(language: 'yo'), c),
        JourneyStep.age,
      );
    });

    test('branches follow answers', () {
      expect(stepsFor(adult), isNot(contains(JourneyStep.placement)));
      expect(stepsFor(adult), isNot(contains(JourneyStep.rhythm)));
      final p = adult.copyWith(experience: Experience.some, minutes: 5);
      expect(
        stepsFor(p),
        containsAll([JourneyStep.placement, JourneyStep.rhythm]),
      );
    });

    test('prompts wait for finished lessons', () {
      FlowContext c(int n) => FlowContext(
        lessonsDone: n,
        offerSave: true,
        offerReminder: true,
        offerAvatar: true,
      );
      expect(afterLesson(c(0)), isEmpty);
      expect(afterLesson(c(1)), [JourneyStep.save, JourneyStep.reminder]);
      expect(afterLesson(c(2)), contains(JourneyStep.avatar));
    });

    test('progress fills phase by phase', () {
      final s = stepsFor(adult);
      expect(progressFor(JourneyStep.plan, s), [1, 1, 1]);
      expect(progressFor(JourneyStep.language, s).last, 0);
    });
  });

  group('profile and plan', () {
    test('round-trips through JSON', () {
      final p = adult.copyWith(
        familySpeaks: true,
        firstWord: FirstWordOutcome.spoken,
        experience: Experience.advanced,
        placement: const PlacementResult(
          mode: PlacementMode.adaptive,
          startUnit: 2,
          abilities: {'reading': 0.5},
        ),
        goals: [Goal.travel],
        minutes: 15,
        daysPerWeek: 3,
        dayPart: DayPart.night,
      );
      final back = LearnerProfile.fromJson(jsonDecode(jsonEncode(p.toJson())));
      expect(back.toJson(), p.toJson());
      expect(back.entryPath, EntryPath.placed);
    });

    test('drops invalid stored values', () {
      final p = LearnerProfile.fromJson(const {
        'age_band': 'teen',
        'goals': const ['partner', 'nope', 'work'],
        'minutes': 99,
      });
      expect(p.goals, [Goal.work]);
      expect(p.minutes, isNull);
    });

    test('heritage puts family words first', () {
      final plan = LearningPlan.build(
        adult.copyWith(goals: [Goal.heritage]),
        pack.find('sw')!,
      );
      expect(plan.units.first.theme, StarterTheme.family);
      expect(
        buildLesson(plan.path.first, plan.language).first.word.theme,
        StarterTheme.family,
      );
    });

    test('known themes move later and the start wraps', () {
      final p = adult.copyWith(
        placement: const PlacementResult(
          mode: PlacementMode.ladder,
          knownThemes: ['family'],
        ),
      );
      expect(LearningPlan.orderFor(p).last, StarterTheme.family);
      final plan = LearningPlan.build(
        adult.copyWith(startUnit: 9),
        pack.find('yo')!,
      );
      expect(plan.startUnit, 4);
      expect(plan.path.map((u) => u.number), [4, 1, 2, 3]);
    });

    test('avatar unlocks after two lessons, never locks old users', () {
      expect(AvatarUnlock.isOpen(joinedInV2: true, lessonsDone: 1), isFalse);
      expect(AvatarUnlock.isOpen(joinedInV2: true, lessonsDone: 2), isTrue);
      expect(AvatarUnlock.isOpen(joinedInV2: false, lessonsDone: 0), isTrue);
    });
  });
}
