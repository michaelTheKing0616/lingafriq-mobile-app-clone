import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';
import 'package:lingafriq/widgets/polie/polie_components.dart';
import 'package:lingafriq/screens/grammar/grammar_exercise_screen.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/integration_helpers.dart';
import 'grammar_hub_screen.dart';

/// Hero difficulty/CEFR line from stored values. Missing or blank fields stay unlabeled.
/// Does not invent beginner, BEGINNER, or A1.
String? storedGrammarLessonHeroLabel(Object? difficulty, Object? cefrLevel) {
  final String storedDifficulty = storedGrammarTopicDifficulty(difficulty);
  final String storedCefr = storedGrammarTopicCefrLevel(cefrLevel);
  final String? difficultyLabel =
      storedDifficulty.isEmpty ? null : storedDifficulty.toUpperCase();
  final String? cefrLabel = storedCefr.isEmpty ? null : storedCefr;
  if (difficultyLabel != null && cefrLabel != null) {
    return '$difficultyLabel • $cefrLabel';
  }
  return difficultyLabel ?? cefrLabel;
}

class GrammarLessonScreen extends HookConsumerWidget {
  final GrammarTopic topic;

  const GrammarLessonScreen({
    super.key,
    required this.topic,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = useState(true);
    final grammarData = useState<Map<String, dynamic>?>(null);
    final loadFailed = useState(false);
    final reloadToken = useState(0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final storedLanguage = storedGrammarTopicLanguage(topic.language);
    final languageMissing = storedLanguage.isEmpty;

    Future<void> loadGrammarLesson() async {
      if (languageMissing) {
        isLoading.value = false;
        grammarData.value = null;
        loadFailed.value = false;
        return;
      }

      isLoading.value = true;
      loadFailed.value = false;
      grammarData.value = null;
      await safeAsync(
        context: context,
        operation: () async {
          final response = await ApiService.get(
            ApiContract.url('/api/grammar/explanations'),
            queryParameters: {
              'language': storedLanguage,
              'grammarPoint': topic.id,
            },
          );

          if (response.statusCode == 200 && response.data is Map) {
            grammarData.value = Map<String, dynamic>.from(
              response.data as Map,
            );
          } else {
            loadFailed.value = true;
          }
        },
        errorContext: 'loadGrammarLesson',
        showError: true,
        onError: (_) {
          loadFailed.value = true;
        },
      );
      if (grammarData.value == null) {
        loadFailed.value = true;
      }
      isLoading.value = false;
    }

    useEffect(() {
      loadGrammarLesson();
      return null;
    }, [reloadToken.value]);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              PolieColors.primary,
              PolieColors.primaryDark,
              PolieColors.obsidian,
            ],
          ),
        ),
        child: SafeArea(
          child: languageMissing
              ? _buildUnavailable(context, onRetry: null)
              : isLoading.value
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: PolieColors.goldEmber,
                      ),
                    )
                  : loadFailed.value || grammarData.value == null
                      ? _buildUnavailable(
                          context,
                          onRetry: () {
                            reloadToken.value = reloadToken.value + 1;
                          },
                        )
                      : _buildLessonContent(
                          context,
                          grammarData.value!,
                          isDark,
                        ),
        ),
      ),
    );
  }

  Widget _buildUnavailable(
    BuildContext context, {
    required VoidCallback? onRetry,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Unavailable',
            style: PolieTypography.body(context).copyWith(
              color: PolieColors.textSecondary,
            ),
          ),
          if (onRetry != null) ...[
            SizedBox(height: PolieSpacing.md),
            TextButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLessonContent(BuildContext context, Map<String, dynamic> data, bool isDark) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(PolieSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          SizedBox(height: PolieSpacing.lg),
          _buildExplanationSection(context, data, isDark),
          SizedBox(height: PolieSpacing.lg),
          _buildExamplesSection(context, data, isDark),
          SizedBox(height: PolieSpacing.lg),
          _buildRulesSection(context, data, isDark),
          SizedBox(height: PolieSpacing.lg),
          _buildCommonMistakesSection(context, data, isDark),
          SizedBox(height: PolieSpacing.xl),
          _buildPracticeButton(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final String? heroLabel = storedGrammarLessonHeroLabel(
      topic.difficulty,
      topic.cefrLevel,
    );
    return Row(
      children: [
        Semantics(
          label: 'Go back',
          button: true,
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: PolieColors.textPrimary, semanticLabel: 'Back'),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
          ),
        ),
        SizedBox(width: PolieSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                topic.name,
                style: PolieTypography.h1(context).copyWith(
                  color: PolieColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (heroLabel != null) ...[
                SizedBox(height: PolieSpacing.xs),
                Text(
                  heroLabel,
                  style: PolieTypography.body(context).copyWith(
                    color: PolieColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExplanationSection(BuildContext context, Map<String, dynamic> data, bool isDark) {
    final description = data['description']?.toString() ?? '';
    return Semantics(
      label: 'Explanation: $description',
      child: PolieGlassCard(
      padding: EdgeInsets.all(PolieSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book_rounded, color: PolieColors.goldEmber, size: 24, semanticLabel: 'Explanation'),
              SizedBox(width: PolieSpacing.sm),
              Text(
                'Explanation',
                style: PolieTypography.h2(context).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: PolieSpacing.md),
          Text(
            description,
            style: PolieTypography.body(context).copyWith(height: 1.6),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildExamplesSection(BuildContext context, Map<String, dynamic> data, bool isDark) {
    final examples = data['examples'] as List? ?? [];
    if (examples.isEmpty) return const SizedBox.shrink();

    return PolieGlassCard(
      padding: EdgeInsets.all(PolieSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb_outline, color: PolieColors.electricTeal, size: 24, semanticLabel: 'Examples'),
              SizedBox(width: PolieSpacing.sm),
              Text(
                'Examples',
                style: PolieTypography.h2(context).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: PolieSpacing.md),
          ...examples.map((example) {
            final ex = example as Map<String, dynamic>;
            return _buildExampleCard(context, ex, isDark);
          }),
        ],
      ),
    );
  }

  Widget _buildExampleCard(BuildContext context, Map<String, dynamic> example, bool isDark) {
    final target = example['target_language']?.toString() ?? example['yoruba']?.toString() ?? '';
    final translation = example['english']?.toString() ?? example['translation']?.toString() ?? '';
    final explanation = example['explanation']?.toString() ?? '';

    return Container(
      margin: EdgeInsets.only(bottom: PolieSpacing.md),
      padding: EdgeInsets.all(PolieSpacing.md),
      decoration: BoxDecoration(
        color: PolieColors.royalAmethyst.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(PolieRadius.md),
        border: Border.all(
          color: PolieColors.royalAmethyst.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            target,
            style: PolieTypography.body(context).copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
            ),
          ),
          if (translation.isNotEmpty) ...[
            SizedBox(height: PolieSpacing.xs),
            Text(
              translation,
              style: PolieTypography.body(context).copyWith(
                color: PolieColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          if (explanation.isNotEmpty) ...[
            SizedBox(height: PolieSpacing.xs),
            Text(
              explanation,
              style: PolieTypography.bodySmall(context).copyWith(
                color: PolieColors.electricTeal,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRulesSection(BuildContext context, Map<String, dynamic> data, bool isDark) {
    final rules = data['rules'] as List? ?? [];
    if (rules.isEmpty) return const SizedBox.shrink();

    return PolieGlassCard(
      padding: EdgeInsets.all(PolieSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.rule_rounded, color: PolieColors.royalAmethyst, size: 24),
              SizedBox(width: PolieSpacing.sm),
              Text(
                'Rules',
                style: PolieTypography.h2(context).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: PolieSpacing.md),
          ...rules.asMap().entries.map((entry) {
            final index = entry.key;
            final rule = entry.value.toString();
            return _buildRuleCard(context, index + 1, rule, isDark);
          }),
        ],
      ),
    );
  }

  Widget _buildRuleCard(BuildContext context, int number, String rule, bool isDark) {
    return Container(
      margin: EdgeInsets.only(bottom: PolieSpacing.sm),
      padding: EdgeInsets.all(PolieSpacing.md),
      decoration: BoxDecoration(
        color: PolieColors.electricTeal.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(PolieRadius.md),
        border: Border.all(
          color: PolieColors.electricTeal.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32.w,
            height: 32.w,
            decoration: const BoxDecoration(
              color: PolieColors.electricTeal,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$number',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ),
          SizedBox(width: PolieSpacing.md),
          Expanded(
            child: Text(
              rule,
              style: PolieTypography.body(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommonMistakesSection(BuildContext context, Map<String, dynamic> data, bool isDark) {
    final mistakes = data['commonMistakes'] as List? ?? [];
    if (mistakes.isEmpty) return const SizedBox.shrink();

    return PolieGlassCard(
      padding: EdgeInsets.all(PolieSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: PolieColors.error, size: 24),
              SizedBox(width: PolieSpacing.sm),
              Text(
                'Common Mistakes',
                style: PolieTypography.h2(context).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: PolieSpacing.md),
          ...mistakes.map((mistake) {
            return Padding(
              padding: EdgeInsets.only(bottom: PolieSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.close_rounded, color: PolieColors.error, size: 20),
                  SizedBox(width: PolieSpacing.sm),
                  Expanded(
                    child: Text(
                      mistake.toString(),
                      style: PolieTypography.body(context),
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

  Widget _buildPracticeButton(BuildContext context) {
    return Semantics(
      label: 'Start practice exercises for ${topic.name}',
      button: true,
      child: PoliePrimaryButton(
        label: 'Start Practice',
        icon: Icons.fitness_center_rounded,
        onPressed: () {
          HapticFeedback.mediumImpact();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (ctx) => GrammarExerciseScreen(topicId: topic.id, topicName: topic.name),
            ),
          );
        },
      ),
    );
  }
}
