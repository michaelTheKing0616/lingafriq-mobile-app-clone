import 'package:flutter/material.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_in_app.dart';
import 'package:lingafriq/services/journey_progress_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/navigation/stored_learner_language.dart';
import 'package:lingafriq/screens/curriculum/curriculum_screen_material3.dart';
import 'package:lingafriq/utils/curriculum_languages.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/animations/smooth_transitions.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Entry hub for the bundled A1–C2 authentic curriculum (14 languages).
/// Separate from the original API lessons map ([LearningPathScreen]).
class AuthenticCurriculumEntryScreen extends StatelessWidget {
  const AuthenticCurriculumEntryScreen({
    super.key,
    this.initialLanguage,
    this.initialLevel,
  });

  /// When opened from a language map, pre-select study language.
  final String? initialLanguage;
  final String? initialLevel;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final String? honestInitial = honestLearnerLanguage(initialLanguage);
    final langLabel = honestInitial != null
        ? CurriculumLanguages.displayName(honestInitial)
        : null;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? PanAfricanGradients.darkSurface : PanAfricanGradients.forest,
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.sm),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    Expanded(
                      child: Text(
                        'Bundled path',
                        style: PanAfricanTypography.headlineSmall(context).copyWith(
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(PanAfricanSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 72.w,
                          height: 72.w,
                          decoration: BoxDecoration(
                            gradient: PanAfricanGradients.sunset,
                            shape: BoxShape.circle,
                            boxShadow: PanAfricanShadows.md,
                          ),
                          child: Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 40.sp,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: PanAfricanSpacing.lg),
                      Text(
                        'Bundled lesson track',
                        style: PanAfricanTypography.headlineMedium(context),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: PanAfricanSpacing.sm),
                      Text(
                        langLabel != null
                            ? 'Bundled lessons for $langLabel are not native-speaker verified yet. Opening the track shows what is actually available.'
                            : 'This bundled track is separate from the Lessons map. Content stays hidden until native-speaker review is recorded.',
                        style: PanAfricanTypography.bodyMedium(context),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: PanAfricanSpacing.lg),
                      PanAfricanCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _FeatureRow(
                              icon: Icons.menu_book_outlined,
                              title: 'Original Lessons',
                              subtitle: 'Stays on the map under “Lessons” — your existing learning path from the server.',
                            ),
                            Divider(height: PanAfricanSpacing.lg),
                            const _FeatureRow(
                              icon: Icons.lightbulb_outline_rounded,
                              title: 'Bundled track (this)',
                              subtitle: 'Unverified bundled lessons stay in a coming-soon state. This screen does not claim authentic media.',
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: PanAfricanSpacing.lg),
                      PathRetakeCard(language: honestInitial),
                      SizedBox(height: PanAfricanSpacing.xl),
                      FilledButton.icon(
                        onPressed: () async {
                          HapticFeedback.mediumImpact();
                          // A validated retake moves the path position.
                          final placed = await readPathLevel(honestInitial);
                          if (!context.mounted) return;
                          Navigator.push(
                            context,
                            SmoothPageRoute(
                              child: CurriculumScreenMaterial3(
                                initialLanguage: honestInitial,
                                initialLevel: placed ?? initialLevel,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(
                          langLabel != null ? 'Open $langLabel track' : 'Open bundled track',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: ModernGriotColors.primary,
                          minimumSize: Size(double.infinity, 52.h),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: ModernGriotColors.primary, size: 28.sp),
        SizedBox(width: PanAfricanSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: PanAfricanTypography.titleSmall(context)),
              SizedBox(height: 4.h),
              Text(subtitle, style: PanAfricanTypography.bodySmall(context)),
            ],
          ),
        ),
      ],
    );
  }
}
