import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/features/api/providers/api_provider_helpers.dart';
import 'package:lingafriq/providers/api_provider.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/utils/games_prefetch_language.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Languages offered on the UGC create screens.
const List<String> kUgcCreateLanguages = <String>[
  'yoruba',
  'hausa',
  'igbo',
  'swahili',
  'zulu',
  'afrikaans',
  'nigerian_pidgin',
];

/// Returns a stored created item when [result] contains a persisted id.
Map<String, dynamic>? storedCreatedUgcItem(dynamic result) {
  if (result is! Map) return null;
  final map = Map<String, dynamic>.from(result);
  final nested = map['data'];
  final item = nested is Map ? Map<String, dynamic>.from(nested) : map;
  final id = item['id'] ?? item['_id'] ?? item['content_id'] ?? item['contentId'];
  if (id == null || id.toString().trim().isEmpty) return null;
  return item;
}

/// Stored title only. Empty or missing titles stay unnamed.
String? storedUgcTitle(Map<String, dynamic> item) {
  final title = item['title']?.toString().trim();
  if (title == null || title.isEmpty) return null;
  return title;
}

/// Stored type only. Missing types stay unlabeled.
String? storedUgcType(Map<String, dynamic> item) {
  final type = item['type']?.toString().trim();
  if (type == null || type.isEmpty) return null;
  return type;
}

/// Stored content id only.
String? storedUgcId(Map<String, dynamic> item) {
  final id = item['id'] ?? item['_id'] ?? item['content_id'] ?? item['contentId'];
  if (id == null) return null;
  final value = id.toString().trim();
  if (value.isEmpty) return null;
  return value;
}

/// Maps a stored learner language onto a UGC create-screen slug.
String? normalizeUgcLearnerLanguage(String? raw) {
  final slug = learningLanguageSlug(raw);
  if (slug == null || slug.isEmpty) return null;
  if (slug == 'pidgin' || slug == 'pcm' || slug == 'nigerian_pidgin') {
    return 'nigerian_pidgin';
  }
  if (kUgcCreateLanguages.contains(slug)) return slug;
  final lower = raw?.trim().toLowerCase();
  if (lower != null && kUgcCreateLanguages.contains(lower)) return lower;
  return null;
}

String? _languageFromOnboardingJson(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    final map = Map<String, dynamic>.from(decoded);
    return normalizeUgcLearnerLanguage(
      map['learning_language']?.toString() ??
          map['selectedLanguage']?.toString(),
    );
  } catch (_) {
    return null;
  }
}

/// Reads the stored learner language from profile or local storage.
String? resolveStoredUgcLearnerLanguage({
  String? profileLanguage,
  required SharedPreferences prefs,
}) {
  final fromProfile = normalizeUgcLearnerLanguage(profileLanguage);
  if (fromProfile != null) return fromProfile;

  final fromPrefs = normalizeUgcLearnerLanguage(
    prefs.getString('learning_language'),
  );
  if (fromPrefs != null) return fromPrefs;

  return _languageFromOnboardingJson(prefs.getString('onboarding_data')) ??
      _languageFromOnboardingJson(prefs.getString('onboarding_answers'));
}

List<Map<String, dynamic>>? parseStoredUgcContentPayload(dynamic payload) {
  List<dynamic>? rows;
  if (payload is List) {
    rows = payload;
  } else if (payload is Map) {
    final map = Map<String, dynamic>.from(payload);
    final candidates = <dynamic>[
      map['results'],
      map['content'],
      map['data'],
      map['items'],
    ];
    for (final candidate in candidates) {
      if (candidate is List) {
        rows = candidate;
        break;
      }
    }
  }
  if (rows == null) return null;

  final parsed = <Map<String, dynamic>>[];
  for (final row in rows) {
    if (row is! Map) return null;
    parsed.add(Map<String, dynamic>.from(row));
  }
  return parsed;
}

/// User Generated Content Service
/// Allows users to create and share their own learning content
class UserGeneratedContentService {
  final Ref _ref;

  UserGeneratedContentService(this._ref);

  /// Create a user-generated lesson
  Future<Map<String, dynamic>?> createLesson({
    required String language,
    required String title,
    required String content,
    String? description,
    List<String>? tags,
  }) async {
    try {
      final user = _ref.read(userProvider);
      if (user == null) throw Exception('User not logged in');

      final api = _ref.read(apiProvider.notifier);
      final data = {
        'language': language,
        'title': title,
        'content': content,
        'description': description,
        'tags': tags ?? [],
        'author_id': user.id,
        'type': 'user_generated',
      };

      debugPrint('Creating user-generated lesson: $title');
      final result = await api.createUgcLesson(data);
      return storedCreatedUgcItem(result);
    } catch (e) {
      debugPrint('Error creating user-generated lesson: $e');
      return null;
    }
  }

  /// Create a user-generated quiz
  Future<Map<String, dynamic>?> createQuiz({
    required String language,
    required String title,
    required List<Map<String, dynamic>> questions,
    String? description,
  }) async {
    try {
      final user = _ref.read(userProvider);
      if (user == null) throw Exception('User not logged in');

      final api = _ref.read(apiProvider.notifier);
      final data = {
        'language': language,
        'title': title,
        'questions': questions,
        'description': description,
        'author_id': user.id,
        'type': 'user_generated',
      };

      debugPrint('Creating user-generated quiz: $title');
      final result = await api.createUgcQuiz(data);
      return storedCreatedUgcItem(result);
    } catch (e) {
      debugPrint('Error creating user-generated quiz: $e');
      return null;
    }
  }

  /// Create a user-generated story
  Future<Map<String, dynamic>?> createStory({
    required String language,
    required String title,
    required String story,
    String? theme,
    List<String>? vocabulary,
  }) async {
    try {
      final user = _ref.read(userProvider);
      if (user == null) throw Exception('User not logged in');

      final api = _ref.read(apiProvider.notifier);
      final data = {
        'language': language,
        'title': title,
        'story': story,
        'theme': theme,
        'vocabulary': vocabulary ?? [],
        'author_id': user.id,
        'type': 'user_generated',
      };

      debugPrint('Creating user-generated story: $title');
      final result = await api.createUgcStory(data);
      return storedCreatedUgcItem(result);
    } catch (e) {
      debugPrint('Error creating user-generated story: $e');
      return null;
    }
  }

  /// Share content with other users
  Future<bool> shareContent({
    required String contentId,
    required String contentType, // 'lesson', 'quiz', 'story'
    List<String>? userIds, // Specific users, or null for public
  }) async {
    try {
      final user = _ref.read(userProvider);
      if (user == null) throw Exception('User not logged in');
      if (contentId.trim().isEmpty || contentType.trim().isEmpty) {
        return false;
      }

      final api = _ref.read(apiProvider.notifier);
      final success = await api.shareUgcContent(
        contentId: contentId,
        contentType: contentType,
        userIds: userIds,
      );

      debugPrint('Sharing content: $contentId - ${success ? "Success" : "Failed"}');
      return success;
    } catch (e) {
      debugPrint('Error sharing content: $e');
      return false;
    }
  }

  /// Get user-generated content. Throws on transport or malformed payloads.
  Future<List<Map<String, dynamic>>> getUserContent({
    String? language,
    String? contentType,
    String? authorId,
  }) async {
    final dio = _ref.read(client);
    debugPrint('Fetching user-generated content');

    final queryParams = <String, String>{};
    if (language != null) queryParams['language'] = language;
    if (contentType != null) queryParams['type'] = contentType;
    final queryString = queryParams.isEmpty
        ? ''
        : '?${queryParams.entries.map((e) => '${e.key}=${e.value}').join('&')}';

    final res = await dio.get(
      ApiContract.url('$apiUserContentBase$queryString'),
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to load user content: ${res.statusCode}');
    }

    final parsed = parseStoredUgcContentPayload(res.data);
    if (parsed == null) {
      throw const FormatException('Malformed user content payload');
    }

    if (authorId != null) {
      return parsed.where((item) => item['author_id'] == authorId).toList();
    }

    return parsed;
  }

  /// Rate user-generated content
  Future<bool> rateContent({
    required String contentId,
    required int rating, // 1-5
    String? review,
  }) async {
    try {
      final user = _ref.read(userProvider);
      if (user == null) throw Exception('User not logged in');

      final api = _ref.read(apiProvider.notifier);
      debugPrint('Rating content: $contentId with $rating stars');

      final success = await api.rateUgcContent(
        contentId: contentId,
        rating: rating,
        review: review,
      );

      return success;
    } catch (e) {
      debugPrint('Error rating content: $e');
      return false;
    }
  }
}

final userGeneratedContentServiceProvider = Provider<UserGeneratedContentService>((ref) {
  return UserGeneratedContentService(ref);
});
