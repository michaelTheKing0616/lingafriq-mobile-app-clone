import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

const _preferred = [
  'Africa/Lagos',
  'Africa/Accra',
  'Africa/Nairobi',
  'Africa/Johannesburg',
  'Africa/Cairo',
  'Europe/London',
  'Europe/Paris',
  'America/New_York',
  'America/Chicago',
  'America/Denver',
  'America/Los_Angeles',
];

/// Loads the time zone database once and points `tz.local` at the device.
/// Without it `tz.local` throws and every reminder would fire in UTC.
void ensureDeviceTimezone() {
  if (!tz.timeZoneDatabase.isInitialized) tz_data.initializeTimeZones();
  if (tz.local.name == tz.UTC.name) {
    tz.setLocalLocation(matchDeviceTimezone(DateTime.now()));
  }
}

/// A zone whose offsets over the coming year match [offsetAt], which
/// defaults to the device clock. Falls back to UTC.
tz.Location matchDeviceTimezone(
  DateTime from, {
  Duration Function(DateTime)? offsetAt,
}) {
  final offset = offsetAt ?? (DateTime t) => t.toLocal().timeZoneOffset;
  final probes = [
    for (var m = 0; m < 12; m++)
      DateTime.utc(from.year, from.month + m, 15, 12),
  ];
  final wanted = [for (final p in probes) offset(p).inMilliseconds];
  bool fits(tz.Location l) {
    for (var i = 0; i < probes.length; i++) {
      final at = probes[i].millisecondsSinceEpoch;
      if (l.timeZone(at).offset != wanted[i]) return false;
    }
    return true;
  }

  final all = tz.timeZoneDatabase.locations;
  for (final name in _preferred) {
    final l = all[name];
    if (l != null && fits(l)) return l;
  }
  for (final l in all.values) {
    if (l.name.contains('/') && !l.name.startsWith('Etc/') && fits(l)) {
      return l;
    }
  }
  return tz.UTC;
}
