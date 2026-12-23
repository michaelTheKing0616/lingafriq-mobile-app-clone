/// Server-backed checks for revived chat, family, and Plus.
///
/// Callers pass the HTTP functions. A missing or failed server result never
/// becomes a success, a child list, or a Plus entitlement.

import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

typedef SocialGet = Future<Map<String, dynamic>> Function(String path);
typedef SocialPost =
    Future<Map<String, dynamic>> Function(
      String path,
      Map<String, dynamic> body,
    );

/// Age band the server reports. Unknown and minor stay locked.
enum SocialAgeBand { adult, minor, unknown }

/// P-037: unknown age is a minor. Adult chat tools may offer a DM only to a
/// proven adult peer.
bool revivedAdultMayOfferDirectMessage({
  required SocialAgeBand viewer,
  required SocialAgeBand peer,
}) {
  return viewer == SocialAgeBand.adult && peer == SocialAgeBand.adult;
}

SocialAgeBand socialAgeBandFromPeer(Map<String, dynamic>? peer) {
  final String band =
      peer?['age_band']?.toString().trim().toLowerCase() ??
      peer?['ageBand']?.toString().trim().toLowerCase() ??
      peer?['band']?.toString().trim().toLowerCase() ??
      '';
  return switch (band) {
    'adult' => SocialAgeBand.adult,
    'minor' || 'child' || 'teen' => SocialAgeBand.minor,
    _ => SocialAgeBand.unknown,
  };
}

class SocialAgeGate {
  const SocialAgeGate({required this.band, this.message});

  final SocialAgeBand band;
  final String? message;

  bool get allowsChat => band == SocialAgeBand.adult;
}

class SafetyActionResult {
  const SafetyActionResult._({required this.accepted, required this.message});

  const SafetyActionResult.accepted(String message)
    : this._(accepted: true, message: message);

  const SafetyActionResult.retry(String message)
    : this._(accepted: false, message: message);

  final bool accepted;
  final String message;
}

/// One stored moderation-queue row. A row without a stored id and message
/// text is omitted. A missing sender name stays unlabeled.
class ModerationQueueItem {
  const ModerationQueueItem({
    required this.id,
    required this.text,
    this.senderName,
    this.senderId,
    this.roomId,
  });

  final String id;
  final String text;
  final String? senderName;

  /// Stored sender id. Steward mute and timeout act on it; null hides them.
  final String? senderId;

  /// Stored room id, used for room slow mode.
  final String? roomId;
}

class ModerationAccess {
  const ModerationAccess({
    required this.isModerator,
    this.denial,
    this.queue,
  });

  final bool isModerator;
  final String? denial;

  /// Null when the server did not store a queue list. An empty list is a
  /// stored empty queue. Non-moderators never receive queue rows.
  final List<ModerationQueueItem>? queue;
}

/// One linked child on the family dashboard. A missing stored name stays null.
class FamilyChildRow {
  const FamilyChildRow({this.name});

  final String? name;
}

class FamilyDashboardData {
  const FamilyDashboardData({
    required this.isGuardian,
    required this.childLabels,
    required this.approvalLabels,
    this.children = const <FamilyChildRow>[],
    this.denial,
  });

  final bool isGuardian;

  /// Stored child names only. Unnamed linked children stay off this list.
  final List<String> childLabels;
  final List<String> approvalLabels;

  /// Every stored linked child, including rows whose name was not stored.
  final List<FamilyChildRow> children;
  final String? denial;
}

class PlusEntitlement {
  const PlusEntitlement({
    required this.storeConfigured,
    required this.serverConfirmed,
    this.message,
  });

  /// The store key is missing. No purchase may start.
  final bool storeConfigured;

  /// True only when the server says the entitlement is confirmed.
  final bool serverConfirmed;
  final String? message;

  bool get canPurchase => storeConfigured && !serverConfirmed;
}

/// Placeholder ids used by unnamed routes. Acceptance is never stored for them.
const Set<String> kChatWelcomePlaceholderUserIds = <String>{
  'route',
  'local',
  'unknown',
};

/// Signed-in learner id for the chat guidelines pledge.
///
/// Returns null when the profile is missing or the id is a route placeholder.
String? signedInChatWelcomeUserId(Object? rawId) {
  if (rawId == null) return null;
  final String id = rawId.toString().trim();
  if (id.isEmpty || kChatWelcomePlaceholderUserIds.contains(id)) {
    return null;
  }
  return id;
}

class ChatWelcomeStore {
  ChatWelcomeStore({this.persist = true});

  /// Production store shared by Global Chat and the village welcome route.
  static final ChatWelcomeStore shared = ChatWelcomeStore();

  static const String prefsKey = 'chat_welcome_accepted_user_ids';

  /// When false, acceptance stays in this instance only.
  final bool persist;

  final Set<String> _accepted = <String>{};
  Future<void>? _loading;

  /// Hydrate from disk. Safe to call more than once.
  Future<void> load() {
    return _loading ??= _load();
  }

  Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 2),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _load() async {
    if (!persist) return;
    final SharedPreferences? prefs = await _prefs();
    if (prefs == null) return;
    final List<String> stored =
        prefs.getStringList(prefsKey) ?? const <String>[];
    for (final String raw in stored) {
      final String? id = signedInChatWelcomeUserId(raw);
      if (id != null) _accepted.add(id);
    }
  }

  bool hasAccepted(String userId) {
    final String? id = signedInChatWelcomeUserId(userId);
    if (id == null) return false;
    return _accepted.contains(id);
  }

  void accept(String userId) {
    final String? id = signedInChatWelcomeUserId(userId);
    if (id == null) return;
    _accepted.add(id);
    if (persist) {
      unawaited(_persist());
    }
  }

  /// Writes the current acceptance set to disk.
  Future<void> flush() async {
    if (!persist) return;
    await _persist();
  }

  Future<void> _persist() async {
    final SharedPreferences? prefs = await _prefs();
    if (prefs == null) return;
    try {
      final List<String> stored =
          prefs.getStringList(prefsKey) ?? const <String>[];
      for (final String raw in stored) {
        final String? id = signedInChatWelcomeUserId(raw);
        if (id != null) _accepted.add(id);
      }
      await prefs.setStringList(prefsKey, _accepted.toList(growable: false));
    } catch (_) {
      // Memory still holds the pledge for this process.
    }
  }

  /// Clears memory and disk. Tests call this between cases.
  Future<void> reset() async {
    _accepted.clear();
    _loading = null;
    if (!persist) return;
    final SharedPreferences? prefs = await _prefs();
    if (prefs == null) return;
    try {
      await prefs.remove(prefsKey);
    } catch (_) {}
  }
}

SocialAgeGate ageGateFromJson(Map<String, dynamic> json) {
  final String band = json['band']?.toString().trim().toLowerCase() ?? '';
  final SocialAgeBand parsed = switch (band) {
    'adult' => SocialAgeBand.adult,
    'minor' => SocialAgeBand.minor,
    _ => SocialAgeBand.unknown,
  };
  if (json['ok'] != true) {
    return SocialAgeGate(
      band: SocialAgeBand.unknown,
      message: json['message']?.toString(),
    );
  }
  return SocialAgeGate(band: parsed, message: json['message']?.toString());
}

SafetyActionResult safetyActionFromJson(
  Map<String, dynamic> json, {
  required String successMessage,
  required String failureMessage,
}) {
  final bool accepted = json['ok'] == true || json['accepted'] == true;
  if (!accepted) return SafetyActionResult.retry(failureMessage);
  return SafetyActionResult.accepted(successMessage);
}

ModerationAccess moderationFromJson(
  Map<String, dynamic> json, {
  required String denial,
}) {
  final bool allowed = json['ok'] == true && json['moderator'] == true;
  if (!allowed) {
    return ModerationAccess(isModerator: false, denial: denial);
  }
  return ModerationAccess(
    isModerator: true,
    queue: moderationQueueFromJson(json),
  );
}

/// Reads a stored queue list from [json]. Returns null when no queue field
/// was stored. Throws when a stored queue field is not a list.
List<ModerationQueueItem>? moderationQueueFromJson(Map<String, dynamic> json) {
  const List<String> keys = <String>[
    'queue',
    'items',
    'reports',
    'flagged',
    'messages',
  ];
  Object? raw;
  bool found = false;
  for (final String key in keys) {
    if (json.containsKey(key)) {
      raw = json[key];
      found = true;
      break;
    }
  }
  if (!found) return null;
  if (raw is! List) {
    throw const SocialRequestException('The server did not return a result.');
  }
  final List<ModerationQueueItem> rows = <ModerationQueueItem>[];
  for (final Object? entry in raw) {
    if (entry is! Map) continue;
    final Map<dynamic, dynamic> row = entry;
    final String? id = _storedModerationText(
      row['id'] ?? row['_id'] ?? row['message_id'] ?? row['messageId'],
    );
    final String? text = _storedModerationText(
      row['text'] ?? row['message'] ?? row['body'] ?? row['content'],
    );
    if (id == null || text == null) continue;
    rows.add(
      ModerationQueueItem(
        id: id,
        text: text,
        senderName: _storedSenderName(row),
        senderId: _storedModerationText(row['sender_id'] ?? row['senderId']),
        roomId: _storedModerationText(row['room_id'] ?? row['roomId']),
      ),
    );
  }
  return rows;
}

String? _storedModerationText(Object? raw) {
  if (raw == null) return null;
  final String text = raw.toString().trim();
  if (text.isEmpty) return null;
  return text;
}

String? _storedSenderName(Map<dynamic, dynamic> row) {
  final String? direct = _storedModerationText(
    row['sender_name'] ?? row['senderName'] ?? row['username'],
  );
  if (direct != null) return direct;
  final Object? sender = row['sender'];
  if (sender is Map) {
    return _storedModerationText(
      sender['username'] ??
          sender['name'] ??
          sender['display_name'] ??
          sender['displayName'] ??
          sender['sender_name'],
    );
  }
  return null;
}

FamilyDashboardData familyFromJson(Map<String, dynamic> json) {
  if (json['ok'] == false || json['guardian'] == false) {
    return FamilyDashboardData(
      isGuardian: false,
      childLabels: const <String>[],
      approvalLabels: const <String>[],
      denial: json['message']?.toString(),
    );
  }
  if (json['ok'] != true) {
    throw const SocialRequestException('The server did not return a result.');
  }

  final bool revivedGuardian = json['guardian'] == true;
  final bool liveHub = json['links'] is List;
  if (!revivedGuardian && !liveHub) {
    throw const SocialRequestException('The server did not return a result.');
  }

  final List<FamilyChildRow> children = revivedGuardian
      ? _familyChildren(json['children'], revived: true)
      : _familyChildren(json['links'], revived: false);
  final List<String> approvals = json.containsKey('approvals')
      ? _familyApprovalLabels(json['approvals'])
      : json.containsKey('requests')
      ? _familyApprovalLabels(json['requests'])
      : const <String>[];
  return FamilyDashboardData(
    isGuardian: true,
    children: children,
    childLabels: children
        .map((FamilyChildRow row) => row.name)
        .whereType<String>()
        .toList(growable: false),
    approvalLabels: approvals,
  );
}

List<FamilyChildRow> _familyChildren(Object? raw, {required bool revived}) {
  if (raw is! List) {
    throw const SocialRequestException('The server did not return a result.');
  }
  final List<FamilyChildRow> rows = <FamilyChildRow>[];
  for (final Object? entry in raw) {
    if (entry is! Map) continue;
    final Map<dynamic, dynamic> row = entry;
    if (!revived) {
      final Object? rawId = row['child_user_id'];
      final int? id = rawId is num
          ? rawId.toInt()
          : int.tryParse(rawId?.toString() ?? '');
      if (id == null || id <= 0) continue;
    }
    rows.add(FamilyChildRow(name: _familyChildName(row, revived: revived)));
  }
  return rows;
}

String? _familyChildName(Map<dynamic, dynamic> row, {required bool revived}) {
  if (revived) {
    return _storedModerationText(
      row['label'] ?? row['child_name'] ?? row['childName'] ?? row['name'],
    );
  }
  return _storedModerationText(
    row['child_name'] ?? row['childName'] ?? row['label'] ?? row['name'],
  );
}

List<String> _familyApprovalLabels(Object? raw) {
  if (raw is! List) {
    throw const SocialRequestException('The server did not return a result.');
  }
  final List<String> labels = <String>[];
  for (final Object? entry in raw) {
    if (entry is! Map) continue;
    final String? label = _storedModerationText(
      entry['label'] ?? entry['group_name'] ?? entry['groupName'],
    );
    if (label != null) labels.add(label);
  }
  return labels;
}

PlusEntitlement plusFromJson(
  Map<String, dynamic> json, {
  required bool storeConfigured,
}) {
  if (!storeConfigured) {
    return const PlusEntitlement(
      storeConfigured: false,
      serverConfirmed: false,
    );
  }
  final bool confirmed =
      json['ok'] == true &&
      json['entitled'] == true &&
      json['source'] == 'server';
  return PlusEntitlement(
    storeConfigured: true,
    serverConfirmed: confirmed,
    message: json['message']?.toString(),
  );
}

List<String> _labels(Object? raw) {
  if (raw is! List) return const <String>[];
  return raw
      .whereType<Map>()
      .map((Map row) => row['label']?.toString().trim() ?? '')
      .where((String label) => label.isNotEmpty)
      .toList(growable: false);
}

/// Live calls. Tests pass their own [get] and [post].
class RevivedSocialClient {
  const RevivedSocialClient({required this.get, required this.post});

  final SocialGet get;
  final SocialPost post;

  Future<SocialAgeGate> readAgeGate() async {
    return ageGateFromJson(await get('/api/safety/age-gate'));
  }

  Future<SafetyActionResult> block(
    String userId, {
    required String successMessage,
    required String failureMessage,
  }) async {
    final Map<String, dynamic> json = await post('/safety/block', {
      'targetUserId': userId,
    });
    return safetyActionFromJson(
      json,
      successMessage: successMessage,
      failureMessage: failureMessage,
    );
  }

  Future<SafetyActionResult> report(
    String userId, {
    required String successMessage,
    required String failureMessage,
  }) async {
    final Map<String, dynamic> json = await post('/safety/reports', {
      'targetType': 'user',
      'targetId': userId,
      'reason': 'other',
    });
    return safetyActionFromJson(
      json,
      successMessage: successMessage,
      failureMessage: failureMessage,
    );
  }

  /// Steward mute of the stored sender. True only when the server confirms.
  Future<bool> stewardMute(String targetUserId) async {
    final Map<String, dynamic> json = await post(
      '/chat/moderation/mute',
      <String, dynamic>{'target_user_id': targetUserId},
    );
    return json['ok'] == true && json['sanction'] is Map;
  }

  /// Steward timeout of the stored sender for [minutes]. True only when confirmed.
  Future<bool> stewardTimeout(String targetUserId, {int minutes = 60}) async {
    final Map<String, dynamic> json = await post(
      '/chat/moderation/timeout',
      <String, dynamic>{
        'target_user_id': targetUserId,
        'duration_minutes': minutes,
      },
    );
    return json['ok'] == true && json['sanction'] is Map;
  }

  /// P-186: steward escalation of a queued message to staff. True only when the
  /// server returns the stored escalation.
  Future<bool> stewardEscalate(String messageId) async {
    final Map<String, dynamic> json = await post(
      '/chat/moderation/escalate',
      <String, dynamic>{'message_id': messageId},
    );
    return json['ok'] == true && json['escalation'] is Map;
  }

  /// Sets room slow mode to [seconds] (0 turns it off). True only when the
  /// server echoes the stored value.
  Future<bool> stewardSlowMode(String roomId, int seconds) async {
    final Map<String, dynamic> json = await post(
      '/chat/moderation/slow-mode',
      <String, dynamic>{'room_id': roomId, 'seconds': seconds},
    );
    return json['ok'] == true && json['seconds'] == seconds;
  }

  Future<ModerationAccess> readModeration({required String denial}) async {
    return moderationFromJson(
      await get('/chat/moderation/access'),
      denial: denial,
    );
  }

  Future<List<String>> searchChats(String query) async {
    final Map<String, dynamic> json = await get(
      '/chat/search?q=${Uri.encodeQueryComponent(query)}',
    );
    if (json['ok'] != true) {
      throw SocialRequestException(json['message']?.toString());
    }
    return _labels(json['messages']);
  }

  Future<FamilyDashboardData> readFamily() async {
    return familyFromJson(await get('/api/v2/guardian/hub'));
  }

  Future<PlusEntitlement> confirmPlus({required bool storeConfigured}) async {
    if (!storeConfigured) {
      return const PlusEntitlement(
        storeConfigured: false,
        serverConfirmed: false,
      );
    }
    return plusFromJson(
      await post('/api/billing/entitlement', const <String, dynamic>{}),
      storeConfigured: true,
    );
  }
}

class SocialRequestException implements Exception {
  const SocialRequestException(this.message);

  final String? message;
}

/// Used when a screen is opened without a server client. It does not pretend
/// the server accepted anything.
RevivedSocialClient offlineSocialClient() {
  Future<Map<String, dynamic>> fail(String path, [Map<String, dynamic>? body]) {
    throw const SocialRequestException('The server did not return a result.');
  }

  return RevivedSocialClient(
    get: fail,
    post: (String path, Map<String, dynamic> body) => fail(path, body),
  );
}
