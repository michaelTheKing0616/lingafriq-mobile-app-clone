import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/widgets/loading/loading_overlay.dart';
import 'package:lingafriq/services/placement_test_service.dart';
import 'package:lingafriq/utils/error_handler.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/providers/dio_provider.dart' show client;
import 'package:lingafriq/models/placement_question.dart';
import 'package:lingafriq/utils/text_sanitizer.dart';
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/l10n/l10n_of.dart';

/// Polie-Powered Placement Test Screen
class PlacementTestScreen extends HookConsumerWidget {
  final String language;

  const PlacementTestScreen({super.key, required this.language});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final test = useState<Map<String, dynamic>?>(null);
    final currentQuestionIndex = useState(0);
    final answers = useState<Map<int, String>>({});
    final isLoading = useState(false);
    final isGenerating = useState(true);
    final result = useState<Map<String, dynamic>?>(null);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Helpers for placement result (used in submitTest). The previously removed
    // _getStrengths / _getWeaknesses / _getRecommendations duplicates are not needed:
    // they were defined after submitTest and caused "referenced before declared".
    // These declarations above submitTest fix that.
    List<String> getStrengths(PlacementResult r) {
      if (r.provisional || r.level == 'unsure') {
        return [l10nOf(context).onboardingAPreciseLevelNeedsMoreCalibrated];
      }
      if (r.score >= 70) {
        return [
          l10nOf(context).onboardingStrongVocabularyFoundation,
          l10nOf(context).onboardingGoodUnderstandingOfBasicGrammar,
        ];
      }
      if (r.score >= 50) return [l10nOf(context).onboardingBasicVocabularyKnowledge];
      return [l10nOf(context).onboardingWillingnessToLearn];
    }

    List<String> getWeaknesses(PlacementResult r) {
      if (r.provisional || r.level == 'unsure') return [];
      if (r.score < 50) {
        return [l10nOf(context).onboardingNeedToBuildVocabulary, l10nOf(context).onboardingGrammarFundamentalsNeeded];
      }
      if (r.score < 70) return [l10nOf(context).onboardingSomeGrammarConceptsNeedReview];
      return [];
    }

    List<String> getRecommendations(PlacementResult r) {
      final level = r.level;
      if (r.provisional || level == 'unsure') {
        return [
          l10nOf(context).onboardingStartWithTheFirstLessonsA,
        ];
      }
      if (level == 'A1' || level == 'A2') {
        return [
          l10nOf(context).onboardingStartWithBeginnerLessons,
          l10nOf(context).onboardingFocusOnVocabularyBuilding,
          l10nOf(context).onboardingPracticePronunciationDaily,
        ];
      }
      if (level == 'B1' || level == 'B2') {
        return [
          l10nOf(context).onboardingContinueWithIntermediateContent,
          l10nOf(context).onboardingPracticeConversationSkills,
          l10nOf(context).onboardingExpandVocabularyInSpecificTopics,
        ];
      }
      return [
        l10nOf(context).onboardingAdvancedLessonsRecommended,
        l10nOf(context).onboardingFocusOnFluencyAndNuance,
        l10nOf(context).onboardingEngageWithNativeContent,
      ];
    }

    Future<void> generateTest() async {
      isGenerating.value = true;
      try {
        // Try to fetch from backend first, fallback to local if it fails
        List<PlacementQuestion> questions;
        try {
          final dio = ref.read(client);
          final response = await dio.get(
            ApiContract.url(ApiContract.onboarding.placementTestGenerate),
            queryParameters: {'language': language},
          );

          if (response.statusCode == 200 && response.data != null) {
            final root = response.data;
            final payload = root is Map ? (root['data'] ?? root) : root;
            final questionsList = payload is Map
                ? ((payload['questions'] as List?) ?? [])
                : const [];

            // Convert backend format to PlacementQuestion objects
            final parsed = <PlacementQuestion>[];
            for (final q in questionsList) {
              if (q is! Map) continue;
              final qMap = q.cast<String, dynamic>();
              final optsRaw = qMap['options'];
              final options = (optsRaw is List)
                  ? optsRaw.map((e) => e.toString()).toList()
                  : const <String>[];
              final prompt = TextSanitizer.sanitize(
                (qMap['prompt'] ?? '').toString(),
              );
              final correct = qMap['correctIndex'];
              final correctIndex = (correct is int)
                  ? correct
                  : int.tryParse(correct?.toString() ?? '') ?? 0;
              if (prompt.trim().isEmpty) continue;
              final sanitizedOptions = options
                  .map((o) => TextSanitizer.sanitize(o))
                  .toList();
              if (sanitizedOptions.length < 2) continue;
              if (correctIndex < 0 || correctIndex >= options.length) continue;
              parsed.add(
                PlacementQuestion(
                  id: (qMap['id'] ?? '').toString(),
                  languageCode: (qMap['languageCode'] ?? language).toString(),
                  level: (qMap['level'] ?? 'A1').toString(),
                  skill: (qMap['skill'] ?? 'vocab').toString(),
                  prompt: prompt,
                  options: sanitizedOptions,
                  correctIndex: correctIndex,
                ),
              );
            }

            // Accept whatever the backend can provide, as long as it's non-empty.
            // We'll pad to a minimum question count below to avoid tiny “tests”.
            if (parsed.isEmpty) {
              throw Exception('Backend returned no valid placement questions');
            }

            questions = parsed;

            logger.info(
              'Placement test generated from backend',
              context: {
                'language': language,
                'questionCount': questions.length,
              },
            );
          } else {
            throw Exception('Invalid response from backend');
          }
        } catch (backendError) {
          // Fallback to local service if backend fails
          logger.warn(
            'Backend placement test generation failed, using local service',
            error: backendError,
          );
          questions = await PlacementTestService.loadQuestionsForLanguage(
            ref,
            language,
          );
        }

        if (questions.isEmpty) {
          throw Exception('No questions available for $language');
        }

        // Hard guarantee: never show a 1-question “test”.
        // If we somehow have too few questions, pad from the static bank for this language.
        const minQuestions = 8;
        if (questions.length < minQuestions) {
          final fallback = PlacementTestService.questionsForLanguage(language);
          final existingIds = questions.map((q) => q.id).toSet();
          for (final q in fallback) {
            if (questions.length >= minQuestions) break;
            if (existingIds.contains(q.id)) continue;
            questions.add(q);
          }
        }

        // Convert to the format expected by the UI
        test.value = {
          'test_id': '${DateTime.now().millisecondsSinceEpoch}',
          'language': language,
          'questions': questions
              .map(
                (q) => {
                  'id': q.id,
                  'question': TextSanitizer.sanitize(q.prompt),
                  'type': 'multiple_choice',
                  'options': q.options
                      .map((o) => TextSanitizer.sanitize(o))
                      .toList(),
                  'correct_index': q.correctIndex,
                },
              )
              .toList(),
        };
        isGenerating.value = false;
      } catch (e) {
        isGenerating.value = false;
        // Don't show error dialog - let the UI handle it by showing the failure screen
        logger.error('Failed to generate placement test', error: e);
        // test.value remains null, which will trigger the failure screen
      }
    }

    Future<void> submitTest() async {
      final questionsLength = (test.value?['questions'] as List?)?.length ?? 0;
      if (answers.value.length < questionsLength) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10nOf(context).onboardingPleaseAnswerAllQuestions)),
        );
        return;
      }

      isLoading.value = true;
      try {
        // Convert questions to PlacementQuestion objects for evaluation
        final questions = (test.value?['questions'] as List).map((q) {
          final qMap = q as Map<String, dynamic>;
          return PlacementQuestion(
            id: qMap['id'] ?? '',
            languageCode: language,
            level: 'A1', // Default level
            skill: 'vocab', // Default skill
            prompt: TextSanitizer.sanitize((qMap['question'] ?? '').toString()),
            options: (qMap['options'] as List)
                .map((e) => TextSanitizer.sanitize(e.toString()))
                .toList(),
            correctIndex: qMap['correct_index'] ?? 0,
          );
        }).toList();

        // Get selected indices from answers
        final selectedIndices = <int?>[];
        for (var i = 0; i < questions.length; i++) {
          final answer = answers.value[i];
          if (answer != null) {
            final index = questions[i].options.indexWhere(
              (opt) => opt == answer,
            );
            selectedIndices.add(index >= 0 ? index : null);
          } else {
            selectedIndices.add(null);
          }
        }

        // Evaluate locally
        final placementResult = PlacementTestService.evaluate(
          languageCode: language,
          questions: questions,
          selectedIndices: selectedIndices,
        );

        // Persist a structured score only. Raw option strings are dropped
        // after scoring so placement answers are not kept as free text.
        result.value = {
          'cefr_level': placementResult.level,
          'score': placementResult.score,
          'total_questions': placementResult.totalQuestions,
          'correct': placementResult.correct,
          'provisional': placementResult.provisional,
          if (placementResult.ability != null)
            'ability': placementResult.ability,
          if (placementResult.intervalLow != null)
            'interval_low': placementResult.intervalLow,
          if (placementResult.intervalHigh != null)
            'interval_high': placementResult.intervalHigh,
          'strengths': getStrengths(placementResult),
          'weaknesses': getWeaknesses(placementResult),
          'recommendations': getRecommendations(placementResult),
        };
        answers.value = {};

        // Try to sync results to backend (non-blocking)
        try {
          await ApiService.post(
            '/onboarding/placement-test',
            data: {'placement_test_results': result.value},
          ).timeout(
            const Duration(seconds: 5),
            onTimeout: () => throw TimeoutException('Backend sync timeout'),
          );
        } catch (e) {
          // Log but continue - results are saved locally
          logger.warn(
            'Failed to sync placement test results to backend',
            error: e,
          );
        }
      } catch (e) {
        if (context.mounted) ErrorHandler.showError(context, e);
      } finally {
        isLoading.value = false;
      }
    }

    useEffect(() {
      generateTest();
      return null;
    }, []);

    if (isGenerating.value) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              SizedBox(height: PanAfricanSpacing.lg),
              Text(
                l10nOf(context).onboardingGeneratingYourPlacementTest,
                style: PanAfricanTypography.bodyLarge(context),
              ),
            ],
          ),
        ),
      );
    }

    if (result.value != null) {
      return _buildResultsScreen(context, result.value!, isDark);
    }

    if (test.value == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10nOf(context).onboardingPlacementTest),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: isDark
                ? PanAfricanGradients.darkSurface
                : const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      PanAfricanColors.surfaceLight,
                      PanAfricanColors.surfaceContainerLight,
                    ],
                  ),
          ),
          child: ResponsiveSafeArea(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(PanAfricanSpacing.xl),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.wifi_off,
                      size: 64.sp,
                      color: context.panWarning,
                    ),
                    SizedBox(height: PanAfricanSpacing.xl),
                    Text(
                      l10nOf(context).onboardingUnableToGeneratePlacementTest,
                      style: PanAfricanTypography.headlineSmall(context),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: PanAfricanSpacing.md),
                    Text(
                      l10nOf(context).onboardingWeCouldnTConnectToThe,
                      style: PanAfricanTypography.bodyMedium(context),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: PanAfricanSpacing.xl),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: PanAfricanColors.primary,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                        minimumSize: Size(double.infinity, 50.h),
                      ),
                      child: Text(l10nOf(context).onboardingContinueWithoutTest),
                    ),
                    SizedBox(height: PanAfricanSpacing.md),
                    OutlinedButton(
                      onPressed: () {
                        isGenerating.value = true;
                        generateTest();
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size(double.infinity, 50.h),
                      ),
                      child: Text(l10nOf(context).onboardingTryAgain),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final questions = test.value!['questions'] as List;
    final currentQuestion =
        questions[currentQuestionIndex.value] as Map<String, dynamic>;
    final isLoadingOverlay = useState(false);

    return LoadingOverlay(
      isLoading: isLoadingOverlay.value,
      message: l10nOf(context).onboardingLoadingTest,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10nOf(context).onboardingPlacementTest),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: isDark
                ? PanAfricanGradients.darkSurface
                : const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      PanAfricanColors.surfaceLight,
                      PanAfricanColors.surfaceContainerLight,
                    ],
                  ),
          ),
          child: ResponsiveSafeArea(
            child: Column(
              children: [
                // Progress
                Semantics(
                  label:
                      l10nOf(context).onboardingQuestionValueOfValue2('${currentQuestionIndex.value + 1}', '${questions.length}'),
                  value:
                      l10nOf(context).onboardingValueOfValue2('${currentQuestionIndex.value + 1}', '${questions.length}'),
                  child: Container(
                    padding: EdgeInsets.all(PanAfricanSpacing.md),
                    child: Semantics(
                      label:
                          l10nOf(context).onboardingProgressQuestionValueOfValue2('${currentQuestionIndex.value + 1}', '${questions.length}'),
                      value:
                          l10nOf(context).onboardingValueOfValue2('${currentQuestionIndex.value + 1}', '${questions.length}'),
                      child: LinearProgressIndicator(
                        value:
                            (currentQuestionIndex.value + 1) / questions.length,
                        backgroundColor: PanAfricanColors.neutralLight,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          PanAfricanColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: PanAfricanSpacing.sm),
                Text(
                  l10nOf(context).onboardingQuestionValueOfValue2('${currentQuestionIndex.value + 1}', '${questions.length}'),
                  style: PanAfricanTypography.labelMedium(context),
                ),

                // Question
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(PanAfricanSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentQuestion['question'] ?? '',
                          style: PanAfricanTypography.headlineSmall(context),
                        ),
                        SizedBox(height: PanAfricanSpacing.lg),

                        // Answer Options
                        if (currentQuestion['type'] == 'multiple_choice' &&
                            currentQuestion['options'] != null)
                          ...(currentQuestion['options'] as List)
                              .asMap()
                              .entries
                              .map((entry) {
                                final option = entry.value;
                                final isSelected =
                                    answers.value[currentQuestionIndex.value] ==
                                    option;

                                return Semantics(
                                  label:
                                      l10nOf(context).onboardingAnswerOptionOptionValue(option.toString(), isSelected ? l10nOf(context).onboardingSelectedd7a1 : ""),
                                  button: true,
                                  selected: isSelected,
                                  child: Card(
                                    margin: EdgeInsets.only(
                                      bottom: PanAfricanSpacing.sm,
                                    ),
                                    color: isSelected
                                        ? PanAfricanColors.primary
                                        : (isDark
                                              ? PanAfricanColors.cardDark
                                              : PanAfricanColors.cardLight),
                                    child: ListTile(
                                      title: Text(
                                        option,
                                        style:
                                            PanAfricanTypography.bodyMedium(
                                              context,
                                            ).copyWith(
                                              color: isSelected
                                                  ? Theme.of(
                                                      context,
                                                    ).colorScheme.onPrimary
                                                  : null,
                                            ),
                                      ),
                                      trailing: isSelected
                                          ? Icon(
                                              Icons.check_circle,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.onPrimary,
                                              semanticLabel: l10nOf(context).onboardingSelected,
                                            )
                                          : null,
                                      onTap: () {
                                        answers.value = {
                                          ...answers.value,
                                          currentQuestionIndex.value: option,
                                        };
                                        HapticFeedback.mediumImpact();
                                      },
                                    ),
                                  ),
                                );
                              }),

                        // Text Input for other question types
                        if (currentQuestion['type'] != 'multiple_choice')
                          TextField(
                            decoration: InputDecoration(
                              labelText: l10nOf(context).onboardingYourAnswer,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  PanAfricanRadius.md,
                                ),
                              ),
                              filled: true,
                              fillColor: isDark
                                  ? PanAfricanColors.surfaceContainerDark
                                  : PanAfricanColors.surfaceContainerLight,
                            ),
                            onChanged: (value) {
                              answers.value = {
                                ...answers.value,
                                currentQuestionIndex.value: value,
                              };
                            },
                          ),
                      ],
                    ),
                  ),
                ),

                // Navigation Buttons
                Container(
                  padding: EdgeInsets.all(PanAfricanSpacing.lg),
                  child: Row(
                    children: [
                      if (currentQuestionIndex.value > 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              currentQuestionIndex.value--;
                              HapticFeedback.lightImpact();
                            },
                            child: Text(l10nOf(context).onboardingPrevious),
                          ),
                        ),
                      if (currentQuestionIndex.value > 0)
                        SizedBox(width: PanAfricanSpacing.md),
                      Expanded(
                        child: ElevatedButton(
                          onPressed:
                              currentQuestionIndex.value < questions.length - 1
                              ? () {
                                  currentQuestionIndex.value++;
                                  HapticFeedback.mediumImpact();
                                }
                              : (isLoading.value ? null : submitTest),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: PanAfricanColors.primary,
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.onPrimary,
                            padding: EdgeInsets.symmetric(
                              vertical: PanAfricanSpacing.md,
                            ),
                          ),
                          child: isLoading.value
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.h,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  currentQuestionIndex.value <
                                          questions.length - 1
                                      ? 'Next'
                                      : 'Submit',
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ), // closes Column
          ), // closes SafeArea
        ), // closes Container body
      ), // closes Scaffold
    ); // closes LoadingOverlay
  }

  Widget _buildResultsScreen(
    BuildContext context,
    Map<String, dynamic> result,
    bool isDark,
  ) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: PanAfricanGradients.celebration,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(PanAfricanSpacing.xl),
            child: Column(
              children: [
                Text(
                  l10nOf(context).onboardingPlacementTestComplete,
                  style: PanAfricanTypography.displayMedium(
                    context,
                  ).copyWith(color: Theme.of(context).colorScheme.onPrimary),
                ),
                SizedBox(height: PanAfricanSpacing.xl),
                Container(
                  padding: EdgeInsets.all(PanAfricanSpacing.xl),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    (result['cefr_level'] ?? 'unsure').toString(),
                    style: PanAfricanTypography.displayLarge(
                      context,
                    ).copyWith(color: PanAfricanColors.primary),
                  ),
                ),
                SizedBox(height: PanAfricanSpacing.xl),
                Text(
                  (result['cefr_level'] ?? 'unsure').toString() == 'unsure'
                      ? l10nOf(context).onboardingLevelNotPreciseYet
                      : l10nOf(context).onboardingYourProficiencyLevel,
                  style: PanAfricanTypography.titleLarge(
                    context,
                  ).copyWith(color: Theme.of(context).colorScheme.onPrimary),
                ),
                SizedBox(height: PanAfricanSpacing.xl),

                // Strengths
                if (result['strengths'] != null)
                  _buildSection(
                    context,
                    'Strengths',
                    result['strengths'] as List,
                    context.panSuccess,
                    isDark,
                  ),

                // Weaknesses
                if (result['weaknesses'] != null)
                  _buildSection(
                    context,
                    l10nOf(context).onboardingAreasForImprovement,
                    result['weaknesses'] as List,
                    context.panWarning,
                    isDark,
                  ),

                // Recommendations
                if (result['recommendations'] != null)
                  _buildSection(
                    context,
                    'Recommendations',
                    result['recommendations'] as List,
                    PanAfricanColors.primary,
                    isDark,
                  ),

                SizedBox(height: PanAfricanSpacing.xl),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    foregroundColor: PanAfricanColors.primary,
                    minimumSize: Size(double.infinity, 50.h),
                  ),
                  child: Text(l10nOf(context).onboardingContinue),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List items,
    Color color,
    bool isDark,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: PanAfricanSpacing.lg),
      padding: EdgeInsets.all(PanAfricanSpacing.lg),
      decoration: BoxDecoration(
        color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: PanAfricanTypography.titleLarge(context)),
          SizedBox(height: PanAfricanSpacing.md),
          ...items.map((item) {
            return Padding(
              padding: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: color, size: 20.sp),
                  SizedBox(width: PanAfricanSpacing.sm),
                  Expanded(
                    child: Text(
                      item,
                      style: PanAfricanTypography.bodyMedium(context),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
