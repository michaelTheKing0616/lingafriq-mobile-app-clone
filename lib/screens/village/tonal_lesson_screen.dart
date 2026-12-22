import 'package:flutter/material.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';
import 'package:lingafriq/widgets/griot/griot_widgets.dart';

/// Tonal lesson route. Reviewed story content is not bundled, so the screen
/// stays usable with an honest empty state and a link to Tone & Rhythm.
class TonalLessonScreen extends StatelessWidget {
  const TonalLessonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final cs = Theme.of(context).colorScheme;
    return GriotScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: Icon(Icons.arrow_back_rounded, color: cs.onSurface),
                ),
              ),
              const Spacer(),
              Text(
                l10n.shellToneRhythm,
                style: ModernGriotTypography.headlineLarge(context: context),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.shellNativeContentReview,
                style: ModernGriotTypography.bodyMedium(context: context),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.commonStateUnavailable,
                style: ModernGriotTypography.bodySmall(context: context),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GriotGradientButton(
                label: l10n.shellToneRhythm,
                icon: Icons.graphic_eq_rounded,
                onPressed: () {
                  Navigator.of(context).pushNamed('tone-rhythm-trainer');
                },
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
