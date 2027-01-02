import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/account_link_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';

enum _Stage { choose, email, code, merging, mergeFailed, addPasskey }

/// P3-083: offers an account after the first lesson.
class SaveProgressStep extends ConsumerStatefulWidget {
  const SaveProgressStep({super.key});
  @override
  ConsumerState<SaveProgressStep> createState() => _SaveProgressStepState();
}

class _SaveProgressStepState extends ConsumerState<SaveProgressStep> {
  static final _emailShape = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
  final _email = TextEditingController();
  final _code = TextEditingController();
  late final AccountLinkGateway _gateway = ref
      .read(accountLinkServiceProvider)
      .gateway;
  var _stage = _Stage.choose;
  LinkMethod? _method;
  LinkOutcome? _problem;
  bool _busy = false;
  bool _badEmail = false;

  @override
  void initState() {
    super.initState();
    // Resumed after signing in but before the merge landed.
    if (_gateway.isSignedIn) {
      _stage = _Stage.merging;
      WidgetsBinding.instance.addPostFrameCallback((_) => _merge());
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  void _go(_Stage s) => setState(() {
    _stage = s;
    _problem = null;
    _busy = false;
  });

  Future<void> _run(Future<LinkOutcome> Function() call) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    var out = LinkOutcome.failed;
    try {
      out = await call();
    } catch (e) {
      logger.warn('link failed', tag: 'onboarding_v2', error: e);
    }
    if (!mounted) return;
    switch (out) {
      case LinkOutcome.linked:
        ref.journey.metrics.track(OnboardingEvent.accountLinked, {
          'method': _method?.name ?? 'unknown',
        });
        await _merge();
      case LinkOutcome.linkSent:
        _go(_Stage.code);
      default:
        setState(() {
          _busy = false;
          _problem = out;
        });
    }
  }

  Future<void> _merge() async {
    _go(_Stage.merging);
    var ok = false;
    try {
      ok = await ref.journey.mergeIntoAccount();
    } catch (e) {
      logger.warn('merge failed', tag: 'onboarding_v2', error: e);
    }
    if (!mounted) return;
    if (!ok) return _go(_Stage.mergeFailed);
    if (_method == LinkMethod.passkey && _code.text.isNotEmpty) {
      return _go(_Stage.addPasskey);
    }
    _close();
  }

  Future<void> _close() async {
    final offer = ref.read(journeyExitsProvider).afterSignUp;
    if (offer != null) {
      if (_offering) return;
      _offering = true;
      try {
        await offer(context);
      } catch (e) {
        logger.warn('offer after sign-up failed', tag: 'onboarding_v2', error: e);
      }
      if (!mounted) return;
    }
    ref.journey.closePrompt(JourneyStep.save);
  }

  bool _offering = false;

  void _choose(LinkMethod m) {
    _method = m;
    switch (m) {
      case LinkMethod.passkey || LinkMethod.email:
        _go(_Stage.email);
      case LinkMethod.google || LinkMethod.apple:
        _run(() => _gateway.linkWithProvider(m));
    }
  }

  void _send() {
    final v = _email.text.trim();
    if (!_emailShape.hasMatch(v)) return setState(() => _badEmail = true);
    _run(() => _gateway.sendEmailLink(v));
  }

  Future<void> _addPasskey() async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    var out = LinkOutcome.failed;
    try {
      out = await _gateway.addPasskey();
    } catch (e) {
      logger.warn('passkey not added', tag: 'onboarding_v2', error: e);
    }
    if (!mounted) return;
    if (out == LinkOutcome.linked) return _close();
    setState(() {
      _busy = false;
      _problem = out;
    });
  }

  Widget? _notice(AppLocalizations l) => switch (_problem) {
    null => null,
    LinkOutcome.cancelled => JourneyNotice(body: l.journeyLinkCancel),
    LinkOutcome.offline => JourneyNotice(
      title: l.errorNoNetwork,
      body: l.errorConnectTryAgain,
      glyph: JourneyGlyph.offline,
      tone: JTone.warning,
    ),
    _ => JourneyNotice(body: l.journeyLinkFail, tone: JTone.danger),
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final notice = _notice(l);
    final gap = [
      if (notice != null) ...[notice, const JGap(JSpace.lg)],
    ];
    final back = JourneyTopBar(
      backLabel: l.journeyBack,
      onBack: _busy ? null : () => _go(_Stage.choose),
    );
    switch (_stage) {
      case _Stage.choose:
        final g = ref.watch(
          journeyControllerProvider.select((s) => s.progress),
        );
        final first = g.lessonsDone;
        final plan = ref.watch(learningPlanProvider)!;
        final done = g.doneIn(plan.language.code);
        final kept = plan.units
            .where((u) => done.contains(u.id))
            .fold(0, (n, u) => n + u.words.length);
        return JourneyPage(
          key: const ValueKey(_Stage.choose),
          centered: true,
          actions: [
            Text(
              l.onboardingSaveLater,
              textAlign: TextAlign.center,
              style: context.jt.caption,
            ),
            JourneyButton(
              key: const Key('journey-skip'),
              label: l.buttonSkipForNow,
              kind: JButtonKind.quiet,
              onPressed: _busy
                  ? null
                  : () => ref.journey.skip(JourneyStep.save),
            ),
          ],
          children: [
            const Guide(LingAiMascotPose.welcome, size: JSpace.x8),
            const JGap(JSpace.lg),
            JourneyHeader(
              center: true,
              title: l.onboardingAskSave,
              body: first <= 1
                  ? joinPhrases([
                      l.onboardingSaveDone,
                      l.onboardingSaveWhy,
                    ], ' ')
                  : l.onboardingSaveWhy,
            ),
            if (kept > 0) ...[
              const JGap(JSpace.lg),
              Center(
                child: JourneyTag(
                  label: l.journeySaveProgress(kept),
                  glyph: JourneyGlyph.phone,
                  tone: JTone.warm,
                ),
              ),
            ],
            const JGap(JSpace.xl),
            ...gap,
            for (final m in LinkMethod.values) ...[
              _methodButton(l, m),
              const JGap(JSpace.sm),
            ],
          ],
        );
      case _Stage.email:
        final passkey = _method == LinkMethod.passkey;
        return JourneyPage(
          key: const ValueKey(_Stage.email),
          topBar: back,
          actions: [
            ContinueButton(
              label: l.journeySendLink,
              busy: _busy,
              onPressed: _send,
            ),
            if (passkey)
              JourneyButton(
                key: const Key('passkey-have'),
                label: l.journeyPasskeyHave,
                leading: JourneyGlyph.key,
                kind: JButtonKind.secondary,
                onPressed: _busy
                    ? null
                    : () {
                        _code.clear();
                        _run(_gateway.signInWithPasskey);
                      },
              ),
          ],
          children: [
            JourneyHeader(
              title: passkey ? l.journeyWithPasskey : l.journeyWithEmail,
              body: passkey ? l.journeyPasskeyNew : l.onboardingSaveWhy,
            ),
            const JGap(JSpace.xl),
            ...gap,
            JourneyField(
              key: const Key('link-email'),
              label: l.journeyEmailLabel,
              controller: _email,
              glyph: JourneyGlyph.mail,
              keyboardType: TextInputType.emailAddress,
              autofill: const [AutofillHints.email],
              error: _badEmail ? l.journeyEmailBad : null,
              onChanged: (_) {
                if (_badEmail) setState(() => _badEmail = false);
              },
              onSubmitted: (_) => _send(),
            ),
          ],
        );
      case _Stage.code:
        return JourneyPage(
          key: const ValueKey(_Stage.code),
          topBar: back,
          actions: [
            ContinueButton(
              label: l.journeyConfirm,
              busy: _busy,
              onPressed: _code.text.trim().isEmpty
                  ? null
                  : () => _run(() => _gateway.verifyEmailLink(_code.text)),
            ),
          ],
          children: [
            JourneyHeader(
              title: l.journeyLinkSent,
              body: l.journeyLinkSentBody(_email.text.trim()),
            ),
            const JGap(JSpace.xl),
            ...gap,
            JourneyField(
              key: const Key('link-code'),
              label: l.journeyCodeLabel,
              controller: _code,
              autofill: const [AutofillHints.oneTimeCode],
              onChanged: (_) => setState(() {}),
            ),
          ],
        );
      case _Stage.merging:
        return JourneyPage(
          centered: true,
          children: [
            Center(child: JourneyBusy(color: context.jc.brand)),
            const JGap(JSpace.lg),
            Semantics(
              liveRegion: true,
              child: Text(
                l.journeyMerging,
                textAlign: TextAlign.center,
                style: context.jt.h3,
              ),
            ),
          ],
        );
      case _Stage.mergeFailed:
        return JourneyPage(
          key: const Key('merge-failed'),
          centered: true,
          actions: [
            JourneyButton(
              key: const Key('merge-retry'),
              label: l.buttonTryAgain,
              onPressed: _merge,
            ),
            // The outbox delivers it later.
            JourneyButton(
              label: l.journeyGoOn,
              kind: JButtonKind.quiet,
              onPressed: _close,
            ),
          ],
          children: [
            const Guide(LingAiMascotPose.sad),
            const JGap(JSpace.xl),
            JourneyNotice(
              body: l.journeyMergeFail,
              tone: JTone.danger,
              glyph: JourneyGlyph.cloud,
            ),
          ],
        );
      case _Stage.addPasskey:
        return JourneyPage(
          centered: true,
          actions: [
            JourneyButton(
              key: const Key('passkey-add'),
              label: l.journeyAddPasskey,
              leading: JourneyGlyph.key,
              busy: _busy,
              onPressed: _addPasskey,
            ),
            JourneyButton(
              label: l.buttonSkipForNow,
              kind: JButtonKind.quiet,
              onPressed: _busy ? null : _close,
            ),
          ],
          children: [
            const Center(
              child: JourneyBadge(JourneyGlyph.key, size: JSpace.x8),
            ),
            const JGap(JSpace.xl),
            JourneyHeader(
              center: true,
              title: l.journeyPasskeyAdd,
              body: l.journeyPasskeyAddBody,
            ),
            const JGap(JSpace.xl),
            ...gap,
          ],
        );
    }
  }

  Widget _methodButton(AppLocalizations l, LinkMethod m) {
    final (label, glyph) = switch (m) {
      LinkMethod.passkey => (l.journeyWithPasskey, JourneyGlyph.key),
      LinkMethod.google => (l.journeyWithGoogle, JourneyGlyph.google),
      LinkMethod.apple => (l.journeyWithApple, JourneyGlyph.apple),
      LinkMethod.email => (l.journeyWithEmail, JourneyGlyph.mail),
    };
    final ok = _gateway.supports(m);
    final running = _busy && _method == m;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JourneyButton(
          key: Key('link-${m.name}'),
          label: label,
          leading: glyph,
          busy: running,
          kind: m == LinkMethod.passkey && ok
              ? JButtonKind.primary
              : JButtonKind.secondary,
          onPressed: ok && !_busy ? () => _choose(m) : null,
        ),
        if (!ok)
          Padding(
            padding: const EdgeInsets.only(top: JSpace.xs),
            child: Text(
              l.journeyNotHere,
              textAlign: TextAlign.center,
              style: context.jt.caption,
            ),
          ),
      ],
    );
  }
}
