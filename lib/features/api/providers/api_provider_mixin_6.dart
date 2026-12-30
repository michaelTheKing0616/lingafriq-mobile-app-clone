import 'dart:async';
import 'package:flutter/foundation.dart' show debugPrint;
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/utils/structured_logger.dart';

import 'package:lingafriq/features/api/providers/api_provider_mixin_5.dart';

mixin ApiProviderMixin6 on ApiProviderMixin5 {
  Future<Response?> getSocialAudioRooms({
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await ref.read(client).get(
        ApiContract.url(ApiContract.socialAudio.rooms),
        queryParameters: queryParameters,
      );
    } catch (e) {
      logger.error('Error getting social audio rooms', error: e);
      return null;
    }
  }

  /// Get social audio room by ID
  Future<Response?> getSocialAudioRoom(String roomId) async {
    try {
      return await ref.read(client).get(
        ApiContract.url(ApiContract.socialAudio.room(roomId)),
      );
    } catch (e) {
      logger.error('Error getting social audio room', error: e);
      return null;
    }
  }

  /// Create social audio room
  Future<Response?> createSocialAudioRoom(Map<String, dynamic> data) async {
    try {
      return await ref.read(client).post(
        ApiContract.url(ApiContract.socialAudio.rooms),
        data: data,
      );
    } catch (e) {
      logger.error('Error creating social audio room', error: e);
      return null;
    }
  }

  /// Join social audio room
  Future<Response?> joinSocialAudioRoom(String roomId, Map<String, dynamic> data) async {
    try {
      return await ref.read(client).post(
        ApiContract.url(ApiContract.socialAudio.roomJoin(roomId)),
        data: data,
      );
    } catch (e) {
      logger.error('Error joining social audio room', error: e);
      return null;
    }
  }

  /// Leave social audio room
  Future<Response?> leaveSocialAudioRoom(String roomId, Map<String, dynamic> data) async {
    try {
      return await ref.read(client).post(
        ApiContract.url(ApiContract.socialAudio.roomLeave(roomId)),
        data: data,
      );
    } catch (e) {
      logger.error('Error leaving social audio room', error: e);
      return null;
    }
  }

  /// Update social audio room status
  Future<Response?> updateSocialAudioRoomStatus(String roomId, Map<String, dynamic> data) async {
    try {
      return await ref.read(client).patch(
        ApiContract.url(ApiContract.socialAudio.roomStatus(roomId)),
        data: data,
      );
    } catch (e) {
      logger.error('Error updating social audio room status', error: e);
      return null;
    }
  }

  /// Get social audio room participants
  Future<Response?> getSocialAudioRoomParticipants(String roomId) async {
    try {
      return await ref.read(client).get(
        ApiContract.url(ApiContract.socialAudio.roomParticipants(roomId)),
      );
    } catch (e) {
      logger.error('Error getting social audio room participants', error: e);
      return null;
    }
  }

  /// Moderate social audio room
  Future<Response?> moderateSocialAudioRoom(String roomId, Map<String, dynamic> data) async {
    try {
      return await ref.read(client).post(
        ApiContract.url(ApiContract.socialAudio.roomModerate(roomId)),
        data: data,
      );
    } catch (e) {
      logger.error('Error moderating social audio room', error: e);
      return null;
    }
  }

  /// Follow user for social audio
  Future<Response?> followSocialAudioUser(String userId, Map<String, dynamic> data) async {
    try {
      return await ref.read(client).post(
        ApiContract.url(ApiContract.socialAudio.followUser(userId)),
        data: data,
      );
    } catch (e) {
      logger.error('Error following social audio user', error: e);
      return null;
    }
  }

  /// Unfollow user for social audio
  Future<Response?> unfollowSocialAudioUser(String userId, Map<String, dynamic> data) async {
    try {
      return await ref.read(client).delete(
        ApiContract.url(ApiContract.socialAudio.followUser(userId)),
        data: data,
      );
    } catch (e) {
      logger.error('Error unfollowing social audio user', error: e);
      return null;
    }
  }

  /// Get following list for social audio
  Future<Response?> getSocialAudioFollowingList(Map<String, dynamic>? queryParameters) async {
    try {
      return await ref.read(client).get(
        ApiContract.url(ApiContract.socialAudio.followingList),
        queryParameters: queryParameters,
      );
    } catch (e) {
      logger.error('Error getting social audio following list', error: e);
      return null;
    }
  }

  /// Get followers list for social audio
  Future<Response?> getSocialAudioFollowersList(Map<String, dynamic>? queryParameters) async {
    try {
      return await ref.read(client).get(
        ApiContract.url(ApiContract.socialAudio.followers),
        queryParameters: queryParameters,
      );
    } catch (e) {
      logger.error('Error getting social audio followers list', error: e);
      return null;
    }
  }

  /// Upload media file
  Future<Map<String, dynamic>?> uploadMedia(File file, {String? type, Map<String, dynamic>? metadata}) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
        if (type != null) 'type': type,
        if (metadata != null) ...metadata,
      });
      
      final res = await ref.read(client).post(
        ApiContract.url(ApiContract.media.upload),
        data: formData,
      );
      
      if (res.statusCode == 200 || res.statusCode == 201) {
        return res.data is Map ? Map<String, dynamic>.from(res.data) : {'id': res.data.toString()};
      }
      return null;
    } catch (e) {
      logger.error('Error uploading media', error: e);
      return null;
    }
  }

  /// Report a chat message
  Future<bool> reportChatMessage({required String messageId, String? reason, String? description}) async {
    try {
      final res = await ref.read(client).post(
        ApiContract.url(ApiContract.chat.report),
        data: {
          'messageId': messageId,
          if (reason != null) 'reason': reason,
          if (description != null) 'description': description,
        },
      );
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (e) {
      logger.error('Error reporting chat message', error: e);
      return false;
    }
  }

  /// Block a user
  Future<bool> blockUser(String userId) async {
    try {
      final res = await ref.read(client).post(
        ApiContract.url(ApiContract.social.connectionBlock),
        data: {'userId': userId},
      );
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (e) {
      logger.error('Error blocking user', error: e);
      return false;
    }
  }

  /// Quick pronunciation check
  Future<Map<String, dynamic>?> pronunciationQuick({
    required String text,
    required String language,
    String? audioUrl,
  }) async {
    try {
      final data = {
        'text': text,
        'language': language,
        if (audioUrl != null) 'audioUrl': audioUrl,
      };
      
      final res = await ref.read(client).post(
        ApiContract.url(ApiContract.games.pronunciationQuick),
        data: data,
      );
      
      if (res.statusCode == 200) {
        return res.data is Map ? Map<String, dynamic>.from(res.data) : null;
      }
      return null;
    } catch (e) {
      logger.error('Error checking pronunciation', error: e);
      return null;
    }
  }

  /// Submit game completion
  Future<bool> submitGameCompletion({
    required String gameType,
    required int languageId,
    required int points,
    required int score,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final res = await ref.read(client).post(
        ApiContract.url(ApiContract.games.complete),
        data: {
          'gameType': gameType,
          'languageId': languageId,
          'points': points,
          'score': score,
          if (metadata != null) ...metadata,
        },
      );
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (e) {
      logger.error('Error submitting game completion', error: e);
      return false;
    }
  }

  /// Fetch user's avatar configuration from the backend.
  /// Returns null if network fails (offline-safe).
  Future<Map<String, dynamic>?> getAvatarConfig() async {
    try {
      final res = await ref.read(client).get(
        ApiContract.url(ApiContract.avatar.config),
      );
      if (res.statusCode == 200 && res.data is Map) {
        final data = res.data;
        if (data['success'] == true && data['data'] is Map) {
          return Map<String, dynamic>.from(data['data']);
        }
        return Map<String, dynamic>.from(data);
      }
      return null;
    } catch (e) {
      debugPrint('Failed to fetch avatar config: $e');
      return null;
    }
  }

  /// Save user's avatar configuration to the backend.
  /// Returns true on success, false on failure (changes are kept locally).
  Future<bool> saveAvatarConfig(Map<String, dynamic> config) async {
    try {
      final res = await ref.read(client).put(
        ApiContract.url(ApiContract.avatar.config),
        data: config,
      );
      return res.statusCode == 200 && res.data?['success'] == true;
    } catch (e) {
      debugPrint('Failed to save avatar config: $e');
      return false;
    }
  }

  /// Unlock a premium avatar item (outfit, accessory, or hair style).
  /// Called when user purchases with cowries or earns through achievements.
  Future<Map<String, dynamic>?> unlockAvatarItem({
    required String itemType,
    required int itemId,
  }) async {
    try {
      final res = await ref.read(client).post(
        ApiContract.url(ApiContract.avatar.unlock),
        data: {'itemType': itemType, 'itemId': itemId},
      );
      if (res.statusCode == 200 && res.data?['success'] == true) {
        return Map<String, dynamic>.from(res.data['data']);
      }
      return null;
    } catch (e) {
      debugPrint('Failed to unlock avatar item: $e');
      return null;
    }
  }
}
