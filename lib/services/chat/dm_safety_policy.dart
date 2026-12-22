// Client DM and quote guards for P-037 and P-038.
// Unknown or missing age is a minor. An open direct message is offered only
// when both people are proven adults. A reply or quote may target a message
// from another room only when that message does not expose a room id.

/// Coarse age used for DM offers. Missing values stay [unknown].
enum DmAgeBand { adult, minor, unknown }

const int kDmAdultAgeYears = 18;

/// Conservative age from birth year only (birthday treated as not yet reached).
int? conservativeAgeFromBirthYear(int birthYear, {int? nowYear}) {
  final int year = nowYear ?? DateTime.now().year;
  if (birthYear < 1900 || birthYear > year) return null;
  final int age = year - birthYear - 1;
  if (age < 0) return null;
  return age;
}

DmAgeBand dmAgeBandFromRaw(Object? raw) {
  final String value = raw?.toString().trim().toLowerCase() ?? '';
  switch (value) {
    case 'adult':
      return DmAgeBand.adult;
    case 'child':
    case 'teen':
    case 'minor':
      return DmAgeBand.minor;
    default:
      return DmAgeBand.unknown;
  }
}

/// Reads a coarse band from a user, contact, or search row.
///
/// Unknown stays unknown. Callers that gate DMs must treat unknown as minor.
DmAgeBand dmAgeBandFromMap(Map<dynamic, dynamic>? data, {int? nowYear}) {
  if (data == null) return DmAgeBand.unknown;

  final DmAgeBand fromBand = dmAgeBandFromRaw(
    data['age_band'] ?? data['ageBand'] ?? data['age_category'] ?? data['band'],
  );
  if (fromBand != DmAgeBand.unknown) return fromBand;

  if (data['is_minor'] == true || data['isMinor'] == true) {
    return DmAgeBand.minor;
  }

  final Object? birthRaw = data['birth_year'] ?? data['birthYear'];
  final int? birthYear = birthRaw is num
      ? birthRaw.toInt()
      : int.tryParse(birthRaw?.toString() ?? '');
  if (birthYear != null) {
    final int? age = conservativeAgeFromBirthYear(birthYear, nowYear: nowYear);
    if (age == null) return DmAgeBand.unknown;
    return age >= kDmAdultAgeYears ? DmAgeBand.adult : DmAgeBand.minor;
  }

  if (data['is_adult'] == true || data['isAdult'] == true) {
    return DmAgeBand.adult;
  }
  return DmAgeBand.unknown;
}

/// Unknown age is a minor until the peer is proven adult.
bool dmAgeIsMinorOrUnknown(DmAgeBand band) => band != DmAgeBand.adult;

/// Open DMs are offered only between two proven adults.
bool mayOfferDirectMessage({
  required DmAgeBand viewer,
  required DmAgeBand peer,
}) {
  return viewer == DmAgeBand.adult && peer == DmAgeBand.adult;
}

String? roomIdFromMessageMap(Map<dynamic, dynamic>? data) {
  if (data == null) return null;
  for (final String key in <String>['room_id', 'roomId', 'room']) {
    final String value = data[key]?.toString().trim() ?? '';
    if (value.isNotEmpty) return value;
  }
  return null;
}

/// When the quoted message exposes a room id, it must match [currentRoomId].
bool replyAllowedInRoom({
  required String? currentRoomId,
  required String? quotedRoomId,
}) {
  final String quoted = quotedRoomId?.trim() ?? '';
  if (quoted.isEmpty) return true;
  final String current = currentRoomId?.trim() ?? '';
  if (current.isEmpty) return false;
  return quoted == current;
}

/// Drops a reply id that would quote a message from another visible room.
String? sanitizedReplyToId({
  required String? replyToId,
  required String? currentRoomId,
  required String? quotedRoomId,
}) {
  final String id = replyToId?.trim() ?? '';
  if (id.isEmpty) return null;
  if (!replyAllowedInRoom(
    currentRoomId: currentRoomId,
    quotedRoomId: quotedRoomId,
  )) {
    return null;
  }
  return id;
}
