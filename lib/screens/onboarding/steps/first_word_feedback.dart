import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/first_word_feedback_service.dart';
import 'package:lingafriq/services/journey_voice_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';

/// P3-077: honest feedback on one syllable, with no number.
class FirstWordFeedbackView extends StatelessWidget {
  const FirstWordFeedbackView({
    super.key,
    required this.feedback,
    required this.language,
  });
  final FirstWordFeedback feedback;
  final String language;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final part = feedback.syllable ?? '';
    final (title, body, tone, glyph) = switch (feedback.kind) {
      FeedbackKind.clear => (
        l.journeyFbClear,
        l.journeyFbClearBody(part),
        JTone.success,
        JourneyGlyph.checkCircle,
      ),
      FeedbackKind.practice => (
        l.journeyFbPractice,
        l.journeyFbPracticeBody(part),
        JTone.warm,
        JourneyGlyph.waveform,
      ),
      FeedbackKind.unsure => (
        l.toneUnsure,
        l.toneTryQuiet,
        JTone.warning,
        JourneyGlyph.question,
      ),
      FeedbackKind.unavailable => (
        l.journeyFbOff,
        l.journeyFbOffBody,
        JTone.neutral,
        JourneyGlyph.cloud,
      ),
      FeedbackKind.selfReported => (
        l.lineYouSaidGreeting,
        l.journeyFbSelfBody(language),
        JTone.warm,
        JourneyGlyph.checkCircle,
      ),
    };
    return Column(
      key: Key('feedback-${feedback.kind.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (feedback.syllable != null) ...[
          Text(
            l.firstWordHeard,
            textAlign: TextAlign.center,
            style: context.jt.caption,
          ),
          TargetLine(
            part,
            align: TextAlign.center,
            style: context.jt.target.copyWith(fontWeight: FontWeight.w700),
          ),
          const JGap(JSpace.md),
        ],
        JourneyNotice(title: title, body: body, tone: tone, glyph: glyph),
      ],
    );
  }
}

enum _Mic { probing, ready, live, checking, denied, none }

/// Captures one spoken attempt. Falls back to saying it aloud unrecorded.
class SpeakPanel extends ConsumerStatefulWidget {
  const SpeakPanel({
    super.key,
    required this.text,
    required this.languageKey,
    required this.onResult,
    this.allowScoring = true,
  });

  final String text;
  final String languageKey;
  final ValueChanged<FirstWordFeedback> onResult;
  final bool allowScoring;

  @override
  ConsumerState<SpeakPanel> createState() => _SpeakPanelState();
}

class _SpeakPanelState extends ConsumerState<SpeakPanel> {
  static const _maxTake = Duration(seconds: 6);
  late final JourneyRecorder _rec = ref.read(journeyRecorderProvider);
  _Mic _mic = _Mic.probing;
  Timer? _limit;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    final band = ref.read(journeyControllerProvider).profile.ageBand;
    if (!widget.allowScoring || !FirstWordFeedbackService.mayUpload(band)) {
      _mic = _Mic.none;
    } else {
      _probe();
    }
  }

  Future<void> _probe() async {
    var a = MicAccess.unavailable;
    try {
      a = await _rec.access();
    } catch (e) {
      logger.warn('mic status unknown', tag: 'onboarding_v2', error: e);
    }
    if (!mounted) return;
    // An unasked permission also reads as denied, so ask on first touch.
    setState(() => _mic = a == MicAccess.unavailable ? _Mic.none : _Mic.ready);
  }

  @override
  void dispose() {
    _limit?.cancel();
    if (_mic == _Mic.live) unawaited(_abandon());
    super.dispose();
  }

  Future<void> _abandon() async {
    try {
      final path = await _rec.stop();
      if (path != null) await _rec.discard(path);
    } catch (e) {
      logger.warn('take not discarded', tag: 'onboarding_v2', error: e);
    }
  }

  Future<void> _start() async {
    if (_starting || _mic != _Mic.ready) return;
    _starting = true;
    try {
      var access = await _rec.access();
      if (access == MicAccess.denied) {
        access = await _rec.request();
        if (!mounted) return;
      }
      if (!mounted) return;
      if (access != MicAccess.granted) {
        if (access == MicAccess.denied) {
          ref.journey.metrics.track(OnboardingEvent.micDenied);
        }
        setState(
          () => _mic = access == MicAccess.denied ? _Mic.denied : _Mic.none,
        );
        return;
      }
      final ok = await _rec.start();
      if (!mounted) {
        if (ok) await _abandon();
        return;
      }
      setState(() => _mic = ok ? _Mic.live : _Mic.none);
      if (ok) _limit = Timer(_maxTake, _stop);
    } catch (e) {
      logger.warn('take not started', tag: 'onboarding_v2', error: e);
      if (mounted) setState(() => _mic = _Mic.none);
    } finally {
      _starting = false;
    }
  }

  Future<void> _stop() async {
    if (_mic != _Mic.live) return;
    _limit?.cancel();
    setState(() => _mic = _Mic.checking);
    final service = ref.read(firstWordFeedbackServiceProvider);
    final band = ref.read(journeyControllerProvider).profile.ageBand;
    var result = const FirstWordFeedback(FeedbackKind.unavailable);
    try {
      final path = await _rec.stop();
      if (path != null) {
        result = await service.evaluate(
          audioPath: path,
          expectedText: widget.text,
          language: widget.languageKey,
          band: band,
        );
      }
    } catch (e) {
      logger.warn('take not checked', tag: 'onboarding_v2', error: e);
    }
    if (!mounted) return;
    setState(() => _mic = _Mic.ready);
    widget.onResult(result);
  }

  Future<void> _settings() async {
    try {
      await _rec.openSettings();
      if (mounted) setState(() => _mic = _Mic.ready);
    } catch (e) {
      logger.warn('settings not opened', tag: 'onboarding_v2', error: e);
      if (mounted) setState(() => _mic = _Mic.none);
    }
  }

  void _said() =>
      widget.onResult(const FirstWordFeedback(FeedbackKind.selfReported));

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = context.jt;
    final said = JourneyButton(
      key: const Key('said-it'),
      label: l.buttonISaidIt,
      leading: JourneyGlyph.check,
      onPressed: _said,
    );
    switch (_mic) {
      case _Mic.probing:
        return const SizedBox(height: JSpace.x9);
      case _Mic.denied:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            JourneyNotice(
              key: const Key('mic-denied'),
              title: l.journeyMicOff,
              body: l.journeyMicOffBody,
              glyph: JourneyGlyph.micOff,
              tone: JTone.warning,
              action: JourneyLink(
                label: l.journeyOpenSettings,
                onTap: _settings,
              ),
            ),
            const JGap(JSpace.lg),
            said,
          ],
        );
      case _Mic.none:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.journeyMicNone, textAlign: TextAlign.center, style: t.title),
            const JGap(JSpace.xs),
            Text(
              l.journeyMicNoneBody,
              textAlign: TextAlign.center,
              style: t.small,
            ),
            const JGap(JSpace.md),
            said,
          ],
        );
      case _Mic.ready || _Mic.live || _Mic.checking:
        final (state, label, hint) = switch (_mic) {
          _Mic.live => (JMicState.recording, l.buttonStop, l.journeyMicLive),
          _Mic.checking => (
            JMicState.checking,
            l.journeyMicCheck,
            l.journeyMicCheck,
          ),
          _ => (JMicState.idle, l.buttonHoldToTalk, l.journeyMicHint),
        };
        return Column(
          children: [
            JourneyMicButton(
              state: state,
              semanticLabel: label,
              onStart: _start,
              onStop: _stop,
            ),
            const JGap(JSpace.sm),
            Semantics(
              liveRegion: true,
              child: Text(hint, textAlign: TextAlign.center, style: t.label),
            ),
            const JGap(JSpace.xs),
            Text(
              l.journeyMicPrivacy,
              textAlign: TextAlign.center,
              style: t.caption,
            ),
            if (_mic == _Mic.ready)
              JourneyButton(
                label: l.journeySayWithout,
                kind: JButtonKind.quiet,
                expand: false,
                onPressed: () => setState(() => _mic = _Mic.none),
              ),
          ],
        );
    }
  }
}
