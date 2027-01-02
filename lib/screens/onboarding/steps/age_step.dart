import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/age_band_service.dart';

/// P3-081: neutral birth year entry with no default and no hint of a cut-off.
class AgeStep extends ConsumerStatefulWidget {
  const AgeStep({super.key});
  @override
  ConsumerState<AgeStep> createState() => _AgeStepState();
}

class _AgeStepState extends ConsumerState<AgeStep> {
  final _year = TextEditingController();
  AgeInputError? _error;
  bool _busy = false;

  @override
  void dispose() {
    _year.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _busy = true);
    final check = await ref.journey.submitAge(_year.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = check.error;
    });
  }

  String? _message(AppLocalizations l) => switch (_error) {
    null => null,
    AgeInputError.empty => l.journeyAgeEmpty,
    AgeInputError.malformed => l.journeyAgeBad,
    AgeInputError.future => l.journeyAgeFuture,
    AgeInputError.tooEarly => l.journeyAgeEarly,
    AgeInputError.retryBlocked => l.journeyAgeLocked,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return StepPage(
      step: JourneyStep.age,
      actions: [ContinueButton(onPressed: _submit, busy: _busy)],
      children: [
        const CarriedGreeting(),
        JourneyHeader(title: l.onboardingAskBirthYear, body: l.journeyAgeBody),
        const JGap(JSpace.xxl),
        JourneyField(
          key: const Key('birth-year'),
          label: l.journeyAgeLabel,
          hint: l.journeyAgeHint,
          controller: _year,
          large: true,
          error: _message(l),
          keyboardType: TextInputType.number,
          formatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(4),
          ],
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onSubmitted: (_) => _submit(),
        ),
        const JGap(JSpace.lg),
        Row(
          children: [
            JourneyIcon(
              JourneyGlyph.shield,
              size: JSpace.icon,
              color: context.jc.muted,
            ),
            const JGap(JSpace.sm),
            Expanded(child: Text(l.journeyAgePrivate, style: context.jt.small)),
          ],
        ),
      ],
    );
  }
}
