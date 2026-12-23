import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/providers/navigation_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/performance/optimized_list_view.dart';
import 'package:lingafriq/widgets/adaptive_progress_indicator.dart';
import 'package:lingafriq/widgets/error_widet.dart';
import 'package:lingafriq/widgets/pan_african_app_bar.dart';
import 'package:lingafriq/navigation/learning_experience_navigation.dart';
import 'package:lingafriq/screens/tabs_view/home/language_detail_screen.dart';
import 'package:lingafriq/utils/curriculum_languages.dart';
import 'package:lingafriq/screens/tabs_view/home/home_tab_material3.dart' show languagesProvider;
import 'package:lingafriq/providers/tab_scaffold_provider.dart';
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Beautiful Material 3 Courses Tab with Pan-African Design
class CoursesTabMaterial3 extends HookConsumerWidget {
  const CoursesTabMaterial3({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languagesAsync = ref.watch(languagesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = ref.watch(userProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? PanAfricanGradients.darkSurface
              : PanAfricanGradients.forest,
        ),
        child: ResponsiveSafeArea(
          child: Column(
            children: [
              // Header with Pan-African App Bar
              PanAfricanAppBar(
                title: l10nOf(context).shellYourCourses9648,
                subtitle: user != null ? l10nOf(context).shellHiValue(user.fullName) : null,
                showBackButton: false,
                actions: [
                  Semantics(
                    label: l10nOf(context).shellOpenMenu,
                    button: true,
                    child: IconButton(
                    icon: const Icon(Icons.menu_rounded),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      ref.read(scaffoldKeyProvider).currentState?.openDrawer();
                    },
                    tooltip: l10nOf(context).shellMenu,
                  ),
                  ),
                ],
              ),

              // Content
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? PanAfricanColors.surfaceDark
                        : PanAfricanColors.surfaceLight,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(PanAfricanRadius.xl),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          PanAfricanSpacing.md,
                          PanAfricanSpacing.lg,
                          PanAfricanSpacing.md,
                          PanAfricanSpacing.sm,
                        ),
                        child: Semantics(
                          header: true,
                          child: Text(
                          l10nOf(context).shellYourProgress,
                          style: PanAfricanTypography.headlineMedium(context),
                        ),
                        ),
                      ),
                      Expanded(
                        child: languagesAsync.when(
                          data: (languages) {
                            final progressLanguages = languages.results
                                .where((e) => e.total_score > 0)
                                .toList();

                            // When no progress yet, show all languages so user can start (Kiswahili, Pidgin, IsiZulu, Igbo, Yoruba, Hausa, etc.)
                            final displayLanguages = progressLanguages.isEmpty
                                ? languages.results
                                : progressLanguages;

                            if (displayLanguages.isEmpty) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.language_outlined,
                                      size: 64.sp,
                                      color: PanAfricanColors.neutralMedium,
                                    ),
                                    SizedBox(height: PanAfricanSpacing.md),
                                    Text(
                                      l10nOf(context).shellNoLanguagesAvailable,
                                      style: PanAfricanTypography.titleMedium(context),
                                    ),
                                  ],
                                ),
                              );
                            }

                            return RefreshIndicator(
                              onRefresh: () async {
                                HapticFeedback.mediumImpact();
                                ref.invalidate(languagesProvider);
                              },
                              color: ModernGriotColors.primary,
                              child: OptimizedListView.builder(
                                padding: EdgeInsets.symmetric(
                                  horizontal: PanAfricanSpacing.md,
                                ),
                                itemCount: displayLanguages.length,
                                itemBuilder: (context, index) {
                                  final language = displayLanguages[index];
                                  return _ProgressCard(
                                    language: language,
                                    isDark: isDark,
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      ref.read(navigationProvider).navigateTo(
                                        LanguageDetailScreen(language: language),
                                      );
                                    },
                                    onAuthenticPath: () {
                                      LearningExperienceNavigation.openAuthenticPath(
                                        context,
                                        initialLanguage:
                                            CurriculumLanguages.keyForApiLanguage(
                                          language,
                                        ),
                                      );
                                    },
                                  )
                                      .animate(delay: (index * 50).ms)
                                      .fadeIn(duration: 300.ms)
                                      .slideX(begin: 0.1, duration: 300.ms);
                                },
                              ),
                            );
                          },
                          error: (e, s) {
                            return Center(
                              child: StreamErrorWidget(
                                error: e,
                                onTryAgain: () {
                                  ref.invalidate(languagesProvider);
                                },
                              ),
                            );
                          },
                          loading: () => AdaptiveProgressIndicator(
                            message: l10nOf(context).shellLoadingCourses7098,
                          ),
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

class _ProgressCard extends StatelessWidget {
  final Language language;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onAuthenticPath;

  const _ProgressCard({
    required this.language,
    required this.isDark,
    required this.onTap,
    required this.onAuthenticPath,
  });

  @override
  Widget build(BuildContext context) {
    final progress = language.total_count == 0
        ? 0.0
        : (language.completed / language.total_count).clamp(0.0, 1.0);

    return Container(
      margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
      decoration: BoxDecoration(
        color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        borderRadius: PanAfricanRadius.lgBR,
        boxShadow: PanAfricanShadows.sm,
      ),
      child: Material(
        color: Colors.transparent,
        child: Semantics(
          label: l10nOf(context).shellValueValue2CompleteTapToOpen(language.name, '${(progress * 100).toInt()}'),
          child: InkWell(
            onTap: onTap,
            borderRadius: PanAfricanRadius.lgBR,
            child: Padding(
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Language Image
                      Semantics(
                        excludeSemantics: true,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(PanAfricanRadius.md),
                          child: CachedNetworkImage(
                      imageUrl: language.background ?? '',
                      width: 60.w,
                      height: 60.w,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        width: 60.w,
                        height: 60.w,
                        color: PanAfricanColors.neutralLight,
                        child: const Icon(
                          Icons.language,
                          color: PanAfricanColors.neutralMedium,
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        width: 60.w,
                        height: 60.w,
                        color: PanAfricanColors.neutralLight,
                        child: const Icon(
                          Icons.language,
                          color: PanAfricanColors.neutralMedium,
                        ),
                      ),
                    ),
                        ),
                      ),
                  SizedBox(width: PanAfricanSpacing.md),
                  // Language Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          language.name,
                          style: PanAfricanTypography.titleMedium(context),
                        ),
                        SizedBox(height: PanAfricanSpacing.xs),
                        Text(
                          l10nOf(context).shellLessonsCompletedValuePointsValue2('${language.completed}', '${language.total_score}'),
                          style: PanAfricanTypography.bodySmall(context).copyWith(
                            color: PanAfricanColors.neutralMedium,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Semantics(
                    excludeSemantics: true,
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      color: PanAfricanColors.neutralMedium,
                    ),
                  ),
                ],
              ),
              SizedBox(height: PanAfricanSpacing.sm),
              // Progress Bar
              Semantics(
                label: l10nOf(context).shellProgressValue('${(progress * 100).toInt()}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10nOf(context).shellProgress,
                          style: PanAfricanTypography.labelMedium(context).copyWith(
                            color: PanAfricanColors.neutralMedium,
                          ),
                        ),
                        Text(
                          l10nOf(context).shellValue('${(progress * 100).toInt()}'),
                          style: PanAfricanTypography.labelMedium(context).copyWith(
                            color: ModernGriotColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: PanAfricanSpacing.xs),
                    ClipRRect(
                      borderRadius: PanAfricanRadius.roundBR,
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: PanAfricanColors.neutralLight,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          ModernGriotColors.primary,
                        ),
                        minHeight: 8.h,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: PanAfricanSpacing.sm),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onAuthenticPath,
                  icon: Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 18.sp,
                    color: context.panSecondary,
                  ),
                  label: Text(
                    l10nOf(context).shellAuthenticPathA1C1,
                    style: PanAfricanTypography.labelLarge(context).copyWith(
                      color: context.panSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    ),
    );
  }
}

