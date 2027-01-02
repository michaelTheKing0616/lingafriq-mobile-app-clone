import 'package:lingafriq/screens/onboarding/v2/learner_profile.dart';
import 'package:lingafriq/services/age_band_service.dart';

enum JourneyPhase { impression, language, profile, plan, lesson, start }

enum JourneyStep {
  welcome(JourneyPhase.impression),
  promise(JourneyPhase.impression, optional: true),
  language(JourneyPhase.language),
  age(JourneyPhase.language),
  guardian(JourneyPhase.language),
  firstWord(JourneyPhase.language, optional: true),
  experience(JourneyPhase.profile, optional: true),
  placement(JourneyPhase.profile, optional: true),
  goal(JourneyPhase.profile, optional: true),
  rhythm(JourneyPhase.profile, optional: true),
  preparing(JourneyPhase.plan),
  plan(JourneyPhase.plan, optional: true),
  lesson(JourneyPhase.lesson, optional: true),
  complete(JourneyPhase.lesson),
  save(JourneyPhase.start, optional: true),
  reminder(JourneyPhase.start, optional: true),
  avatar(JourneyPhase.start, optional: true),
  home(JourneyPhase.start);

  const JourneyStep(this.phase, {this.optional = false});
  final JourneyPhase phase;
  final bool optional;

  /// Steps that cannot be returned to.
  bool get isOneWay => const {
    // A child must not walk back to the sign-in on Welcome (P1-020).
    guardian,
    preparing,
    lesson,
    complete,
    save,
    reminder,
    avatar,
    home,
  }.contains(this);

  bool get showsProgress =>
      index >= language.index &&
      index <= plan.index &&
      this != guardian &&
      this != preparing;

  static JourneyStep? parse(Object? raw) =>
      values.where((s) => s.name == raw).firstOrNull;
}

/// Facts outside the profile that shape the path.
class FlowContext {
  const FlowContext({
    this.guardianConsented = false,
    this.lessonsDone = 0,
    this.offerSave = false,
    this.offerReminder = false,
    this.offerAvatar = false,
  });

  final bool guardianConsented;
  final int lessonsDone;
  final bool offerSave;
  final bool offerReminder;
  final bool offerAvatar;
}

/// The steps this learner sees, in order.
List<JourneyStep> stepsFor(
  LearnerProfile p, [
  FlowContext c = const FlowContext(),
]) {
  final steps = <JourneyStep>[
    JourneyStep.welcome,
    JourneyStep.promise,
    JourneyStep.language,
    JourneyStep.age,
  ];
  if (p.ageBand == AgeBand.child) {
    steps.add(JourneyStep.guardian);
    if (!c.guardianConsented) return steps;
  }
  steps.addAll([JourneyStep.firstWord, JourneyStep.experience]);
  if (p.experience?.offersPlacement == true) steps.add(JourneyStep.placement);
  steps.add(JourneyStep.goal);
  if (p.minutes != null) steps.add(JourneyStep.rhythm);
  steps.addAll([JourneyStep.preparing, JourneyStep.plan, JourneyStep.lesson]);
  if (c.lessonsDone > 0) {
    steps.addAll([JourneyStep.complete, ...afterLesson(c)]);
  }
  steps.add(JourneyStep.home);
  return steps;
}

/// Prompts that may follow a finished lesson.
List<JourneyStep> afterLesson(FlowContext c) => [
  if (c.lessonsDone > 0 && c.offerSave) JourneyStep.save,
  if (c.lessonsDone > 0 && c.offerReminder) JourneyStep.reminder,
  if (c.lessonsDone > 1 && c.offerAvatar) JourneyStep.avatar,
];

JourneyStep nextStep(JourneyStep from, LearnerProfile p, FlowContext c) {
  final steps = stepsFor(p, c);
  for (final s in steps) {
    if (s.index > from.index) return s;
  }
  return steps.last;
}

/// The earliest required step still unanswered before [target].
JourneyStep guard(JourneyStep target, LearnerProfile p, FlowContext c) {
  if (p.ageBand == AgeBand.child &&
      !c.guardianConsented &&
      p.language != null) {
    return JourneyStep.guardian;
  }
  if (target.index > JourneyStep.language.index && p.language == null) {
    return JourneyStep.language;
  }
  if (target.index > JourneyStep.age.index && p.ageBand == null) {
    return JourneyStep.age;
  }
  if (target.index > JourneyStep.guardian.index &&
      p.ageBand == AgeBand.child &&
      !c.guardianConsented) {
    return JourneyStep.guardian;
  }
  if (target.index >= JourneyStep.complete.index &&
      target != JourneyStep.home &&
      c.lessonsDone == 0) {
    return JourneyStep.home;
  }
  return target;
}

/// Where a learner migrated from v1 picks up.
JourneyStep firstOpenStep(LearnerProfile p, FlowContext c) {
  if (p.language == null) return JourneyStep.language;
  if (p.ageBand == null) return JourneyStep.age;
  return guard(JourneyStep.firstWord, p, c);
}

/// Fill per phase segment shown in the top bar.
List<double> progressFor(JourneyStep step, List<JourneyStep> steps) {
  const phases = [
    JourneyPhase.language,
    JourneyPhase.profile,
    JourneyPhase.plan,
  ];
  return [
    for (final ph in phases)
      if (ph.index < step.phase.index)
        1
      else if (ph.index > step.phase.index)
        0
      else
        () {
          final inPhase = steps.where((s) => s.phase == ph).toList();
          final at = inPhase.indexOf(step);
          return inPhase.isEmpty ? 1.0 : (at + 1) / inPhase.length;
        }(),
  ];
}
