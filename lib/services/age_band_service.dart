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

  /// Stored band, never wider than the stored year allows today.
  AgeBand? get storedBand {
    final band = AgeBand.parse(_prefs.get(bandKey));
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
    if (storedBand == AgeBand.child &&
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
    await _prefs.setString(bandKey, band.name);
    await _prefs.setString(categoryKey, band.name);
    if (band == AgeBand.child) {
      await _prefs.setBool(guardianKey, true);
      if (_prefs.get(lockKey) is! int)
        await _prefs.setInt(lockKey, _now().millisecondsSinceEpoch);
    } else {
      await _prefs.remove(guardianKey);
      await _prefs.remove(lockKey);
    }
    if (_prefs.getString(saltKey) == null) {
      final salt = List.generate(16, (_) => _random.nextInt(256));
      await _prefs.setString(saltKey, base64UrlEncode(salt));
    }
    return check;
  }

  /// What onboarding sync may carry: the band and a salted check value.
  Map<String, Object?> syncPayload() {
    final band = storedBand;
    final year = storedYear;
    if (band == null) return const {};
    final salt = _prefs.getString(saltKey) ?? '';
    return {
      'age_band': band.name,
      'age_category': band.name,
      if (year != null)
        'age_check': sha256
            .convert(utf8.encode('$salt:$year:${band.name}'))
            .toString(),
    };
  }
}
