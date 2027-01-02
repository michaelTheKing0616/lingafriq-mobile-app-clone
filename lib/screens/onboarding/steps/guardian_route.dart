import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/guardian_flow_service.dart';

/// P3-082: holds a child learner until a guardian consents.
class GuardianRoute extends ConsumerStatefulWidget {
  const GuardianRoute({super.key});
  @override
  ConsumerState<GuardianRoute> createState() => _GuardianRouteState();
}

class _GuardianRouteState extends ConsumerState<GuardianRoute> {
  final _contact = TextEditingController();
  late GuardianStatus _status = _service.current;
  bool _busy = false;

  GuardianFlowService get _service => ref.read(guardianFlowServiceProvider);

  @override
  void initState() {
    super.initState();
    if (_status != GuardianStatus.unavailable) _run(_service.refresh);
  }

  @override
  void dispose() {
    _contact.dispose();
    super.dispose();
  }

  Future<void> _run(Future<GuardianStatus> Function() call) async {
    _busy = true;
    if (mounted) setState(() {});
    final next = await call();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = next;
    });
    if (next == GuardianStatus.consented) {
      ref.journey.advance(JourneyStep.guardian);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final asking =
        _status == GuardianStatus.needsContact ||
        _status == GuardianStatus.invalidContact ||
        _status == GuardianStatus.failed;
    return StepPage(
      step: JourneyStep.guardian,
      centered: _status == GuardianStatus.unavailable,
      actions: [
        if (asking)
          ContinueButton(
            label: l.journeyGuardSend,
            busy: _busy,
            onPressed: () => _run(() => _service.request(_contact.text)),
          ),
        if (_status == GuardianStatus.pending)
          ContinueButton(
            label: l.journeyGuardCheck,
            busy: _busy,
            onPressed: () => _run(_service.refresh),
          ),
      ],
      children: [
        const Guide(LingAiMascotPose.welcome),
        const JGap(JSpace.xl),
        JourneyHeader(
          title: l.journeyGuardTitle,
          body: l.journeyGuardBody,
          center: true,
        ),
        const JGap(JSpace.xl),
        switch (_status) {
          GuardianStatus.unavailable => JourneyNotice(
            key: const Key('guardian-unavailable'),
            title: l.journeyGuardOff,
            body: l.journeyGuardOffBody,
            glyph: JourneyGlyph.shield,
          ),
          GuardianStatus.pending || GuardianStatus.consented => JourneyNotice(
            title: l.journeyGuardWait,
            body: l.journeyGuardWaitBody,
            glyph: JourneyGlyph.mail,
          ),
          _ => Column(
            children: [
              if (_status == GuardianStatus.failed) ...[
                JourneyNotice(body: l.journeyGuardFail, tone: JTone.danger),
                const JGap(JSpace.lg),
              ],
              JourneyField(
                label: l.journeyGuardLabel,
                controller: _contact,
                glyph: JourneyGlyph.mail,
                keyboardType: TextInputType.emailAddress,
                error: _status == GuardianStatus.invalidContact
                    ? l.journeyGuardBad
                    : null,
              ),
            ],
          ),
        },
      ],
    );
  }
}
