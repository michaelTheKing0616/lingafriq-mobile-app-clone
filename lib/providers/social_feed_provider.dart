import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';

/// When true, loadFeed skips API call and keeps empty state (for tests).
@visibleForTesting
bool kSocialFeedSkipApi = false;

class SocialFeedState {
  final List<SocialFeedItem> items;
  final bool hasLoadFailed;

  const SocialFeedState({
    this.items = const <SocialFeedItem>[],
    this.hasLoadFailed = false,
  });
}

class SocialFeedNotifier extends Notifier<SocialFeedState> {
  @override
  SocialFeedState build() {
    _setupSocketListeners();
    return const SocialFeedState();
  }

  void _setupSocketListeners() {
    // Listen for real-time feed updates via Socket.io
    // This would be implemented based on your socket setup
  }

  Future<void> loadFeed() async {
    if (kSocialFeedSkipApi) return;
    try {
      final response = await ApiService.get(
        ApiContract.url('/api/social/feed'),
        queryParameters: {'limit': 50},
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data is Map && data['feed'] is List) {
          state = SocialFeedState(
            items: (data['feed'] as List)
                .map((item) => SocialFeedItem.fromJson(_asStringKeyedMap(item)))
                .toList(),
          );
          return;
        }
        if (data is List) {
          state = SocialFeedState(
            items: data
                .map((item) => SocialFeedItem.fromJson(_asStringKeyedMap(item)))
                .toList(),
          );
          return;
        }
      }
      state = const SocialFeedState(hasLoadFailed: true);
    } catch (e) {
      logger.error('Error loading social feed', tag: 'social_feed', error: e);
      state = const SocialFeedState(hasLoadFailed: true);
    }
  }

  void addFeedItem(SocialFeedItem item) {
    state = SocialFeedState(
      items: [item, ...state.items],
      hasLoadFailed: state.hasLoadFailed,
    );
  }
}

final socialFeedProvider =
    NotifierProvider<SocialFeedNotifier, SocialFeedState>(
  () => SocialFeedNotifier(),
);

class SocialFeedItem {
  final String id;
  final String? type;
  final String userId;
  final String? userName;
  final String? details;
  final DateTime? timestamp;
  final Map<String, dynamic>? metadata;

  SocialFeedItem({
    required this.id,
    this.type,
    required this.userId,
    this.userName,
    this.details,
    this.timestamp,
    this.metadata,
  });

  factory SocialFeedItem.fromJson(Map<String, dynamic> json) {
    return SocialFeedItem(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      type: _storedPresent(json, const ['type']),
      userId: json['userId']?.toString() ?? json['user_id']?.toString() ?? '',
      userName: _storedPresent(json, const ['userName', 'username']),
      details: _storedPresent(json, const ['details']),
      timestamp: _storedTimestamp(json['timestamp']),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }
}

Map<String, dynamic> _asStringKeyedMap(Object? item) {
  if (item is Map<String, dynamic>) return item;
  if (item is Map) return Map<String, dynamic>.from(item);
  throw const FormatException('Social feed row is not a map');
}

/// Returns a stored field when the key is present, including empty-looking values.
String? _storedPresent(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    if (!json.containsKey(key) || json[key] == null) continue;
    return json[key].toString();
  }
  return null;
}

DateTime? _storedTimestamp(Object? raw) {
  if (raw == null) return null;
  return DateTime.tryParse(raw.toString());
}
