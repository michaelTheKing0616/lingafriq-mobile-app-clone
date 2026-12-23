import 'package:dio/dio.dart';
import 'package:lingafriq/config/api_contract.dart';

/// P-173/P-174: result of GET /api/villages/:lang/presence.
/// [ok] is false when the server did not return a valid presence payload.
class VillagePresenceResult {
  const VillagePresenceResult.failed()
      : ok = false,
        learners = const [],
        onlineCount = null;
  const VillagePresenceResult.loaded({
    required this.learners,
    required this.onlineCount,
  }) : ok = true;

  final bool ok;

  /// Rows exactly as the server returned them (server already applied sharing rules).
  final List<Map<String, dynamic>> learners;
  final int? onlineCount;

  /// Payload shaped for the village hub and map parsers.
  Map<String, dynamic> toPayload({String? languageCode}) => <String, dynamic>{
        if (languageCode != null) 'languageCode': languageCode,
        'learners': learners,
        'participants': learners,
        if (onlineCount != null) 'online_count': onlineCount,
      };
}

VillagePresenceResult parseVillagePresenceResponse(int? statusCode, dynamic body) {
  if (statusCode == null || statusCode < 200 || statusCode >= 300) {
    return const VillagePresenceResult.failed();
  }
  if (body is! Map) return const VillagePresenceResult.failed();
  final data = body['data'];
  if (data is! Map) return const VillagePresenceResult.failed();
  final rawLearners = data['learners'];
  if (rawLearners is! List) return const VillagePresenceResult.failed();
  final learners = rawLearners
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e))
      .toList(growable: false);
  final count = data['online_count'];
  return VillagePresenceResult.loaded(
    learners: learners,
    onlineCount: count is int ? count : (count is num ? count.toInt() : null),
  );
}

Future<VillagePresenceResult> fetchVillagePresence(Dio dio, String languageCode) async {
  final code = languageCode.trim().toLowerCase();
  if (code.isEmpty) return const VillagePresenceResult.failed();
  try {
    final res = await dio.get(ApiContract.url('/api/villages/$code/presence'));
    return parseVillagePresenceResponse(res.statusCode, res.data);
  } catch (_) {
    return const VillagePresenceResult.failed();
  }
}
