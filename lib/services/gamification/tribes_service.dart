import 'package:dio/dio.dart';
import 'package:lingafriq/config/api_contract.dart';

/// Thrown when a classroom tribe is joined through [TribesService.joinTribe]
/// instead of the classroom-code path.
class ClassroomJoinDenied implements Exception {
  const ClassroomJoinDenied(this.message);

  final String message;

  /// Honest copy for the learner's stored age band. Under-13 still needs the
  /// existing guardian consent path; unknown age stays blocked.
  factory ClassroomJoinDenied.forAgeBand(String? ageBand) {
    switch (classroomTribeJoinGate(ageBand)) {
      case TribeClassroomJoinGate.guardianConsent:
        return const ClassroomJoinDenied(
          'A parent or guardian must approve classroom join. Open Family Hub to continue.',
        );
      case TribeClassroomJoinGate.denied:
        return const ClassroomJoinDenied(
          'Classroom join is blocked until age is confirmed.',
        );
      case TribeClassroomJoinGate.allowCodePath:
        return const ClassroomJoinDenied(
          'This is a classroom. Join with a class code.',
        );
    }
  }

  @override
  String toString() => message;
}

/// Who may start a classroom join, from the stored registration age band.
enum TribeClassroomJoinGate { allowCodePath, guardianConsent, denied }

/// Adults and teens may use the classroom-code path. Under-13 needs a guardian.
/// Unknown or missing age stays blocked. Matches classroomAgeAccess.
TribeClassroomJoinGate classroomTribeJoinGate(String? ageBand) {
  final String band = ageBand?.trim().toLowerCase() ?? '';
  if (band == 'adult' || band == 'teen') {
    return TribeClassroomJoinGate.allowCodePath;
  }
  if (band == 'child') return TribeClassroomJoinGate.guardianConsent;
  return TribeClassroomJoinGate.denied;
}

/// True when the tribe payload is a classroom (kids or otherwise).
bool tribeIsClassroom(Map<String, dynamic> tribe) {
  final Object? flag = tribe['is_classroom'] ?? tribe['isClassroom'];
  if (flag == true || flag == 'true' || flag == 1) return true;
  final Object? code = tribe['classroom_code'] ?? tribe['classroomCode'];
  return code is String && code.trim().isNotEmpty;
}

/// Unwraps `{ data: { ...tribe } }` or a bare tribe map.
Map<String, dynamic> tribePayload(dynamic raw) {
  if (raw is! Map) return <String, dynamic>{};
  final Map<String, dynamic> map = Map<String, dynamic>.from(raw);
  final Object? data = map['data'];
  if (data is Map) return Map<String, dynamic>.from(data);
  return map;
}

class TribesService {
  final Dio _dio;

  TribesService(this._dio);

  /// Create a new tribe
  Future<Map<String, dynamic>> createTribe({
    required String name,
    required String languageTag,
    String? description,
    String? emblemUrl,
  }) async {
    try {
      final response = await _dio.post(
        ApiContract.url(ApiContract.tribes.list),
        data: {
          'name': name,
          'language_tag': languageTag,
          'description': description,
          'emblem_url': emblemUrl,
        },
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// Get tribe details
  Future<Map<String, dynamic>> getTribe(String tribeId) async {
    try {
      final response = await _dio
          .get(ApiContract.url(ApiContract.tribes.details(tribeId)));
      final dynamic data = response.data;
      if (data is Map<String, dynamic>) return data;
      if (data is Map) return Map<String, dynamic>.from(data);
      return <String, dynamic>{};
    } catch (e) {
      rethrow;
    }
  }

  /// Join a tribe.
  ///
  /// Classroom tribes are refused here. Learners must use the existing
  /// classroom-code path, and only when [classroomTribeJoinGate] allows it.
  /// [ageBand] is the stored registration band; this method does not invent
  /// a new age source. The server must still reject classroom joins on
  /// POST /api/tribes/:id/join.
  Future<void> joinTribe(String tribeId, {String? ageBand}) async {
    try {
      final Map<String, dynamic> details = tribePayload(await getTribe(tribeId));
      if (details.isEmpty) {
        throw const ClassroomJoinDenied(
          'Could not confirm this tribe is safe to join. Try again.',
        );
      }
      if (tribeIsClassroom(details)) {
        throw ClassroomJoinDenied.forAgeBand(ageBand);
      }
      await _dio.post(ApiContract.url(ApiContract.tribes.join(tribeId)));
    } catch (e) {
      rethrow;
    }
  }

  /// Leave a tribe
  Future<void> leaveTribe(String tribeId) async {
    try {
      await _dio.post(ApiContract.url(ApiContract.tribes.leave(tribeId)));
    } catch (e) {
      rethrow;
    }
  }

  /// Get tribe activity
  Future<List<dynamic>> getTribeActivity(String tribeId) async {
    try {
      final response = await _dio
          .get(ApiContract.url(ApiContract.tribes.activity(tribeId)));
      return response.data['activities'] ?? [];
    } catch (e) {
      rethrow;
    }
  }

  /// Deposit XP to tribe
  Future<void> depositXP(String tribeId, int amount) async {
    try {
      await _dio.post(
        ApiContract.url(ApiContract.tribes.depositXp(tribeId)),
        data: {'amount': amount},
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Get all available tribes. Set [includeClassrooms] to list classroom tribes (Stitch lobby).
  Future<List<Map<String, dynamic>>> getAllTribes({
    String? languageTag,
    bool includeClassrooms = false,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (languageTag != null) {
        queryParams['language_tag'] = languageTag;
      }
      if (includeClassrooms) {
        queryParams['include_classrooms'] = 'true';
      }

      final response = await _dio.get(
        ApiContract.url(ApiContract.tribes.list),
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );
      
      if (response.data['success'] == true && response.data['data'] != null) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  /// Get user's tribes (tribes the user is a member of)
  Future<List<Map<String, dynamic>>> getUserTribes(String userId) async {
    try {
      // Preferred: fetch memberships for the authenticated user (server derives user id from JWT).
      final response = await _dio.get(ApiContract.url(ApiContract.tribes.me));
      if (response.data is Map &&
          (response.data['success'] == true || response.statusCode == 200) &&
          response.data['data'] != null) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
      // Backward compatible: if server returns a raw list.
      if (response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  /// Get classroom progress for a tribe
  Future<Map<String, dynamic>> getClassroomProgress(String tribeId) async {
    try {
      final response = await _dio.get(
        ApiContract.url(ApiContract.tribes.classroomProgress(tribeId)),
      );
      return response.data is Map ? Map<String, dynamic>.from(response.data) : {};
    } catch (e) {
      rethrow;
    }
  }
}

