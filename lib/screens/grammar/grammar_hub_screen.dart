import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';
import 'package:lingafriq/widgets/polie/polie_components.dart';
import 'package:lingafriq/providers/grammar_progress_provider.dart';
import 'package:lingafriq/screens/grammar/grammar_lesson_screen.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/screens/content/practice_status_panel.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/screens/grammar/pattern_library_section.dart';

class GrammarHubScreen extends HookConsumerWidget {
  const GrammarHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLevel = useState<String?>(null);
    final isLoading = useState(false);
    final loadKind = useState(PracticeLoadKind.loading);
    final grammarTopics = useState<List<GrammarTopic>>([]);
    final progressMap = ref.watch(grammarProgressProvider);

    useEffect(() {
      _loadGrammarTopics(
        selectedLevel.value,
        grammarTopics,
        isLoading,
        loadKind,
      );
      return null;
    }, [selectedLevel.value]);

    final isDark = Theme.of(context).brightness == Brightness.dark;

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
          child: Column(
            children: [
              _buildHeader(context, isDark),
              _buildLevelFilter(context, selectedLevel, isDark),
              const PatternLibrarySection(),
              Expanded(
                child: isLoading.value ||
                        loadKind.value != PracticeLoadKind.ready
                    ? PracticeStatusPanel(
                        kind: isLoading.value
                            ? PracticeLoadKind.loading
                            : loadKind.value,
                        onRetry: () => _loadGrammarTopics(
                          selectedLevel.value,
                          grammarTopics,
                          isLoading,
                          loadKind,
                        ),
                        retryLabel: l10nOf(context).lessonRetry,
                        emptyTitle: l10nOf(context).practiceGrammarEmptyTitle,
                        emptyWhat: l10nOf(context).practiceGrammarEmptyWhat,
                        emptyWhy: l10nOf(context).practiceGrammarEmptyWhy,
                        emptyNext: l10nOf(context).practiceGrammarEmptyNext,
                      )
                    : _buildTopicsList(context, grammarTopics.value, progressMap, isDark),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Padding(
      padding: EdgeInsets.all(PolieSpacing.lg),
      child: Row(
        children: [
          Semantics(
            label: 'Back to previous screen',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: PolieColors.textPrimary),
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
                  'Grammar Hub',
                  style: PolieTypography.h1(context).copyWith(
                    color: PolieColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: PolieSpacing.xs),
                Text(
                  'Master grammar step by step',
                  style: PolieTypography.body(context).copyWith(
                    color: PolieColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelFilter(BuildContext context, ValueNotifier<String?> selectedLevel, bool isDark) {
    final levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
    return Container(
      height: 50.h,
      margin: EdgeInsets.symmetric(horizontal: PolieSpacing.lg),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: levels.length,
        itemBuilder: (context, index) {
          final level = levels[index];
          final isSelected = selectedLevel.value == level;
          return Semantics(
            label: 'Filter by level $level. ${isSelected ? 'Selected' : ''}',
            button: true,
            selected: isSelected,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                selectedLevel.value = level;
              },
              child: Container(
                margin: EdgeInsets.only(right: PolieSpacing.sm),
                padding: EdgeInsets.symmetric(horizontal: PolieSpacing.md, vertical: PolieSpacing.sm),
                decoration: BoxDecoration(
                  color: isSelected
                      ? PolieColors.goldEmber.withValues(alpha: 0.3)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(PolieRadius.pill),
                  border: Border.all(
                    color: isSelected ? PolieColors.goldEmber : PolieColors.textSecondary.withValues(alpha: 0.3),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    level,
                    style: PolieTypography.label(context).copyWith(
                      color: isSelected ? PolieColors.goldEmber : PolieColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopicsList(
    BuildContext context,
    List<GrammarTopic> topics,
    Map<String, GrammarMastery> progressMap,
    bool isDark,
  ) {
    if (topics.isEmpty) {
      return Center(
        child: Text(
          'No grammar topics available',
          style: PolieTypography.body(context).copyWith(color: PolieColors.textSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(PolieSpacing.lg),
      itemCount: topics.length,
      itemBuilder: (context, index) {
        final topic = topics[index];
        final mastery = progressMap[topic.id];
        return _buildTopicCard(context, topic, mastery, isDark)
            .animate(delay: Duration(milliseconds: index * 50))
            .fadeIn(duration: 300.ms)
            .slideY(begin: 0.1, end: 0);
      },
    );
  }

  Widget _buildTopicCard(
    BuildContext context,
    GrammarTopic topic,
    GrammarMastery? mastery,
    bool isDark,
  ) {
    final storedMastery = storedGrammarHubMasteryPercentage(mastery);
    final masteryLabel = storedGrammarHubMasteryLabel(storedMastery);
    return Semantics(
      label: storedMastery == null
          ? 'Grammar topic: ${topic.name}. Tap to open.'
          : 'Grammar topic: ${topic.name}. ${storedMastery.toInt()} percent mastered. Tap to open.',
      button: true,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (ctx) => GrammarLessonScreen(topic: topic),
            ),
          );
        },
        child: Container(
        margin: EdgeInsets.only(bottom: PolieSpacing.md),
        child: PolieGlassCard(
          padding: EdgeInsets.all(PolieSpacing.lg),
          child: Row(
            children: [
              _buildProgressRing(storedMastery),
              SizedBox(width: PolieSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.name,
                      style: PolieTypography.h3(context).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: PolieSpacing.xs),
                    Row(
                      children: [
                        if (storedGrammarTopicDifficulty(topic.difficulty)
                            .isNotEmpty) ...[
                          _buildDifficultyBadge(topic.difficulty),
                          if (masteryLabel != null)
                            SizedBox(width: PolieSpacing.sm),
                        ],
                        if (masteryLabel != null)
                          Text(
                            masteryLabel,
                            style: PolieTypography.bodySmall(context).copyWith(
                              color: PolieColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: PolieColors.royalAmethyst,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildProgressRing(double? percentage) {
    return SizedBox(
      width: 60.w,
      height: 60.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 60.w,
            height: 60.w,
            child: CircularProgressIndicator(
              value: percentage == null ? 0 : percentage / 100,
              strokeWidth: 6,
              backgroundColor: PolieColors.textSecondary.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(PolieColors.goldEmber),
            ),
          ),
          if (percentage != null)
            Text(
              '${percentage.toInt()}%',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: PolieColors.goldEmber,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDifficultyBadge(String difficulty) {
    final storedDifficulty = storedGrammarTopicDifficulty(difficulty);
    Color color;
    switch (storedDifficulty.toLowerCase()) {
      case 'beginner':
        color = PolieColors.success;
        break;
      case 'intermediate':
        color = PolieColors.goldEmber;
        break;
      case 'advanced':
        color = PolieColors.error;
        break;
      default:
        color = PolieColors.textSecondary;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: PolieSpacing.sm, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(PolieRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        storedDifficulty.toUpperCase(),
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Future<void> _loadGrammarTopics(
    String? level,
    ValueNotifier<List<GrammarTopic>> topicsNotifier,
    ValueNotifier<bool> isLoadingNotifier,
    ValueNotifier<PracticeLoadKind> loadKindNotifier,
  ) async {
    isLoadingNotifier.value = true;
    loadKindNotifier.value = PracticeLoadKind.loading;
    try {
      final online = await practiceIsOnline();
      if (!online) {
        topicsNotifier.value = [];
        loadKindNotifier.value = PracticeLoadKind.offline;
        return;
      }
      final storedLevel = storedGrammarTopicCefrLevel(level);
      final response = await ApiService.get(
        ApiContract.url('/api/grammar/topics'),
        queryParameters:
            storedLevel.isEmpty ? null : <String, dynamic>{'level': storedLevel},
      );

      if (response.statusCode == 200 && response.data is List) {
        final topics = (response.data as List)
            .map((t) => GrammarTopic.fromJson(t as Map<String, dynamic>))
            .toList();
        topicsNotifier.value = topics;
        loadKindNotifier.value =
            topics.isEmpty ? PracticeLoadKind.empty : PracticeLoadKind.ready;
      } else {
        topicsNotifier.value = [];
        loadKindNotifier.value = PracticeLoadKind.error;
      }
    } catch (e) {
      topicsNotifier.value = [];
      loadKindNotifier.value = PracticeLoadKind.error;
    } finally {
      isLoadingNotifier.value = false;
    }
  }
}

/// Stored grammar-topic language. Missing or blank stays unlabeled.
/// Does not invent yoruba, Yoruba, or yo.
String storedGrammarTopicLanguage(Object? value) {
  return value?.toString().trim() ?? '';
}

/// Stored grammar-topic difficulty. Missing or blank stays unlabeled.
/// Does not invent beginner or Beginner.
String storedGrammarTopicDifficulty(Object? value) {
  return value?.toString().trim() ?? '';
}

/// Stored grammar-topic CEFR/level. Missing or blank stays unlabeled.
/// Does not invent A1.
String storedGrammarTopicCefrLevel(Object? value) {
  return value?.toString().trim() ?? '';
}

/// Stored hub mastery percentage from a progress entry, or null when missing.
///
/// A stored 0 is kept. Does not invent 0.
double? storedGrammarHubMasteryPercentage(GrammarMastery? mastery) {
  return mastery?.masteryPercentage;
}

/// Visible hub mastery label, or null when mastery is missing.
///
/// Stored 0 still shows `0% mastered`. Does not invent 0% mastered.
String? storedGrammarHubMasteryLabel(double? masteryPercentage) {
  if (masteryPercentage == null) return null;
  return '${masteryPercentage.toInt()}% mastered';
}

String _storedGrammarTopicCefrFromJson(Map<String, dynamic> json) {
  final storedCefr = storedGrammarTopicCefrLevel(json['cefrLevel']);
  if (storedCefr.isNotEmpty) return storedCefr;
  return storedGrammarTopicCefrLevel(json['level']);
}

class GrammarTopic {
  final String id;
  final String name;
  final String difficulty;
  final String cefrLevel;
  final String language;

  GrammarTopic({
    required this.id,
    required this.name,
    required this.difficulty,
    required this.cefrLevel,
    required this.language,
  });

  factory GrammarTopic.fromJson(Map<String, dynamic> json) {
    return GrammarTopic(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['title']?.toString() ?? json['name']?.toString() ?? '',
      difficulty: storedGrammarTopicDifficulty(json['difficulty']),
      cefrLevel: _storedGrammarTopicCefrFromJson(json),
      language: storedGrammarTopicLanguage(json['language']),
    );
  }
}
