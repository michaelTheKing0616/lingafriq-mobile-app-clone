import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/steps/exercise_view.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/first_word_feedback_service.dart';
import 'package:lingafriq/services/journey_placement_source.dart';
import 'package:lingafriq/services/journey_voice_service.dart';
import 'package:lingafriq/services/placement/irt_selector.dart';
import 'package:lingafriq/utils/structured_logger.dart';

/// P3-078: short adaptive placement, or an unscored warm-up.
class PlacementStep extends ConsumerStatefulWidget {
  const PlacementStep({super.key});
  @override
  ConsumerState<PlacementStep> createState() => _PlacementStepState();
}

class _PlacementStepState extends ConsumerState<PlacementStep> {
  late final ClipPlayer _player;
  late final StarterLanguage _lang = ref.read(learningPlanProvider)!.language;
  late DateTime _began;
  bool _loading = true;
  bool _running = false;
  IrtSelector? _irt;
  IrtItem? _item;
  List<Exercise> _ladder = const [];
  int _rung = 0;
  final _known = <String>[];
  FirstWordFeedback? _spoken;
  PlacementResult? _result;

  @override
  void initState() {
    super.initState();
    _player = ClipPlayer(ref.read(journeyAudioProvider));
    _load();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final c = ref.journey;
    final p = ref.read(journeyControllerProvider).profile;
    var bank = <IrtItem>[];
    try {
      final rows = await ref.read(journeyPlacementSourceProvider)(_lang.code);
      bank = [
        for (final r in rows)
          if (IrtItem.fromMap(r) case final i?)
            if (i.skill != PlacementSkill.speaking ||
                FirstWordFeedbackService.mayUpload(p.ageBand))
              i,
      ];
    } catch (e) {
      logger.warn('placement bank failed', tag: 'onboarding_v2', error: e);
    }
    if (!mounted) return;
    if (IrtSelector.canRun(bank)) {
      _irt = IrtSelector(bank, prior: p.experience?.prior ?? 0);
    } else {
      _ladder = buildLadder(_lang);
      c.metrics.track(OnboardingEvent.placementFallback, {'bank': bank.length});
    }
    setState(() => _loading = false);
  }

  void _begin() {
    _began = ref.journey.now;
    setState(() {
      _running = true;
      _item = _irt?.next();
    });
    if (_irt == null && _ladder.isEmpty) _finish();
  }

  void _answerIrt(bool? correct) {
    final irt = _irt!;
    irt.record(_item!, correct);
    final next = irt.isDone(ref.journey.now.difference(_began))
        ? null
        : irt.next();
    if (next == null) return _finish();
    setState(() {
      _item = next;
      _spoken = null;
    });
  }

  void _answerLadder(bool? correct) {
    final e = _ladder[_rung];
    if (correct == true && e.isChoice) _known.add(e.word.theme.name);
    if (_rung + 1 >= _ladder.length) return _finish();
    setState(() {
      _rung++;
      _spoken = null;
    });
  }

  void _finish() {
    final irt = _irt;
    final result = irt == null
        ? PlacementResult(
            mode: PlacementMode.ladder,
            knownThemes: [..._known],
            itemIds: [for (final e in _ladder) e.word.id],
          )
        : PlacementResult(
            mode: PlacementMode.adaptive,
            startUnit: irt.startUnit,
            abilities: {
              for (final e in irt.abilities.entries) e.key.name: e.value,
            },
            itemIds: irt.itemIds,
          );
    final c = ref.journey;
    c.metrics.track(OnboardingEvent.placementCompleted, {
      'mode': result.mode.name,
      'items': result.itemIds.length,
      'start_unit': result.startUnit,
    });
    c.update((p) => p.copyWith(placement: result, startUnit: null));
    setState(() => _result = result);
  }

  bool? get _spokenScore => switch (_spoken?.kind) {
    FeedbackKind.clear => true,
    FeedbackKind.practice => false,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    const step = JourneyStep.placement;
    if (_loading) {
      return StepPage(
        step: step,
        children: [JourneySkeleton(semanticLabel: l.journeyLoading)],
      );
    }
    if (_result case final r?) {
      final plan = ref.watch(learningPlanProvider)!;
      final unit = plan.path.first;
      return StepPage(
        key: const ValueKey('placed'),
        step: step,
        centered: true,
        showSkip: false,
        actions: [ContinueButton(onPressed: () => ref.journey.advance(step))],
        children: [
          const JourneyReveal(
            celebrate: true,
            child: Guide(LingAiMascotPose.thumbsUp),
          ),
          const JGap(JSpace.xl),
          JourneyHeader(
            center: true,
            title: l.journeyPlaceDone,
            body: r.mode == PlacementMode.adaptive
                ? l.journeyPlaceDoneBody(themeName(l, unit.theme))
                : l.journeyPlaceDoneWarm,
          ),
        ],
      );
    }
    if (!_running) {
      return StepPage(
        key: const ValueKey('intro'),
        step: step,
        centered: true,
        showSkip: false,
        actions: [
          ContinueButton(label: l.buttonStart, onPressed: _begin),
          JourneyButton(
            key: const Key('place-skip'),
            label: l.journeyPlaceStart,
            kind: JButtonKind.quiet,
            onPressed: () => ref.journey.skip(step),
          ),
        ],
        children: [
          const Guide(LingAiMascotPose.determined),
          const JGap(JSpace.xl),
          JourneyHeader(
            center: true,
            title: l.journeyPlaceTitle,
            body: l.journeyPlaceBody,
          ),
          if (_irt == null) ...[
            const JGap(JSpace.xl),
            JourneyNotice(
              key: const Key('place-warmup'),
              body: l.journeyPlaceWarm,
              glyph: JourneyGlyph.seed,
              tone: JTone.warm,
              live: false,
            ),
          ],
        ],
      );
    }
    final irt = _irt;
    final item = _item;
    final answer = irt == null ? _answerLadder : _answerIrt;
    final speaking = irt == null
        ? _ladder[_rung].kind == ExerciseKind.speak
        : item!.skill == PlacementSkill.speaking;
    final at = irt?.administered ?? _rung;
    final total = irt == null ? _ladder.length : IrtSelector.maxItems;
    return StepPage(
      key: ValueKey('item-$at'),
      step: step,
      actions: [
        if (speaking && _spoken != null)
          ContinueButton(onPressed: () => answer(_spokenScore))
        else
          JourneyButton(
            key: const Key('dont-know'),
            label: l.journeyDontKnow,
            kind: JButtonKind.secondary,
            onPressed: () => answer(speaking ? null : false),
          ),
      ],
      children: [
        Text(
          l.journeyProgress(at + 1, total).toUpperCase(),
          style: context.jt.overline,
        ),
        const JGap(JSpace.md),
        JourneyReveal(
          child: irt == null
              ? ExerciseBody(
                  exercise: _ladder[_rung],
                  language: _lang,
                  player: _player,
                  picked: null,
                  graded: false,
                  onPick: (o) => answer(o.id == _ladder[_rung].word.id),
                  feedback: _spoken,
                  onSpoken: (f) => setState(() => _spoken = f),
                )
              : _irtBody(item!),
        ),
        if (irt == null) ...[
          const JGap(JSpace.md),
          ContentLabel(wordId: _ladder[_rung].word.id),
        ],
      ],
    );
  }

  Widget _irtBody(IrtItem item) {
    final l = context.l;
    final t = context.jt;
    final listening = item.skill == PlacementSkill.listening;
    final speaking = item.skill == PlacementSkill.speaking;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            listening
                ? l.journeyWhatHeard
                : (speaking ? l.journeySayThis : item.prompt),
            style: t.h2,
          ),
        ),
        const JGap(JSpace.lgx),
        if (listening || speaking) ...[
          JourneyPanel(
            child: listening
                ? ListenableBuilder(
                    listenable: _player,
                    builder: (context, _) {
                      final s = _player.stateOf(item.id);
                      return Column(
                        children: [
                          JourneyAudioButton(
                            state: s,
                            prominent: true,
                            label: l.buttonPlayAudio,
                            semanticLabel: l.buttonPlayAudio,
                            onPressed: () =>
                                _player.toggle(item.id, item.audio!),
                          ),
                          if (s == JAudioState.failed) ...[
                            const JGap(JSpace.md),
                            JourneyNotice(
                              body: l.journeyAudioFail,
                              tone: JTone.danger,
                            ),
                          ],
                        ],
                      );
                    },
                  )
                : TargetLine(
                    item.prompt,
                    align: TextAlign.center,
                    style: t.targetLg,
                  ),
          ),
          const JGap(JSpace.lgx),
        ],
        if (speaking)
          SpeakExercise(
            text: item.prompt,
            language: _lang,
            feedback: _spoken,
            onResult: (f) => setState(() => _spoken = f),
          )
        else
          for (var i = 0; i < item.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: JSpace.sm),
              child: JourneyChoice(
                key: Key('irt-$i'),
                title: item.options[i],
                onTap: () => _answerIrt(i == item.answer),
              ),
            ),
      ],
    );
  }
}
