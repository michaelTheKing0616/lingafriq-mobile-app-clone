import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/quest_model.dart';
import 'gamification_services_provider.dart';
import 'user_provider.dart';
import 'base_provider.dart';
import '../utils/progress_integration.dart';
import '../utils/structured_logger.dart';

final questProvider = NotifierProvider<QuestProvider, BaseProviderState>(() {
  return QuestProvider();
});

/// Quest provider for "The Great Journey" story mode
class QuestProvider extends Notifier<BaseProviderState> {
  final List<QuestChapter> _chapters = QuestDefinitions.getGreatJourneyChapters();
  final Map<String, int> _lessonProgress = {}; // lessonId -> completion status

  List<QuestChapter> get chapters => List.unmodifiable(_chapters);
  List<QuestChapter> get unlockedChapters =>
      _chapters.where((c) => c.isUnlocked).toList();
  List<QuestChapter> get completedChapters =>
      _chapters.where((c) => c.isCompleted).toList();

  @override
  BaseProviderState build() {
    _loadQuestProgress();
    _loadJourneyFromAPI();
    _updateUnlockedChapters();
    return BaseProviderState();
  }

  /// Load journey progress from API
  Future<void> _loadJourneyFromAPI() async {
    try {
      final user = ref.read(userProvider);
      if (user == null) return;

      final journeyService = ref.read(journeyServiceProvider);
      final progress = await journeyService.getUserProgress(user.id.toString(), campaign: 'great_journey');
      
      // Update local progress from API
      // Map journey nodes to quest lessons/chapters
      final Map<String, String> nodeToLessonMap = {}; // nodeId -> lessonId
      
      for (var progressEntry in progress) {
        final nodeId = progressEntry['node_id']?['_id']?.toString() ?? '';
        final nodeData = progressEntry['node_id'];
        final status = progressEntry['status']?.toString() ?? '';
        
        if (nodeId.isNotEmpty && status == 'completed') {
          // Extract lesson ID from node metadata or payload
          final lessonId = nodeData?['lesson_id']?.toString() ?? 
                          nodeData?['metadata']?['lessonId']?.toString() ??
                          progressEntry['payload']?['lessonId']?.toString() ??
                          '';
          
          if (lessonId.isNotEmpty) {
            nodeToLessonMap[nodeId] = lessonId;
            // Mark lesson as completed
            _lessonProgress[lessonId] = 1;
          }
        }
      }
      
      // Save updated progress
      await _saveQuestProgress();
    } catch (e) {
      logger.error('Error loading journey from API', tag: 'quest', error: e);
      // Continue with local data
    }
  }

  /// Complete a lesson only after the server accepts the journey node.
  /// Returns false when the reward or completion cannot be verified.
  Future<bool> completeLesson(String lessonId) async {
    final user = ref.read(userProvider);
    if (user == null) {
      return false;
    }

    try {
      final journeyService = ref.read(journeyServiceProvider);
      final chapter = _chapters.firstWhere(
        (c) => c.lessons.any((l) => l.id == lessonId),
        orElse: () => _chapters.first,
      );
      final lesson = chapter.lessons.firstWhere((l) => l.id == lessonId);
      final nodeId =
          'great_journey_ch${chapter.chapterNumber}_l${lesson.order}';
      await journeyService.completeNode('great_journey', nodeId);
    } catch (e) {
      logger.error('Error completing journey node', tag: 'quest', error: e);
      return false;
    }

    _lessonProgress[lessonId] = 1;

    try {
      final chapter = _chapters.firstWhere(
        (c) => c.lessons.any((l) => l.id == lessonId),
        orElse: () => _chapters.first,
      );
      final targetLanguage = chapter.metadata?['language']?.toString();
      await ProgressIntegration.onStoryLessonCompleted(ref, language: targetLanguage);
    } catch (e) {
      logger.error('Error tracking lesson completion', tag: 'quest', error: e);
    }

    // Check if chapter is completed
    try {
      for (var chapter in _chapters) {
        if (chapter.lessons.isEmpty) continue; // Skip chapters with no lessons
        
        final allLessonsCompleted = chapter.lessons.every(
          (lesson) => _lessonProgress[lesson.id] == 1,
        );

        if (allLessonsCompleted && !chapter.isCompleted) {
          // Mark chapter as completed
          final chapterIndex = _chapters.indexWhere((c) => c.id == chapter.id);
          if (chapterIndex >= 0) {
            _chapters[chapterIndex] = QuestChapter(
              id: chapter.id,
              title: chapter.title,
              description: chapter.description,
              icon: chapter.icon,
              chapterNumber: chapter.chapterNumber,
              lessons: chapter.lessons,
              isUnlocked: chapter.isUnlocked,
              isCompleted: true,
              xpReward: chapter.xpReward,
              badgeReward: chapter.badgeReward,
              metadata: chapter.metadata,
            );

            // Rewards stay on the server. This client does not mint XP or badges.

            // Unlock next chapter
            _updateUnlockedChapters();
          }
        }
      }
    } catch (e) {
      logger.error('Error checking chapter completion', tag: 'quest', error: e);
      // Continue execution - completion check failure shouldn't block lesson completion
    }

    await _saveQuestProgress();
    state = state.copyWith();
    return true;
  }

  /// Update which chapters are unlocked
  void _updateUnlockedChapters() {
    // First chapter is always unlocked
    if (_chapters.isNotEmpty) {
      final firstChapter = _chapters[0];
      if (!firstChapter.isUnlocked) {
        final index = _chapters.indexWhere((c) => c.id == firstChapter.id);
        if (index >= 0) {
          _chapters[index] = QuestChapter(
            id: firstChapter.id,
            title: firstChapter.title,
            description: firstChapter.description,
            icon: firstChapter.icon,
            chapterNumber: firstChapter.chapterNumber,
            lessons: firstChapter.lessons,
            isUnlocked: true,
            isCompleted: firstChapter.isCompleted,
            xpReward: firstChapter.xpReward,
            badgeReward: firstChapter.badgeReward,
            metadata: firstChapter.metadata,
          );
        }
      }
    }

    // Unlock next chapter when previous is completed
    for (int i = 0; i < _chapters.length - 1; i++) {
      if (_chapters[i].isCompleted && !_chapters[i + 1].isUnlocked) {
        _chapters[i + 1] = QuestChapter(
          id: _chapters[i + 1].id,
          title: _chapters[i + 1].title,
          description: _chapters[i + 1].description,
          icon: _chapters[i + 1].icon,
          chapterNumber: _chapters[i + 1].chapterNumber,
          lessons: _chapters[i + 1].lessons,
          isUnlocked: true,
          isCompleted: _chapters[i + 1].isCompleted,
          xpReward: _chapters[i + 1].xpReward,
          badgeReward: _chapters[i + 1].badgeReward,
          metadata: _chapters[i + 1].metadata,
        );
      }
    }
  }

  /// Get progress for a chapter (0.0 to 1.0)
  double getChapterProgress(String chapterId) {
    try {
      final chapter = _chapters.firstWhere(
        (c) => c.id == chapterId,
        orElse: () => _chapters.firstOrNull ?? _chapters.first,
      );
      if (chapter.lessons.isEmpty) return 0.0;

      final completedCount = chapter.lessons
          .where((lesson) => _lessonProgress[lesson.id] == 1)
          .length;

      return completedCount / chapter.lessons.length;
    } catch (e) {
      logger.error('Error getting chapter progress', tag: 'quest', error: e);
      return 0.0;
    }
  }

  /// Persistence
  Future<void> _saveQuestProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('quest_progress', jsonEncode(_lessonProgress));
    } catch (e) {
      logger.error('Error saving quest progress', tag: 'quest', error: e);
    }
  }

  Future<void> _loadQuestProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString('quest_progress');
      if (jsonStr != null) {
        final json = jsonDecode(jsonStr) as Map<String, dynamic>;
        _lessonProgress.clear();
        json.forEach((key, value) {
          _lessonProgress[key] = value as int;
        });

        // Update lesson completion status
        for (var chapter in _chapters) {
          for (var lesson in chapter.lessons) {
            if (_lessonProgress[lesson.id] == 1) {
              final lessonIndex = chapter.lessons.indexWhere((l) => l.id == lesson.id);
              if (lessonIndex >= 0) {
                chapter.lessons[lessonIndex] = QuestLesson(
                  id: lesson.id,
                  title: lesson.title,
                  description: lesson.description,
                  lessonType: lesson.lessonType,
                  order: lesson.order,
                  isCompleted: true,
                  xpReward: lesson.xpReward,
                );
              }
            }
          }
        }
      }
    } catch (e) {
      logger.error('Error loading quest progress', tag: 'quest', error: e);
    }
  }
}

