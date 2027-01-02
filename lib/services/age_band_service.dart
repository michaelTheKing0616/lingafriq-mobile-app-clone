import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Age bands shared with the minor gates (D11, P1-020).
enum AgeBand {
  child,
  teen,
  adult;

  static AgeBand? parse(Object? raw) {
    for (final b in values) {
      if (b.name == raw) return b;
    }
    return null;
  }

  bool get isMinor => this != adult;

  /// Reads a server tier such as `under_13`, `13_15` or `adult`.
  /// An unknown tier counts as a teen, so it never widens access.
  static AgeBand? fromTier(String? raw) {
    final tier = raw?.trim().toLowerCase().replaceAll('-', '_');
    if (tier == null || tier.isEmpty) return null;
    return switch (tier) {
      'adult' || '18_plus' => adult,
      'child' || 'under_13' || 'u13' => child,
      _ => teen,
    };
  }

  /// The stricter of two bands.
  AgeBand stricter(AgeBand other) => index <= other.index ? this : other;
}

enum AgeInputError { empty, malformed, future, tooEarly, retryBlocked }

/// Outcome of one age answer.
class AgeCheck {
  const AgeCheck.ok(AgeBand this.band) : error = null;
  const AgeCheck.invalid(AgeInputError this.error) : band = null;
  final AgeBand? band;
  final AgeInputError? error;
}

/// Turns a birth year into a band and keeps the raw year on the device.
class AgeBandService {
  AgeBandService(
    this._prefs, {
    this.countries = const [],
    DateTime Function()? now,
    Random? random,
  }) : _now = now ?? DateTime.now,
       _random = random ?? Random.secure();

  static const yearKey = 'registration_birth_year';
  static const bandKey = 'registration_age_band';
  static const categoryKey = 'age_category';
  static const guardianKey = 'needs_guardian_consent';
  static const saltKey = 'age_check_salt';
  static const lockKey = 'age_child_lock_at';
  static const serverKey = 'age_server_band';
  static const answeredKey = 'age_answered_band';
  static const keys = [
    yearKey,
    bandKey,
    categoryKey,
    guardianKey,
    saltKey,
    lockKey,
    serverKey,
    answeredKey,
  ];

  static const minYear = 1900;
  static const adultAge = 18;
  static const defaultChildThreshold = 13;
  static const childThresholdByCountry = {'DE': 16};
  static const retryLock = Duration(hours: 24);

  final SharedPreferences _prefs;
  final List<String> countries;
  final DateTime Function() _now;
  final Random _random;

  /// The strictest threshold among the device countries.
  int get childThreshold => countries.fold(
    defaultChildThreshold,
    (t, c) => max(t, childThresholdByCountry[c.toUpperCase()] ?? t),
  );

  /// D11 counts age as if this year's birthday has not happened.
  AgeBand bandFor(int year) {
    final age = _now().year - year - 1;
    if (age < childThreshold) return AgeBand.child;
    return age < adultAge ? AgeBand.teen : AgeBand.adult;
  }

  AgeCheck validate(String input) {
    final text = input.trim();
    if (text.isEmpty) return const AgeCheck.invalid(AgeInputError.empty);
    if (!RegExp(r'^\d{4}$').hasMatch(text)) {
      return const AgeCheck.invalid(AgeInputError.malformed);
    }
    final year = int.parse(text);
    if (year > _now().year) return const AgeCheck.invalid(AgeInputError.future);
    if (year < minYear) return const AgeCheck.invalid(AgeInputError.tooEarly);
    return AgeCheck.ok(bandFor(year));
  }

  int? get storedYear {
    final y = _prefs.get(yearKey);
    return y is int ? y : null;
  }

  /// Stored band, never wider than the stored year allows today or than
  /// the server decided.
  AgeBand? get storedBand {
    final local = answeredBand;
    final server = AgeBand.parse(_prefs.get(serverKey));
    if (server == null) return local;
    return local == null ? server : local.stricter(server);
  }

  /// The band from the answer given on this device.
  AgeBand? get answeredBand {
    final band = AgeBand.parse(
      _prefs.get(_prefs.containsKey(serverKey) ? answeredKey : bandKey),
    );
    final year = storedYear;
    if (year == null) return band;
    final computed = bandFor(year);
    if (band == null) return computed;
    // A child who has since grown past the threshold moves on.
    if (band == AgeBand.child && computed != AgeBand.child) return computed;
    return band.stricter(computed);
  }

  /// True while a child answer holds. P1-020 AC5 forbids widening access
  /// with a second answer, so the lock outlasts [retryLock] for as long as
  /// the stored year is still a child year.
  bool get isLocked {
    final year = storedYear;
    if (answeredBand == AgeBand.child &&
        (year == null || bandFor(year) == AgeBand.child)) {
      return true;
    }
    final at = _prefs.get(lockKey);
    if (at is! int) return false;
    final since = _now().difference(DateTime.fromMillisecondsSinceEpoch(at));
    return since < retryLock;
  }

  /// Validates and stores the answer. A child answer cannot be replaced.
  Future<AgeCheck> submit(String input) async {
    final check = validate(input);
    final band = check.band;
    if (band == null) return check;
    final year = int.parse(input.trim());
    if (isLocked && year != storedYear) {
      return const AgeCheck.invalid(AgeInputError.retryBlocked);
    }
    await _prefs.setInt(yearKey, year);
    final server = AgeBand.parse(_prefs.get(serverKey));
    final effective = server == null ? band : band.stricter(server);
    if (server != null) await _prefs.setString(answeredKey, band.name);
    await _prefs.setString(bandKey, effective.name);
    await _prefs.setString(categoryKey, effective.name);
    if (band == AgeBand.child) {
      await _prefs.setBool(guardianKey, true);
      if (_prefs.get(lockKey) is! int)
        await _prefs.setInt(lockKey, _now().millisecondsSinceEpoch);
    } else {
      if (effective != AgeBand.child) await _prefs.remove(guardianKey);
      await _prefs.remove(lockKey);
    }
    await ensureSalt();
    return check;
  }

  String? get _salt {
    final salt = _prefs.get(saltKey);
    return salt is String && salt.isNotEmpty ? salt : null;
  }

  /// Creates the salt for a stored year, including one answered in v1.
  Future<void> ensureSalt() async {
    if (_salt != null || storedYear == null) return;
    final salt = List.generate(16, (_) => _random.nextInt(256));
    await _prefs.setString(saltKey, base64UrlEncode(salt));
  }

  /// Applies the band the server assigned. It can only narrow access.
  /// Returns true when the effective band changed.
  Future<bool> applyServerBand(AgeBand server) async {
    final before = storedBand;
    final answered = answeredBand;
    if (answered != null) await _prefs.setString(answeredKey, answered.name);
    await _prefs.setString(serverKey, server.name);
    final after = storedBand!;
    await _prefs.setString(bandKey, after.name);
    await _prefs.setString(categoryKey, after.name);
    if (after == AgeBand.child) {
      await _prefs.setBool(guardianKey, true);
    } else {
      await _prefs.remove(guardianKey);
    }
    return before != after;
  }

  /// What onboarding sync may carry: the band and a salted check value.
  Map<String, Object?> syncPayload() {
    final band = storedBand;
    final year = storedYear;
    if (band == null) return const {};
    final salt = _salt;
    return {
      'age_band': band.name,
      'age_category': band.name,
      // Without a salt the hash would give the year away.
      if (year != null && salt != null)
        'age_check': sha256
            .convert(utf8.encode('$salt:$year:${band.name}'))
            .toString(),
    };
  }
}
