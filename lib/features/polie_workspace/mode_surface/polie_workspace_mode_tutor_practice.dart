import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_layout.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_ui_helpers.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';

Widget buildPolieTutorPracticePanel(
  PolieModeSurfaceArgs a,
  PolieModeSurfaceLayout layout,
) {
  final cs = Theme.of(a.context).colorScheme;
  final fb = a.tutorFeedback;
  final verdictLower = (fb?.verdict ?? '').toLowerCase();
  final verdictLabel = switch (verdictLower) {
    'correct' => 'Correct',
    'close' => 'Almost there',
    'incorrect' => 'Try again',
    _ => fb?.verdict ?? '',
  };
  final mascotPose = verdictLower == 'correct'
      ? LingAiMascotPose.thumbsUp
      : (verdictLower == 'close'
            ? LingAiMascotPose.idle
            : LingAiMascotPose.sad);
  final bannerBg = verdictLower == 'correct'
      ? LingAiPalette.tintGold(a.context)
      : (verdictLower == 'close'
            ? LingAiPalette.tintWarm(a.context)
            : LingAiPalette.tintRed(a.context));
  final bannerBorder = verdictLower == 'correct'
      ? LingAiPalette.gold
      : (verdictLower == 'close'
            ? LingAiPalette.orange
            : LingAiPalette.borderRed(a.context));
  final verdictBadgeBg = verdictLower == 'correct'
      ? LingAiPalette.gold
      : (verdictLower == 'close' ? LingAiPalette.orange : cs.primary);
  final verdictBadgeFg =
      verdictLower == 'incorrect' ? cs.onPrimary : LingAiPalette.ink;

  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: LingAiPalette.cardBg(a.context),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: LingAiPalette.hairline(a.context)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LingAiMicroLabel('Practice', icon: Icons.edit_outlined),
        const SizedBox(height: 8),
        Text(
          a.tutorLesson?.practiceQuestion ??
              'How would you apply this concept?',
          style: TextStyle(
            fontFamily: LingAfriqFonts.display,
            color: cs.onSurface,
            fontWeight: FontWeight.w800,
            fontSize: 19,
            height: 1.25,
          ),
        ),
        if ((a.tutorLesson?.practiceHint ?? '').trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            'Hint: ${a.tutorLesson!.practiceHint}',
            style: LingAfriqFonts.roleStyle(
              color: LingAiPalette.secondaryInk(a.context),
              fontSize: 13.5,
            ),
          ),
        ],
        const SizedBox(height: 14),
        TextField(
          controller: a.tutorInput,
          minLines: 2,
          maxLines: 4,
          style: lingAiTargetStyle(
            color: cs.onSurface,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          decoration: polieInputDecoration(
            a.theme,
            'Type your answer here…',
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            if (a.onToggleTutorVoiceInput != null) ...[
              Semantics(
                button: true,
                label: a.tutorVoiceListening
                    ? 'Stop voice input'
                    : 'Speak your answer',
                child: IconButton.filled(
                  style: IconButton.styleFrom(
                    minimumSize: const Size(46, 46),
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                  ),
                  tooltip: a.tutorVoiceListening
                      ? 'Tap to stop recording'
                      : 'Speak answer',
                  onPressed: a.isBusy ? null : a.onToggleTutorVoiceInput,
                  icon: Icon(
                    a.tutorVoiceListening
                        ? Icons.mic_rounded
                        : Icons.mic_none_rounded,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(23),
                  ),
                ),
                onPressed: a.isBusy || a.tutorLesson == null
                    ? null
                    : a.onCheckTutorAnswer,
                child: Text(
                  a.isBusy ? 'Checking…' : 'Check answer',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 46),
                side: BorderSide(color: LingAiPalette.hairline(a.context)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(23),
                ),
              ),
              onPressed: () => a.tutorFlipped.value = false,
              child: const Text('Back'),
            ),
          ],
        ),
        if (fb != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: bannerBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: bannerBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    LingAiMascot(pose: mascotPose, size: 46, decorative: true),
                    const SizedBox(width: 10),
                    LingAiPillBadge(
                      label: verdictLabel,
                      backgroundColor: verdictBadgeBg,
                      foregroundColor: verdictBadgeFg,
                    ),
                  ],
                ),
                if (fb.encouragement.trim().isNotEmpty &&
                    fb.encouragement != '-') ...[
                  const SizedBox(height: 10),
                  Text(
                    fb.encouragement,
                    style: LingAfriqFonts.roleStyle(
                      color: cs.onSurface,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
                if (fb.correction.trim().isNotEmpty &&
                    fb.correction != '-') ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: LingAiPalette.cardBg(a.context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: LingAiPalette.hairline(a.context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LingAiMicroLabel('Suggested', color: cs.primary),
                        const SizedBox(height: 4),
                        Text(
                          fb.correction,
                          style: lingAiTargetStyle(
                            color: cs.onSurface,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (fb.why.trim().isNotEmpty && fb.why != '-') ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    decoration: BoxDecoration(
                      color: LingAiPalette.cardBg(a.context),
                      borderRadius: BorderRadius.circular(12),
                      border: const Border(
                        left: BorderSide(color: LingAiPalette.orange, width: 4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const LingAiMicroLabel(
                          'Why',
                          icon: Icons.lightbulb_outline_rounded,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          fb.why,
                          style: LingAfriqFonts.roleStyle(
                            color: cs.onSurface,
                            fontSize: 14,
                            height: 1.42,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (fb.nextStep.trim().isNotEmpty && fb.nextStep != '-') ...[
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.arrow_forward_rounded, size: 16, color: cs.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Next step: ${fb.nextStep}',
                          style: LingAfriqFonts.roleStyle(
                            color: cs.onSurface,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
