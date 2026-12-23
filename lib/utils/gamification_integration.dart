import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../providers/daily_challenges_provider.dart';
import '../providers/milestones_provider.dart';
import '../providers/league_provider.dart';
import '../providers/hearts_provider.dart';
import '../providers/gamification_provider.dart';
import '../providers/api_provider.dart';
import '../providers/user_provider.dart';
import '../models/user_gamification_model.dart';
import '../widgets/gamification/xp_gain_overlay.dart';
import '../services/sound_effects_service.dart';
import '../services/rive_gamification_service.dart';
import '../models/daily_challenge_model.dart';

/// Stored learner language for activity recording.
///
/// Missing, null, or blank stays unlabeled. Stored values, including `en`
/// and `hausa`, are returned unchanged.
String? learnerActivityLanguage(String? currentLanguage) {
  if (currentLanguage == null) return null;
  if (currentLanguage.trim().isEmpty) return null;
  return currentLanguage;
}

/// Gamification Integration Helper
///
/// XP and Cowries balances are server-ledger authoritative (P10-900); helpers
/// call [GamificationProvider.awardXP] which never posts client amounts.
///
/// Provides easy-to-use methods for integrating gamification across all screens.
/// 
/// Usage:
/// ```dart
/// // In any ConsumerWidget or ConsumerStatefulWidget:
/// ref.gamify.onLessonComplete(xpEarned: 50);
/// ref.gamify.onQuizComplete(score: 100, isPerfect: true, xpEarned: 75);
/// ref.gamify.onGameComplete(xpEarned: 30);
/// ref.gamify.onWordLearned(count: 5);
/// ```
extension GamificationIntegration on WidgetRef {
  _GamificationHelper get gamify => _GamificationHelper(this);
}

class _GamificationHelper {
  final WidgetRef _ref;

  _GamificationHelper(this._ref);

  /// Sync challenge progress with backend
  Future<void> _syncChallengeProgress(String type, int amount) async {
    try {
      // Note: updateChallengeProgress requires challengeId and progress map
      // This is a simplified sync - in production, you'd need to get the actual challengeId
      // For now, we'll skip the backend sync for challenge progress
      debugPrint('[Gamification] Challenge progress sync skipped - challengeId required');
    } catch (e) {
      debugPrint('[Gamification] Backend sync error: $e');
    }
  }

  /// Sync milestone stats with backend
  Future<void> _syncMilestoneStats(Map<String, dynamic> stats) async {
    try {
      // Note: updateMilestoneStats requires milestoneId (String) and value (int)
      // This is a simplified sync - in production, you'd need to sync each milestone individually
      // For now, we'll skip the backend sync for milestone stats
      debugPrint('[Gamification] Milestone stats sync skipped - milestoneId required');
    } catch (e) {
      debugPrint('[Gamification] Milestone sync error: $e');
    }
  }

  /// Call when a lesson is completed.
  /// [sourceId] uniquely identifies this event for backend deduplication.
  Future<void> onLessonComplete({
    required int xpEarned,
    int wordsLearned = 0,
    int timeSpentMinutes = 0,
    String? sourceId,
  }) async {
    debugPrint('[Gamification] Lesson complete: XP=$xpEarned, words=$wordsLearned');

    final source = 'lesson_complete';
    final uniqueSourceId = sourceId ?? '${source}_${DateTime.now().millisecondsSinceEpoch}';
    final baseXP = XPSources.getXP(source);
    await _ref.read(gamificationProvider.notifier).awardXP(
      source,
      multiplier: baseXP > 0 ? xpEarned / baseXP : 1.0,
      sourceId: uniqueSourceId,
    );

    // React with Rive
    _ref.read(riveGamificationServiceProvider).reactToLessonComplete();
    _ref.read(riveGamificationServiceProvider).reactToXPGain(xpEarned);
    
    // Show XP overlay
    showXPGain(_ref, amount: xpEarned, source: 'Lesson Complete');
    
    // Track daily challenges (local)
    _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.lessonsComplete, 1);
    _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.xpEarned, xpEarned);
    
    if (wordsLearned > 0) {
      _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.wordsLearned, wordsLearned);
    }
    
    if (timeSpentMinutes > 0) {
      _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.timeSpent, timeSpentMinutes);
    }
    
    // Add to league weekly XP (local + backend)
    _ref.read(leagueProvider.notifier).addWeeklyXP(xpEarned);
    _ref.read(apiProvider.notifier).addLeagueXP(xpEarned);
    
    // Sync with backend
    _syncChallengeProgress('lessonsComplete', 1);
    _syncChallengeProgress('xpEarned', xpEarned);
    if (wordsLearned > 0) _syncChallengeProgress('wordsLearned', wordsLearned);
    if (timeSpentMinutes > 0) _syncChallengeProgress('timeSpent', timeSpentMinutes);
    
    // Check milestones
    final gamification = _ref.read(gamificationProvider.notifier).gamification;
    final newStats = {
      'lessonsCompleted': gamification.lessonsCompleted + 1,
      'wordsLearned': gamification.wordsLearned + wordsLearned,
      'totalXP': (gamification.totalXP > 0 ? gamification.totalXP : gamification.xp) + xpEarned,
    };
    
    await _ref.read(milestonesProvider.notifier).checkProgressMilestones(
      lessonsCompleted: newStats['lessonsCompleted'],
      wordsLearned: newStats['wordsLearned'],
      totalXP: newStats['totalXP'],
    );
    
    // Sync milestones with backend
    _syncMilestoneStats(newStats);
    
    // Record activity for streak. Missing language is not sent as English.
    final user = _ref.read(userProvider);
    final language = learnerActivityLanguage(gamification.currentLanguage);
    if (user != null && language != null) {
      _ref.read(apiProvider.notifier).recordLearnerActivity(
        userId: user.id.toString(),
        language: language,
      );
    }
  }

  /// Call when a quiz is completed.
  /// [sourceId] uniquely identifies this event for backend deduplication.
  Future<void> onQuizComplete({
    required int score,
    required int xpEarned,
    bool isPerfect = false,
    int wordsLearned = 0,
    String? sourceId,
  }) async {
    debugPrint('[Gamification] Quiz complete: score=$score, XP=$xpEarned, perfect=$isPerfect');

    final source = 'quiz_complete';
    final uniqueSourceId = sourceId ?? '${source}_${DateTime.now().millisecondsSinceEpoch}';
    final baseXP = XPSources.getXP(source);
    await _ref.read(gamificationProvider.notifier).awardXP(
      source,
      multiplier: baseXP > 0 ? xpEarned / baseXP : 1.0,
      sourceId: uniqueSourceId,
    );

    // React with Rive
    _ref.read(riveGamificationServiceProvider).reactToQuizComplete(isPerfect: isPerfect);
    _ref.read(riveGamificationServiceProvider).reactToXPGain(xpEarned);
    
    // Show XP overlay with bonus text for perfect
    showXPGain(
      _ref,
      amount: xpEarned,
      source: 'Quiz Complete',
      bonusText: isPerfect ? '💯 Perfect Score!' : null,
    );
    
    // Track daily challenges (local)
    _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.xpEarned, xpEarned);
    
    if (isPerfect) {
      _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.perfectQuiz, 1);
      _ref.read(soundEffectsProvider).play(SoundEffect.perfectScore);
      _syncChallengeProgress('perfectQuiz', 1);
    }
    
    if (wordsLearned > 0) {
      _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.wordsLearned, wordsLearned);
      _syncChallengeProgress('wordsLearned', wordsLearned);
    }
    
    // Add to league weekly XP (local + backend)
    _ref.read(leagueProvider.notifier).addWeeklyXP(xpEarned);
    _ref.read(apiProvider.notifier).addLeagueXP(xpEarned);
    
    // Sync with backend
    _syncChallengeProgress('xpEarned', xpEarned);
    
    // Check milestones
    final gamification = _ref.read(gamificationProvider.notifier).gamification;
    final newStats = {
      'quizzesCompleted': gamification.quizzesCompleted + 1,
      'perfectQuizzes': isPerfect ? gamification.perfectQuizzes + 1 : gamification.perfectQuizzes,
      'totalXP': (gamification.totalXP > 0 ? gamification.totalXP : gamification.xp) + xpEarned,
      'wordsLearned': gamification.wordsLearned + wordsLearned,
    };
    
    await _ref.read(milestonesProvider.notifier).checkProgressMilestones(
      quizzesCompleted: newStats['quizzesCompleted'],
      perfectQuizzes: newStats['perfectQuizzes'],
      totalXP: newStats['totalXP'],
    );
    
    // Sync milestones with backend
    _syncMilestoneStats(newStats);
  }

  /// Call when a game is completed.
  /// [sourceId] uniquely identifies this event for backend deduplication.
  Future<void> onGameComplete({
    required int xpEarned,
    int wordsLearned = 0,
    double? accuracy,
    String? sourceId,
  }) async {
    debugPrint('[Gamification] Game complete: XP=$xpEarned');

    final source = 'game_complete';
    final uniqueSourceId = sourceId ?? '${source}_${DateTime.now().millisecondsSinceEpoch}';
    final baseXP = XPSources.getXP(source);
    await _ref.read(gamificationProvider.notifier).awardXP(
      source,
      multiplier: baseXP > 0 ? xpEarned / baseXP : 1.0,
      sourceId: uniqueSourceId,
    );

    // React with Rive
    if (accuracy != null) {
      _ref.read(riveGamificationServiceProvider).reactToGameComplete(accuracy: accuracy);
    } else {
      _ref.read(riveGamificationServiceProvider).reactToXPGain(xpEarned);
    }
    
    // Show XP overlay
    showXPGain(_ref, amount: xpEarned, source: 'Game Complete');
    
    // Track daily challenges (local)
    _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.gamesPlayed, 1);
    _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.xpEarned, xpEarned);
    
    if (wordsLearned > 0) {
      _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.wordsLearned, wordsLearned);
      _syncChallengeProgress('wordsLearned', wordsLearned);
    }
    
    // Add to league weekly XP (local + backend)
    _ref.read(leagueProvider.notifier).addWeeklyXP(xpEarned);
    _ref.read(apiProvider.notifier).addLeagueXP(xpEarned);
    
    // Sync with backend
    _syncChallengeProgress('gamesPlayed', 1);
    _syncChallengeProgress('xpEarned', xpEarned);
    
    // Check milestones
    final gamification = _ref.read(gamificationProvider.notifier).gamification;
    final newStats = {
      'gamesPlayed': gamification.gamesPlayed + 1,
      'wordsLearned': gamification.wordsLearned + wordsLearned,
      'totalXP': (gamification.totalXP > 0 ? gamification.totalXP : gamification.xp) + xpEarned,
    };
    
    await _ref.read(milestonesProvider.notifier).checkProgressMilestones(
      gamesPlayed: newStats['gamesPlayed'],
      wordsLearned: newStats['wordsLearned'],
      totalXP: newStats['totalXP'],
    );
    
    // Sync milestones with backend
    _syncMilestoneStats(newStats);
  }

  /// Call when words are learned.
  /// [sourceId] uniquely identifies this event for backend deduplication.
  Future<void> onWordsLearned({required int count, int xpEarned = 0, String? sourceId}) async {
    debugPrint('[Gamification] Words learned: count=$count');
    
    if (xpEarned > 0) {
      final source = 'lesson_complete';
      final uniqueSourceId = sourceId ?? 'words_learned_${DateTime.now().millisecondsSinceEpoch}';
      final baseXP = XPSources.getXP(source);
      await _ref.read(gamificationProvider.notifier).awardXP(
        source,
        multiplier: baseXP > 0 ? xpEarned / baseXP : 1.0,
        sourceId: uniqueSourceId,
      );

      showXPGain(_ref, amount: xpEarned, source: 'Words Learned');
      _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.xpEarned, xpEarned);
      _ref.read(leagueProvider.notifier).addWeeklyXP(xpEarned);
      _ref.read(apiProvider.notifier).addLeagueXP(xpEarned);
      _syncChallengeProgress('xpEarned', xpEarned);
    }
    
    _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.wordsLearned, count);
    _syncChallengeProgress('wordsLearned', count);
    
    final gamification = _ref.read(gamificationProvider.notifier).gamification;
    final newStats = {
      'wordsLearned': gamification.wordsLearned + count,
      'totalXP': (gamification.totalXP > 0 ? gamification.totalXP : gamification.xp) + xpEarned,
    };
    
    await _ref.read(milestonesProvider.notifier).checkProgressMilestones(
      wordsLearned: newStats['wordsLearned'],
      totalXP: newStats['totalXP'],
    );
    _syncMilestoneStats(newStats);
  }

  /// Call when sending a message to Polie.
  /// [sourceId] uniquely identifies this event for backend deduplication.
  Future<void> onPolieMessage({int xpEarned = 5, String? sourceId}) async {
    debugPrint('[Gamification] Polie message sent');
    
    if (xpEarned > 0) {
      final source = 'ai_chat_5min';
      final uniqueSourceId = sourceId ?? 'polie_msg_${DateTime.now().millisecondsSinceEpoch}';
      final baseXP = XPSources.getXP(source);
      await _ref.read(gamificationProvider.notifier).awardXP(
        source,
        multiplier: baseXP > 0 ? xpEarned / baseXP : 1.0,
        sourceId: uniqueSourceId,
      );

      showXPGain(_ref, amount: xpEarned, source: 'AI Chat');
      _ref.read(apiProvider.notifier).addLeagueXP(xpEarned);
    }
    
    _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.chatMessages, 1);
    _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.xpEarned, xpEarned);
    _ref.read(leagueProvider.notifier).addWeeklyXP(xpEarned);
    
    // Sync with backend
    _syncChallengeProgress('chatMessages', 1);
    _syncChallengeProgress('xpEarned', xpEarned);
    
    final gamification = _ref.read(gamificationProvider.notifier).gamification;
    final newStats = {
      'polieMessages': gamification.polieMessages + 1,
      'totalXP': (gamification.totalXP > 0 ? gamification.totalXP : gamification.xp) + xpEarned,
    };
    
    await _ref.read(milestonesProvider.notifier).checkProgressMilestones(
      polieMessages: newStats['polieMessages'],
      totalXP: newStats['totalXP'],
    );
    _syncMilestoneStats(newStats);
  }

  /// Call when completing a story chapter.
  /// [sourceId] uniquely identifies this event for backend deduplication.
  Future<void> onStoryChapterComplete({required int xpEarned, String? sourceId}) async {
    debugPrint('[Gamification] Story chapter complete: XP=$xpEarned');

    final source = 'story_quest_milestone';
    final uniqueSourceId = sourceId ?? 'story_chapter_${DateTime.now().millisecondsSinceEpoch}';
    final baseXP = XPSources.getXP(source);
    await _ref.read(gamificationProvider.notifier).awardXP(
      source,
      multiplier: baseXP > 0 ? xpEarned / baseXP : 1.0,
      sourceId: uniqueSourceId,
    );

    showXPGain(_ref, amount: xpEarned, source: 'Story Chapter');
    
    _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.storyChapters, 1);
    _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.xpEarned, xpEarned);
    _ref.read(leagueProvider.notifier).addWeeklyXP(xpEarned);
    _ref.read(apiProvider.notifier).addLeagueXP(xpEarned);
    
    // Sync with backend
    _syncChallengeProgress('storyChapters', 1);
    _syncChallengeProgress('xpEarned', xpEarned);
    
    final gamification = _ref.read(gamificationProvider.notifier).gamification;
    final newStats = {
      'storyChaptersRead': gamification.storyChaptersRead + 1,
      'totalXP': (gamification.totalXP > 0 ? gamification.totalXP : gamification.xp) + xpEarned,
    };
    
    await _ref.read(milestonesProvider.notifier).checkProgressMilestones(
      totalXP: newStats['totalXP'],
    );
    _syncMilestoneStats(newStats);
  }

  /// Call when reading cultural content.
  /// [sourceId] uniquely identifies this event for backend deduplication.
  Future<void> onCulturalContentRead({int xpEarned = 10, String? sourceId}) async {
    debugPrint('[Gamification] Cultural content read');
    
    if (xpEarned > 0) {
      final uniqueSourceId = sourceId ?? 'cultural_read_${DateTime.now().millisecondsSinceEpoch}';
      final source = 'lesson_complete';
      final baseXP = XPSources.getXP(source);
      await _ref.read(gamificationProvider.notifier).awardXP(
        source,
        multiplier: baseXP > 0 ? xpEarned / baseXP : 1.0,
        sourceId: uniqueSourceId,
      );

      showXPGain(_ref, amount: xpEarned, source: 'Cultural Article');
      _ref.read(apiProvider.notifier).addLeagueXP(xpEarned);
    }
    
    _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.culturalContent, 1);
    _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.xpEarned, xpEarned);
    _ref.read(leagueProvider.notifier).addWeeklyXP(xpEarned);
    
    // Sync with backend
    _syncChallengeProgress('culturalContent', 1);
    _syncChallengeProgress('xpEarned', xpEarned);
  }

  /// Call when submitting a voice recording.
  /// [sourceId] uniquely identifies this event for backend deduplication.
  Future<void> onVoiceRecording({int xpEarned = 15, String? sourceId}) async {
    debugPrint('[Gamification] Voice recording submitted');
    
    if (xpEarned > 0) {
      final uniqueSourceId = sourceId ?? 'voice_recording_${DateTime.now().millisecondsSinceEpoch}';
      final source = 'record_native_phrase';
      final baseXP = XPSources.getXP(source);
      await _ref.read(gamificationProvider.notifier).awardXP(
        source,
        multiplier: baseXP > 0 ? xpEarned / baseXP : 1.0,
        sourceId: uniqueSourceId,
      );

      showXPGain(_ref, amount: xpEarned, source: 'Voice Contribution');
      _ref.read(apiProvider.notifier).addLeagueXP(xpEarned);
    }
    
    _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.voiceRecordings, 1);
    _ref.read(dailyChallengesProvider.notifier).updateProgress(ChallengeType.xpEarned, xpEarned);
    _ref.read(leagueProvider.notifier).addWeeklyXP(xpEarned);
    
    // Sync with backend
    _syncChallengeProgress('voiceRecordings', 1);
    _syncChallengeProgress('xpEarned', xpEarned);
    
    final gamification = _ref.read(gamificationProvider.notifier).gamification;
    final newStats = {
      'voiceContributions': gamification.voiceContributions + 1,
      'totalXP': (gamification.totalXP > 0 ? gamification.totalXP : gamification.xp) + xpEarned,
    };
    
    await _ref.read(milestonesProvider.notifier).checkProgressMilestones(
      voiceContributions: newStats['voiceContributions'],
      totalXP: newStats['totalXP'],
    );
    _syncMilestoneStats(newStats);
  }

  /// Call when making a mistake (for hearts system)
  /// Returns true if user can continue, false if out of hearts
  Future<bool> onMistake() async {
    final heartsState = _ref.read(heartsProvider);
    
    // React with Rive
    _ref.read(riveGamificationServiceProvider).reactToMistake();
    
    // If challenge mode is off or unlimited, always continue
    if (!heartsState.heartsApply) {
      return true;
    }
    
    final canContinue = _ref.read(heartsProvider.notifier).useHeart();
    
    // Sync with backend
    if (canContinue) {
      _ref.read(apiProvider.notifier).useHeart();
    }
    
    return canContinue;
  }

  /// Call to check if user has hearts to continue (synchronous check)
  bool get canContinue {
    final heartsState = _ref.read(heartsProvider);
    return heartsState.hasHearts;
  }

  /// Refill hearts using cowries
  Future<bool> refillHearts() async {
    final success = await _ref.read(heartsProvider.notifier).refillHearts();
    if (success) {
      _ref.read(apiProvider.notifier).refillHearts();
    }
    return success;
  }

  /// Toggle challenge mode
  Future<void> toggleChallengeMode(bool enabled) async {
    _ref.read(heartsProvider.notifier).setChallengeModeEnabled(enabled);
    _ref.read(apiProvider.notifier).toggleChallengeMode(enabled);
  }

  /// Play sound effects
  void playCorrect() => _ref.read(soundEffectsProvider).playCorrect();
  void playIncorrect() => _ref.read(soundEffectsProvider).playIncorrect();
  void playCelebration() => _ref.read(soundEffectsProvider).playCelebration();
  void playLevelUp() => _ref.read(soundEffectsProvider).playLevelUp();
  void playBadgeUnlock() => _ref.read(soundEffectsProvider).playBadgeUnlock();
}

/// Mixin for screens that need gamification
/// 
/// Add this mixin to StatefulWidget state classes for easy access:
/// ```dart
/// class _MyScreenState extends ConsumerState<MyScreen> with GamificationMixin {
///   void _onComplete() {
///     gamify.onLessonComplete(xpEarned: 50);
///   }
/// }
/// ```
mixin GamificationMixin<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  _GamificationHelper get gamify => _GamificationHelper(ref);
}

/// Static helper for non-ConsumerWidget contexts
class GamificationIntegrationHelper {
  static _GamificationHelper of(WidgetRef ref) {
    return _GamificationHelper(ref);
  }
}

