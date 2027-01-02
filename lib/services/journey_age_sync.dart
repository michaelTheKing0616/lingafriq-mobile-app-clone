import 'package:lingafriq/services/age_band_service.dart';
import 'package:lingafriq/services/age_tier_service.dart';
import 'package:lingafriq/services/journey_account_scope.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Server side of age assurance for one device.
abstract class JourneyAgeGateway {
  Future<AgeTierAssignmentResult> assign(int birthYear);
  Future<AgeTierStatus> status();
}

/// Delivers the birth year to the server until it answers, then applies
/// the answer on the device (P9-912, C12).
class JourneyAgeSyncService {
  JourneyAgeSyncService(
    this._prefs,
    this._age,
    this._gateway, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static const retryBlocked = 'AGE_RETRY_BLOCKED';
  static const _pendingGuardian = 'pending_guardian';

  final SharedPreferences _prefs;
  final AgeBandService _age;
  final JourneyAgeGateway _gateway;
  final DateTime Function() _now;
  Future<bool>? _running;

  bool get isPending => _prefs.get(JourneyAccountScope.agePendingKey) == true;

  /// Remembers that the server still has to see the year.
  Future<void> markPending() =>
      _prefs.setBool(JourneyAccountScope.agePendingKey, true);

  /// Tries once. Returns true when the band on the device changed.
  /// A failed attempt stays pending. Never throws.
  Future<bool> deliver() =>
      _running ??= _deliver().whenComplete(() => _running = null);

  /// True when this account has no band and the server confirmed it has
  /// none either, so the learner has to be asked.
  bool get mustAsk => _mustAsk && JourneyAccountScope(_prefs).needsAge;
  bool _mustAsk = false;

  Future<bool> _deliver() async {
    final scope = JourneyAccountScope(_prefs);
    final owner = scope.owner;
    try {
      if (scope.needsAge) {
        final s = await _gateway.status();
        if (scope.owner != owner) return false;
        final band = _bandOf(s);
        _mustAsk = band == null;
        if (band == null) return false;
        await _prefs.remove(JourneyAccountScope.ageNeededKey);
        await _settle(recheck: band == AgeBand.child);
        return await _age.applyServerBand(band);
      }
      final year = _age.storedYear;
      final retryAt = _prefs.get(JourneyAccountScope.ageRetryAtKey);
      final blocked = retryAt is int && _now().millisecondsSinceEpoch < retryAt;
      if (isPending && year != null && !blocked) {
        final r = await _gateway.assign(year);
        if (scope.owner != owner) return false;
        if (r.ok) {
          final held = r.pendingGuardian || r.status == _pendingGuardian;
          final band = held ? AgeBand.child : AgeBand.fromTier(r.tier);
          await _settle(recheck: held);
          return band == null ? false : await _age.applyServerBand(band);
        }
        if (r.code != retryBlocked) return false;
        // An earlier, failed answer on this device still stands.
        final known = await _known();
        if (scope.owner != owner) return false;
        if (known != null) {
          await _settle(recheck: true);
          return await _apply(known);
        }
        // The block lasts a day. Hold narrow access and send again after.
        await _prefs.setInt(
          JourneyAccountScope.ageRetryAtKey,
          _now().add(AgeBandService.retryLock).millisecondsSinceEpoch,
        );
        await _prefs.setBool(JourneyAccountScope.ageRecheckKey, true);
        return await _age.applyServerBand(AgeBand.child);
      }
      if (_prefs.get(JourneyAccountScope.ageRecheckKey) == true) {
        final known = await _known();
        if (known == null || scope.owner != owner) return false;
        return await _apply(known);
      }
    } catch (e) {
      logger.warn('age sync deferred', tag: 'onboarding_v2', error: e);
    }
    return false;
  }

  Future<AgeBand?> _known() async {
    try {
      return _bandOf(await _gateway.status());
    } catch (e) {
      logger.warn('age status unavailable', tag: 'onboarding_v2', error: e);
      return null;
    }
  }

  static AgeBand? _bandOf(AgeTierStatus s) {
    if (!s.assigned) return null;
    return s.status == _pendingGuardian
        ? AgeBand.child
        : AgeBand.fromTier(s.tier);
  }

  Future<bool> _apply(AgeBand band) async {
    await _settle(recheck: band == AgeBand.child);
    return _age.applyServerBand(band);
  }

  Future<void> _settle({required bool recheck}) async {
    if (recheck) {
      await _prefs.setBool(JourneyAccountScope.ageRecheckKey, true);
    } else {
      await _prefs.remove(JourneyAccountScope.ageRecheckKey);
    }
    await _prefs.remove(JourneyAccountScope.agePendingKey);
    await _prefs.remove(JourneyAccountScope.ageRetryAtKey);
  }
}
