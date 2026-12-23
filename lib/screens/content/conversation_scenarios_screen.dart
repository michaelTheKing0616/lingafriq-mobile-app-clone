import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
import 'package:lingafriq/screens/ai_chat/polie_workspace_screen.dart';
import 'package:lingafriq/data/roleplay_dataset.dart';
import 'package:lingafriq/screens/content/speak_mission_evaluate_screen.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/screens/ai_chat/roleplay_completion_summary_screen.dart';
import 'package:lingafriq/screens/ai_chat/roleplay_progress_dashboard_screen.dart';
import 'package:lingafriq/utils/transport_error_policy.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/navigation/stored_learner_language.dart';
import 'package:lingafriq/screens/content/content_language.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Conversation Practice Scenarios Screen
/// Curated real-world conversation scenarios with AI roleplay
class ConversationScenariosScreen extends StatelessWidget {
  final String? language;
  final String? languageName;

  /// Test seam. Production uses [resolveNamedRouteStoredLearnerLanguage].
  final Future<String?> Function()? loadStoredLanguage;

  const ConversationScenariosScreen({
    super.key,
    this.language,
    this.languageName,
    this.loadStoredLanguage,
  });

  @override
  Widget build(BuildContext context) {
    final String? explicit = storedContentScreenLanguage(
      language: language,
      languageName: languageName,
    );
    if (explicit == null) {
      return NamedRouteStoredLanguageGate(
        loadLanguage: loadStoredLanguage,
        builder: (String storedLanguage) => _ConversationScenariosScreenBody(
          language: storedLanguage,
          languageName: languageName,
        ),
      );
    }
    return _ConversationScenariosScreenBody(
      language: explicit,
      languageName: languageName,
    );
  }
}

class _ConversationScenariosScreenBody extends ConsumerStatefulWidget {
  final String? language;
  final String? languageName;

  const _ConversationScenariosScreenBody({
    this.language,
    this.languageName,
  });

  @override
  ConsumerState<_ConversationScenariosScreenBody> createState() =>
      _ConversationScenariosScreenBodyState();
}

class _ConversationScenariosScreenBodyState
    extends ConsumerState<_ConversationScenariosScreenBody> {
  List<ConversationScenario> _scenarios = [];
  final Map<String, ScenarioProgress> _progressMap = {};
  bool _isLoading = true;
  bool _loadFailed = false;
  bool _loadOffline = false;
  bool _languageMissing = false;
  String _selectedPracticeType = 'all';

  @override
  void initState() {
    super.initState();
    _loadScenarios();
    _loadProgress();
  }

  Future<void> _loadScenarios() async {
    setState(() {
      _isLoading = true;
      _loadFailed = false;
      _loadOffline = false;
      _languageMissing = false;
    });

    final String? language = storedContentLanguage(widget.language);
    if (language == null) {
      if (!mounted) return;
      setState(() {
        _scenarios = [];
        _isLoading = false;
        _languageMissing = true;
      });
      return;
    }

    try {
      final fromApi = await _fetchScenariosFromApi(language);
      if (!mounted) return;
      setState(() {
        _scenarios = fromApi;
        _isLoading = false;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _scenarios = [];
        _isLoading = false;
        _loadOffline = TransportErrorPolicy.isNetworkIssue(e);
        _loadFailed = !_loadOffline;
      });
    } catch (e) {
      debugPrint('Error loading scenarios: $e');
      if (!mounted) return;
      setState(() {
        _scenarios = [];
        _isLoading = false;
        _loadFailed = true;
      });
    }
  }

  Future<List<ConversationScenario>> _fetchScenariosFromApi(String language) async {
    final response = await ApiService.get(
      '/api/content/scenarios',
      queryParameters: {
        'language': language,
        'limit': 50,
      },
      options: Options(receiveTimeout: const Duration(seconds: 20)),
    );

    final payload = response.data;
    if (payload is! Map || payload['scenarios'] is! List) return const [];
    final list = (payload['scenarios'] as List)
        .whereType<Map>()
        .map((raw) => Map<String, dynamic>.from(raw))
        .toList();

    return list
        .map((item) {
          final id = (item['id'] ?? item['_id'])?.toString();
          final title = item['title']?.toString();
          final description = item['description']?.toString();
          if (id == null || title == null || description == null) return null;
          return ConversationScenario(
            id: id,
            title: title,
            description: description,
            difficulty: _storedDifficulty(item['difficulty']),
            estimatedTime: _storedEstimatedTime(item['estimatedTime']),
            contextImage: item['contextImage']?.toString(),
            context: item['context']?.toString() ?? description,
            language: item['language']?.toString() ?? language,
            practiceType: _normalizePracticeType(item['practiceType']),
          );
        })
        .whereType<ConversationScenario>()
        .toList();
  }

  String? _storedDifficulty(dynamic raw) {
    final String difficulty = raw?.toString().trim().toLowerCase() ?? '';
    if (difficulty.isEmpty) return null;
    return switch (difficulty) {
      'easy' => 'beginner',
      'medium' => 'intermediate',
      'hard' => 'advanced',
      _ => difficulty,
    };
  }

  int? _storedEstimatedTime(dynamic raw) {
    if (raw == null) return null;
    if (raw is num) return raw.toInt();
    final String text = raw.toString().trim();
    if (text.isEmpty) return null;
    return int.tryParse(text) ?? num.tryParse(text)?.toInt();
  }

  String? _normalizePracticeType(dynamic raw) {
    final String normalized = raw?.toString().trim().toLowerCase() ?? '';
    if (normalized.isEmpty) return null;
    if (normalized == 'conversation' || normalized == 'chat') return 'conversation';
    if (normalized == 'debate') return 'debate';
    if (normalized == 'photo' ||
        normalized == 'photo_context' ||
        normalized == 'photo-context') {
      return 'photo';
    }
    if (normalized == 'roleplay') return 'roleplay';
    return normalized;
  }

  Future<void> _loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('conversation_scenario_progress');
      if (raw == null || raw.trim().isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      final next = <String, ScenarioProgress>{};
      for (final entry in decoded.entries) {
        final value = entry.value;
        if (value is! Map) continue;
        final attempts = (value['attempts'] as num?)?.toInt() ?? 0;
        final completed = value['completed'] == true;
        final lastAttemptRaw = value['lastAttempt']?.toString();
        next[entry.key] = ScenarioProgress(
          scenarioId: entry.key,
          completed: completed,
          attempts: attempts,
          lastAttempt: lastAttemptRaw == null || lastAttemptRaw.isEmpty
              ? null
              : DateTime.tryParse(lastAttemptRaw),
        );
      }
      if (!mounted) return;
      setState(() {
        _progressMap
          ..clear()
          ..addAll(next);
      });
    } catch (e) {
      debugPrint('Error loading scenario progress: $e');
    }
  }

  Future<void> _saveProgress(String scenarioId, ScenarioProgress progress) async {
    _progressMap[scenarioId] = progress;
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = <String, Map<String, dynamic>>{};
      for (final entry in _progressMap.entries) {
        payload[entry.key] = {
          'completed': entry.value.completed,
          'attempts': entry.value.attempts,
          'lastAttempt': entry.value.lastAttempt?.toIso8601String(),
        };
      }
      await prefs.setString('conversation_scenario_progress', jsonEncode(payload));
    } catch (e) {
      debugPrint('Error saving scenario progress: $e');
    }
  }

  Future<void> _startScenario(ConversationScenario scenario) async {
    final String? resolvedLanguage = storedContentLanguage(widget.language);
    if (resolvedLanguage == null) return;
    final String language = resolvedLanguage;

    HapticFeedback.mediumImpact();

    final String? practiceType = _normalizePracticeType(scenario.practiceType);
    final bool isRoleplay = practiceType == 'roleplay';
    final PolieMode runtimeMode =
        isRoleplay ? PolieMode.roleplay : PolieMode.conversation;
    final scenarioContext = <String, dynamic>{
      'isDebateContext': practiceType == 'debate',
      'isPhotoContext': practiceType == 'photo',
      'scenarioId': scenario.id,
      'scenarioTitle': scenario.title,
      'scenarioDescription': scenario.description,
      'scenarioImage': scenario.contextImage,
      'scenarioText': scenario.context,
    };

    final String targetLanguage =
        storedContentLanguage(widget.languageName) ?? language;

    final chat = ref.read(groqChatProvider.notifier);
    await chat.setModeAndLanguage(
      mode: runtimeMode,
      targetLanguage: targetLanguage,
    );

    final roleplayEntry = RoleplayEntry(
      id: DateTime.now().millisecondsSinceEpoch,
      language: language,
      mode: 'roleplay',
      scenario: scenario.title,
      userUtterance: scenario.context,
      assistantResponse: '',
      notes: scenario.description,
    );

    if (isRoleplay) {
      await chat.setRoleplayScenario(roleplayEntry);
    } else {
      await chat.setScenarioContextHints(
        practiceType: practiceType,
        scenarioType: 'conversation_scenario',
        scenarioContext: scenarioContext,
      );
    }

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          settings: RouteSettings(
            arguments: <String, dynamic>{
              'mode': runtimeMode.name,
              'scenarioType': 'conversation_scenario',
              'practiceType': practiceType,
              'scenarioContext': scenarioContext,
            },
          ),
          builder: (context) => PolieWorkspaceScreen(
            sourceLanguage: '',
            targetLanguage: targetLanguage,
            initialMode: runtimeMode,
            initialRoleplayScene:
                isRoleplay ? _sceneFromPracticeType(practiceType!) : null,
          ),
        ),
      ).then((_) {
        // Update progress after completion
        _updateScenarioProgress(scenario.id, completed: true);

        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const RoleplayCompletionSummaryScreen(),
          ),
        );

        // Offer a Speak-to-Understand evaluation flow immediately after practice.
        // This is production-scored server-side and will return an error if AI providers are unavailable.
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SpeakMissionEvaluateScreen(
              languageCode: language,
              scenarioId: scenario.id,
              scenarioTitle: scenario.title,
              referenceKeywords: _defaultKeywordsForScenario(scenario),
              registerContext: scenario.id == 'doctor' ? 'formal_service' : 'peer',
            ),
          ),
        );
      });
    }
  }

  List<String> _defaultKeywordsForScenario(ConversationScenario s) {
    // Deterministic keyword list (no AI) — used as a lightweight intent anchor.
    // Users can still pass evaluation by communicating intent with synonyms; server rubric scores holistically.
    final id = s.id.toLowerCase();
    if (id.contains('market')) return ['price', 'how much', 'buy', 'sell', 'today'];
    if (id.contains('restaurant')) return ['order', 'food', 'menu', 'please', 'thank you'];
    if (id.contains('doctor')) return ['pain', 'feel', 'medicine', 'help', 'symptoms'];
    if (id.contains('directions')) return ['where', 'go', 'left', 'right', 'near'];
    if (id.contains('airport')) return ['ticket', 'passport', 'gate', 'check-in', 'help'];
    return ['hello', 'please', 'thanks', 'help', 'today'];
  }

  void _updateScenarioProgress(String scenarioId, {required bool completed}) {
    final progress = _progressMap[scenarioId] ?? ScenarioProgress(
      scenarioId: scenarioId,
      completed: false,
      attempts: 0,
      lastAttempt: null,
    );
    
    _progressMap[scenarioId] = ScenarioProgress(
      scenarioId: scenarioId,
      completed: completed || progress.completed,
      attempts: progress.attempts + 1,
      lastAttempt: DateTime.now(),
    );
    
    _saveProgress(scenarioId, _progressMap[scenarioId]!);
  }

  String _sceneFromPracticeType(String practiceType) {
    switch (practiceType) {
      case 'debate':
        return 'Job Interview';
      case 'photo':
        return 'Meeting Elder';
      case 'roleplay':
      case 'conversation':
      default:
        return 'Market';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? PolieColors.obsidian : PolieColors.surfaceLight,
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
              _buildHeader(context),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: PolieColors.electricTeal))
                    : _languageMissing
                    ? Center(
                        child: Text(l10nOf(context).commonStateUnavailable),
                      )
                    : _loadOffline
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Scenarios could not load because the phone is offline.'),
                            TextButton(
                              onPressed: _loadScenarios,
                              child: Text(l10nOf(context).lessonRetry),
                            ),
                          ],
                        ),
                      )
                    : _loadFailed
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Scenarios did not load.'),
                            TextButton(
                              onPressed: _loadScenarios,
                              child: Text(l10nOf(context).lessonRetry),
                            ),
                          ],
                        ),
                      )
                    : _scenarios.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('No approved conversation scenarios are available.'),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const RoleplayProgressDashboardScreen(),
                                  ),
                                );
                              },
                              child: const Text('Open roleplay progress'),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          _buildPracticeTypeFilter(context),
                          Expanded(child: _buildScenariosList(context)),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(PolieSpacing.md),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: PolieColors.textPrimary),
            tooltip: 'Back to Speak',
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
          ),
          TextButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
            child: const Text('Back to Speak'),
          ),
          SizedBox(width: PolieSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Conversation Practice',
                  style: PolieTypography.h2(context).copyWith(
                    color: PolieColors.textPrimary,
                  ),
                ),
                Text(
                  'Real-world scenarios',
                  style: PolieTypography.bodySmall(context).copyWith(
                    color: PolieColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1);
  }

  Widget _buildPracticeTypeFilter(BuildContext context) {
    final filters = const <Map<String, String>>[
      {'id': 'all', 'label': 'All'},
      {'id': 'roleplay', 'label': 'Roleplay'},
      {'id': 'debate', 'label': 'Debate'},
      {'id': 'photo', 'label': 'Photo'},
    ];
    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: PolieSpacing.md),
        scrollDirection: Axis.horizontal,
        itemBuilder: (_, index) {
          final filter = filters[index];
          final isSelected = _selectedPracticeType == filter['id'];
          return ChoiceChip(
            selected: isSelected,
            label: Text(filter['label']!),
            selectedColor: PolieColors.electricTeal.withValues(alpha: 0.25),
            onSelected: (_) {
              HapticFeedback.selectionClick();
              setState(() {
                _selectedPracticeType = filter['id']!;
              });
            },
          );
        },
        separatorBuilder: (_, __) => SizedBox(width: PolieSpacing.sm),
        itemCount: filters.length,
      ),
    );
  }

  Widget _buildScenariosList(BuildContext context) {
    final scenarios = _selectedPracticeType == 'all'
        ? _scenarios
        : _scenarios.where((s) => s.practiceType == _selectedPracticeType).toList();
    if (scenarios.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64.sp, color: PolieColors.textSecondary),
            SizedBox(height: PolieSpacing.md),
            Text(
              'No scenarios available',
              style: PolieTypography.h3(context).copyWith(
                color: PolieColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(PolieSpacing.md),
      itemCount: scenarios.length,
      itemBuilder: (context, index) {
        final scenario = scenarios[index];
        final progress = _progressMap[scenario.id];
        return _ScenarioCard(
          scenario: scenario,
          progress: progress,
          onTap: () => _startScenario(scenario),
        )
            .animate(delay: (index * 50).ms)
            .fadeIn(duration: 200.ms)
            .slideX(begin: 0.1);
      },
    );
  }
}

class ConversationScenario {
  final String id;
  final String title;
  final String description;
  final String? difficulty; // beginner, intermediate, advanced when stored
  final int? estimatedTime; // minutes when stored
  final String? contextImage;
  final String context;
  final String language;
  final String? practiceType; // roleplay | conversation | debate | photo when stored

  ConversationScenario({
    required this.id,
    required this.title,
    required this.description,
    this.difficulty,
    this.estimatedTime,
    this.contextImage,
    required this.context,
    required this.language,
    this.practiceType,
  });
}

class ScenarioProgress {
  final String scenarioId;
  final bool completed;
  final int attempts;
  final DateTime? lastAttempt;

  ScenarioProgress({
    required this.scenarioId,
    required this.completed,
    required this.attempts,
    this.lastAttempt,
  });
}

class _ScenarioCard extends StatelessWidget {
  final ConversationScenario scenario;
  final ScenarioProgress? progress;
  final VoidCallback onTap;

  const _ScenarioCard({
    required this.scenario,
    this.progress,
    required this.onTap,
  });

  Color _getDifficultyColor() {
    switch (scenario.difficulty) {
      case 'beginner':
        return PolieColors.success;
      case 'intermediate':
        return PolieColors.goldEmber;
      case 'advanced':
        return PolieColors.error;
      default:
        return PolieColors.textSecondary;
    }
  }

  String? get _storedDifficultyLabel {
    final String? difficulty = scenario.difficulty?.trim();
    if (difficulty == null || difficulty.isEmpty) return null;
    return difficulty;
  }

  String? get _storedPracticeTypeLabel {
    final String? practiceType = scenario.practiceType?.trim();
    if (practiceType == null || practiceType.isEmpty) return null;
    return practiceType;
  }

  String _semanticsLabel() {
    final String? difficulty = _storedDifficultyLabel;
    if (difficulty == null) {
      return 'Conversation scenario: ${scenario.title}. Tap to start.';
    }
    return 'Conversation scenario: ${scenario.title}. $difficulty. Tap to start.';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final difficultyColor = _getDifficultyColor();
    final String? storedDifficultyLabel = _storedDifficultyLabel;
    final String? storedPracticeTypeLabel = _storedPracticeTypeLabel;

    return Container(
      margin: EdgeInsets.only(bottom: PolieSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? PolieColors.surfaceContainer : PolieColors.surfaceContainerLight,
        borderRadius: BorderRadius.circular(PolieRadius.lg),
        border: Border.all(
          color: difficultyColor.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: difficultyColor.withValues(alpha: 0.15),
            blurRadius: 16,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Semantics(
          label: _semanticsLabel(),
          button: true,
          child: InkWell(
            onTap: () {
              HapticFeedback.mediumImpact();
              onTap();
            },
            borderRadius: BorderRadius.circular(PolieRadius.lg),
          child: Padding(
            padding: EdgeInsets.all(PolieSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Scenario illustration / loading state
                Container(
                  width: 80.w,
                  height: 80.w,
                  decoration: BoxDecoration(
                    color: difficultyColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(PolieRadius.md),
                  ),
                  child: scenario.contextImage != null
                      ? CachedNetworkImage(
                          imageUrl: scenario.contextImage!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: difficultyColor,
                            ),
                          ),
                          errorWidget: (context, url, error) => Icon(
                            Icons.image_outlined,
                            color: difficultyColor,
                            size: 32.sp,
                          ),
                        )
                      : Icon(
                          Icons.chat_bubble_outline,
                          color: difficultyColor,
                          size: 32.sp,
                        ),
                ),
                SizedBox(width: PolieSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              scenario.title,
                              style: PolieTypography.h3(context).copyWith(
                                color: PolieColors.textPrimary,
                              ),
                            ),
                          ),
                          if (progress?.completed == true)
                            Icon(
                              Icons.check_circle,
                              color: PolieColors.success,
                              size: 20.sp,
                            ),
                        ],
                      ),
                      SizedBox(height: PolieSpacing.xs),
                      Text(
                        scenario.description,
                        style: PolieTypography.body(context).copyWith(
                          color: PolieColors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: PolieSpacing.sm),
                      Row(
                        children: [
                          if (storedDifficultyLabel != null) ...[
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: PolieSpacing.sm,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: difficultyColor.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(PolieRadius.sm),
                              ),
                              child: Text(
                                storedDifficultyLabel.toUpperCase(),
                                style: PolieTypography.label(context).copyWith(
                                  color: difficultyColor,
                                  fontSize: 10.sp,
                                ),
                              ),
                            ),
                            SizedBox(width: PolieSpacing.sm),
                          ],
                          if (storedPracticeTypeLabel != null) ...[
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: PolieSpacing.sm,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: PolieColors.primary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(PolieRadius.sm),
                              ),
                              child: Text(
                                storedPracticeTypeLabel.toUpperCase(),
                                style: PolieTypography.label(context).copyWith(
                                  color: PolieColors.primary,
                                  fontSize: 10.sp,
                                ),
                              ),
                            ),
                          ],
                          if (scenario.estimatedTime != null) ...[
                            if (storedDifficultyLabel != null ||
                                storedPracticeTypeLabel != null)
                              SizedBox(width: PolieSpacing.sm),
                            Icon(
                              Icons.access_time,
                              size: 14.sp,
                              color: PolieColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${scenario.estimatedTime} min',
                              style: PolieTypography.bodySmall(context).copyWith(
                                color: PolieColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16.sp,
                  color: PolieColors.textSecondary,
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
