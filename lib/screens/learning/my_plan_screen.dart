import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/providers/learning_path_provider.dart';
import 'package:lingafriq/screens/learning/my_plan.dart';
import 'package:lingafriq/screens/learning/my_plan_store.dart';
import 'package:lingafriq/screens/onboarding/steps/goal_step.dart';
import 'package:lingafriq/screens/onboarding/steps/home_step.dart' show MenuRow;
import 'package:lingafriq/screens/onboarding/steps/plan_settings_screen.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/utils/curriculum_languages.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/widgets/learning_path/lesson_preview_sheet.dart'
    show estimatePathLessonMinutes;

const _tag = 'my_plan';
const _shownAhead = 4;
const _shownDone = 1;
const _targetChoices = 6;

/// Opens My plan. Completes with the path index the learner asked to see.
Future<int?> openMyPlan(BuildContext context, Language language) =>
    Navigator.of(context).push<int>(
      MaterialPageRoute<int>(
        builder: (_) => JourneyFrame(child: MyPlanScreen(language: language)),
      ),
    );

/// Entry to My plan at the top of the path.
class MyPlanEntry extends StatelessWidget {
  const MyPlanEntry({
    super.key,
    required this.done,
    required this.total,
    required this.onTap,
  });
  final int done;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final progress = l.f011OpenDone(done, total);
    return JourneyTheme(
      child: Builder(
        builder: (context) => Padding(
          padding: const EdgeInsets.fromLTRB(
            JSpace.lg,
            JSpace.sm,
            JSpace.lg,
            0,
          ),
          child: JourneyPressable(
            key: const Key('my-plan-open'),
            onTap: onTap,
            radius: JSpace.rPill,
            semanticLabel: joinPhrases([l.f011Open, progress]),
            excludeChildSemantics: true,
            builder: (context, s) => Container(
              constraints: const BoxConstraints(minHeight: JSpace.touch),
              padding: const EdgeInsets.symmetric(
                horizontal: JSpace.lg,
                vertical: JSpace.xs,
              ),
              decoration: BoxDecoration(
                color: s.pressed ? context.jc.surface : context.jc.raised,
                borderRadius: JSpace.rPill,
                border: Border.all(color: context.jc.line),
              ),
              child: Row(
                children: [
                  JourneyIcon(JourneyGlyph.flag, color: context.jc.brand),
                  const JGap(JSpace.sm),
                  Expanded(
                    // One line keeps the path in view at large text.
                    child: Text(
                      joinFacts([l.f011Open, progress]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.jt.label,
                    ),
                  ),
                  JourneyIcon(JourneyGlyph.chevron, color: context.jc.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _name(AppLocalizations l, Milestone m) => m.isWholePath
    ? l.f011WholePath
    : joinFacts([l.f011Unit(m.number), if (m.level.isNotEmpty) m.level]);

String _eta(BuildContext context, Milestone m) {
  final l = l10nOf(context);
  final weeks = m.weeks!;
  return l.f011ByDate(
    weeks == 1 ? l.f011OneWeek : l.f011Weeks(weeks),
    MaterialLocalizations.of(context).formatMediumDate(m.date!),
  );
}

/// F-011: goal, weekly target and a timeline of unit milestones.
class MyPlanScreen extends ConsumerStatefulWidget {
  const MyPlanScreen({super.key, required this.language});
  final Language language;

  @override
  ConsumerState<MyPlanScreen> createState() => _MyPlanScreenState();
}

class _MyPlanScreenState extends ConsumerState<MyPlanScreen> {
  late final MyPlanService _service = ref.read(
    myPlanServiceProvider(
      journeyLanguageCode(
        CurriculumLanguages.keyForApiLanguage(widget.language),
      ),
    ),
  );
  MyPlanState? _state;
  bool _failed = false;
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    // Reading the v2 plan may write to storage, so wait for the frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    if (!mounted) return;
    try {
      final s = _service.load();
      setState(() {
        _state = s;
        _failed = false;
      });
    } catch (e) {
      logger.error('plan not loaded', tag: _tag, error: e);
      setState(() => _failed = true);
    }
  }

  MyPlan _build(PathLessonsSnapshot s, List<PathUnitBannerData> units) =>
      buildMyPlan(
        lessons: s.lessons,
        units: units,
        choice: _state!.choice,
        minutesFor: estimatePathLessonMinutes,
        now: ref.read(journeyClockProvider)(),
      );

  Future<void> _edit(MyPlan plan) async {
    final saved = await Navigator.of(context).push<MyPlanState>(
      MaterialPageRoute<MyPlanState>(
        builder: (_) => JourneyFrame(
          child: _Editor(
            initial: _state!.choice,
            targets: plan.open,
            target: plan.target?.key,
            save: _service.save,
          ),
        ),
      ),
    );
    if (mounted && saved != null) setState(() => _state = saved);
  }

  Future<void> _settings() async {
    try {
      ref.journey.refreshProgress();
      await Navigator.of(context).push(planSettingsRoute());
      await ref.journey.settled;
    } catch (e) {
      logger.warn('plan settings failed', tag: _tag, error: e);
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final lessons = ref.watch(pathLessonsProvider(widget.language));
    final units = ref.watch(pathUnitsProvider(widget.language));
    final bar = JourneyTopBar(
      backLabel: l.journeyBack,
      onBack: () => Navigator.of(context).maybePop(),
    );
    Widget page(List<Widget> children, {Key? key}) =>
        JourneyPage(key: key, topBar: bar, children: children);

    if (_failed ||
        (lessons.hasError && !lessons.hasValue) ||
        (units.hasError && !units.hasValue)) {
      return page([
        JourneyEmpty(
          glyph: JourneyGlyph.warning,
          title: l.f011ErrorTitle,
          body: l.f011ErrorBody,
          action: JourneyButton(
            label: l.f011Retry,
            expand: false,
            onPressed: () {
              ref.invalidate(pathLessonsProvider(widget.language));
              ref.invalidate(pathUnitsProvider(widget.language));
              _load();
            },
          ),
        ),
      ]);
    }
    final snapshot = lessons.value;
    final state = _state;
    if (snapshot == null || !units.hasValue || state == null) {
      return page([JourneySkeleton(semanticLabel: l.f011Loading)]);
    }
    if (snapshot.lessons.isEmpty) {
      return page([
        JourneyEmpty(
          glyph: JourneyGlyph.path,
          title: l.f011NoLessonsTitle,
          body: l.f011NoLessonsBody,
        ),
      ]);
    }

    final plan = _build(snapshot, units.requireValue);
    final p = state.choice.profile;
    final target = plan.target;
    final current = plan.current;
    final hasV2Plan = state.fromV2 && ref.watch(learningPlanProvider) != null;

    final all = plan.milestones;
    var first = all.indexWhere((m) => m.state != MilestoneState.done);
    if (first < 0) first = all.length;
    final from = (first - _shownDone).clamp(0, all.length);
    final to = (first + _shownAhead).clamp(0, all.length);
    final shown = _showAll ? all : all.sublist(from, to);

    return page(key: const Key('my-plan'), [
      JourneyHeader(overline: widget.language.name, title: l.f011Title),
      const JGap(JSpace.lgx),
      if (snapshot.source == PathLessonSource.drift) ...[
        JourneyNotice(
          body: l.f011Offline,
          glyph: JourneyGlyph.offline,
          live: false,
        ),
        const JGap(JSpace.lg),
      ],
      JourneyPanel(
        outlined: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (p.goals.isNotEmpty) ...[
              _Fact(
                key: const Key('my-plan-goal'),
                label: l.f011GoalTitle,
                value: p.goals.map((g) => goalName(l, g)).join(', '),
              ),
              const JGap(JSpace.lg),
            ],
            if (state.choice.isComplete) ...[
              _Fact(
                key: const Key('my-plan-week'),
                label: l.f011WeekTitle,
                value: l.journeyWeekTotal(plan.weeklyMinutes!),
                detail: joinFacts([
                  l.journeyDaysWeek(p.daysPerWeek!),
                  if (plan.lessonsPerWeek case final n?)
                    n == 0 ? l.f011WeekPart : l.f011WeekLessons(n),
                ]),
              ),
              const JGap(JSpace.lg),
              if (target != null) ...[
                _Fact(
                  key: const Key('my-plan-eta'),
                  label: l.f011EtaTitle,
                  value: target.canDo.isEmpty ? _name(l, target) : target.canDo,
                  detail: _eta(context, target),
                ),
                const JGap(JSpace.xs),
                Text(l.f011EtaNote, style: context.jt.caption),
                const JGap(JSpace.lg),
              ],
            ] else ...[
              _Fact(
                key: const Key('my-plan-empty'),
                value: l.f011EmptyTitle,
                detail: l.f011EmptyBody,
              ),
              const JGap(JSpace.lg),
            ],
            JourneyButton(
              key: const Key('my-plan-edit'),
              label: state.choice.isComplete ? l.f011Edit : l.f011Start,
              leading: JourneyGlyph.edit,
              kind: state.choice.isComplete
                  ? JButtonKind.secondary
                  : JButtonKind.primary,
              onPressed: () => _edit(plan),
            ),
          ],
        ),
      ),
      const JGap(JSpace.lg),
      if (current != null)
        MenuRow(
          key: const Key('my-plan-current'),
          leading: const JourneyBadge(JourneyGlyph.play, size: JSpace.x3),
          title: l.f011Current,
          subtitle: current.name.trim().isEmpty ? null : current.name,
          onTap: () => Navigator.of(context).pop(plan.currentIndex),
        )
      else if (target == null)
        JourneyNotice(
          body: l.f011AllDone,
          glyph: JourneyGlyph.checkCircle,
          live: false,
        ),
      const JGap(JSpace.xxl),
      SectionTitle(l.f011Timeline),
      for (final (i, m) in shown.indexed)
        _Step(
          key: Key('milestone-${m.number - 1}'),
          milestone: m,
          showEta: state.choice.isComplete,
          last: i == shown.length - 1,
        ),
      if (shown.length < all.length)
        JourneyButton(
          key: const Key('my-plan-more'),
          label: l.f011More,
          kind: JButtonKind.quiet,
          onPressed: () => setState(() => _showAll = true),
        ),
      if (hasV2Plan) ...[
        const JGap(JSpace.xl),
        MenuRow(
          key: const Key('my-plan-settings'),
          leading: const JourneyBadge(JourneyGlyph.settings, size: JSpace.x3),
          title: l.f011Settings,
          subtitle: l.f011SettingsHint,
          onTap: _settings,
        ),
      ],
    ]);
  }
}

class _Fact extends StatelessWidget {
  const _Fact({super.key, this.label, required this.value, this.detail});
  final String? label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(label!.toUpperCase(), style: context.jt.overline),
          const JGap(JSpace.xs),
        ],
        Text(value, style: context.jt.h3),
        if (detail != null) ...[
          const JGap(JSpace.xs),
          Text(detail!, style: context.jt.small),
        ],
      ],
    ),
  );
}

class _Step extends StatelessWidget {
  const _Step({
    super.key,
    required this.milestone,
    required this.showEta,
    required this.last,
  });
  final Milestone milestone;
  final bool showEta;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final c = context.jc;
    final m = milestone;
    final done = m.state == MilestoneState.done;
    final here = m.state == MilestoneState.current;
    return MergeSemantics(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Column(
                children: [
                  Container(
                    width: JSpace.xl,
                    height: JSpace.xl,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? c.fill : (here ? c.brandSoft : c.canvas),
                      border: Border.all(
                        color: done || here ? c.brandMark : c.lineStrong,
                        width: JSpace.stroke,
                      ),
                    ),
                    child: done
                        ? JourneyIcon(
                            JourneyGlyph.check,
                            size: JSpace.iconSm,
                            color: c.onFill,
                          )
                        : null,
                  ),
                  if (!last)
                    Expanded(
                      child: Container(
                        width: JSpace.stroke,
                        color: done ? c.brandMark : c.line,
                      ),
                    ),
                ],
              ),
            ),
            const JGap(JSpace.md),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: JSpace.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_name(l, m), style: context.jt.title),
                    if (m.canDo.isNotEmpty)
                      Text(m.canDo, style: context.jt.body),
                    const JGap(JSpace.xs),
                    Text(
                      joinFacts([
                        done ? l.f011Done : l.f011OpenDone(m.done, m.total),
                        if (showEta && m.weeks != null) _eta(context, m),
                      ]),
                      style: context.jt.small,
                    ),
                    if (here || m.fitsGoal) ...[
                      const JGap(JSpace.sm),
                      Wrap(
                        spacing: JSpace.sm,
                        runSpacing: JSpace.xs,
                        children: [
                          if (here)
                            JourneyTag(label: l.f011Here, tone: JTone.brand),
                          if (m.fitsGoal)
                            JourneyTag(
                              label: l.f011Fits,
                              glyph: JourneyGlyph.target,
                              tone: JTone.warm,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Editor extends StatefulWidget {
  const _Editor({
    required this.initial,
    required this.targets,
    required this.target,
    required this.save,
  });
  final PlanChoice initial;
  final List<Milestone> targets;
  final String? target;
  final Future<MyPlanState> Function(PlanChoice) save;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late LearnerProfile _p = widget.initial.profile;
  late String? _target = widget.target;
  bool _busy = false;
  bool _failed = false;

  PlanChoice get _choice => PlanChoice(
    profile: _p,
    // Following the next step stays automatic until the learner picks one.
    targetKey: _target == widget.targets.firstOrNull?.key ? null : _target,
  );

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final saved = await widget.save(_choice);
      if (mounted) Navigator.of(context).pop(saved);
    } catch (e) {
      logger.error('plan not saved', tag: _tag, error: e);
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final choice = _choice;
    final weekly = choice.weeklyMinutes;
    final targets = [
      for (final (i, m) in widget.targets.indexed)
        if (i < _targetChoices || m.key == widget.target) m,
    ];
    return JourneyPage(
      key: const Key('my-plan-editor'),
      topBar: JourneyTopBar(
        backLabel: l.journeyBack,
        onBack: _busy ? null : () => Navigator.of(context).maybePop(),
      ),
      actions: [
        if (_failed)
          JourneyNotice(body: l.f011SaveFailed, tone: JTone.danger)
        else if (!choice.isComplete)
          Text(
            l.f011NeedAll,
            textAlign: TextAlign.center,
            style: context.jt.caption,
          ),
        JourneyButton(
          key: const Key('my-plan-save'),
          label: l.f011Save,
          busy: _busy,
          onPressed: choice.isComplete && !_busy ? _save : null,
        ),
      ],
      children: [
        JourneyHeader(title: l.f011EditTitle),
        const JGap(JSpace.xl),
        SectionTitle(l.onboardingAskWhy),
        GoalPicker(
          profile: _p,
          onChanged: (g) => setState(() => _p = _p.copyWith(goals: g)),
        ),
        const JGap(JSpace.xl),
        SectionTitle(l.onboardingAskTime),
        MinutesPicker(
          value: _p.minutes,
          onChanged: (m) => setState(() => _p = _p.copyWith(minutes: m)),
        ),
        const JGap(JSpace.xl),
        SectionTitle(l.journeyRhythmBody),
        DaysPicker(
          value: _p.daysPerWeek,
          onChanged: (d) => setState(() => _p = _p.copyWith(daysPerWeek: d)),
        ),
        if (weekly != null) ...[
          const JGap(JSpace.lg),
          WeekStrip(days: _p.daysPerWeek!, total: weekly),
        ],
        if (targets.length > 1) ...[
          const JGap(JSpace.xl),
          SectionTitle(l.f011TargetTitle),
          for (final m in targets)
            Padding(
              padding: const EdgeInsets.only(bottom: JSpace.sm),
              child: JourneyChoice(
                key: Key('target-${m.key}'),
                title: m.canDo.isEmpty ? _name(l, m) : m.canDo,
                subtitle: m.canDo.isEmpty ? null : _name(l, m),
                state: _target == m.key
                    ? JChoiceState.selected
                    : JChoiceState.idle,
                onTap: () => setState(() => _target = m.key),
              ),
            ),
        ],
      ],
    );
  }
}
