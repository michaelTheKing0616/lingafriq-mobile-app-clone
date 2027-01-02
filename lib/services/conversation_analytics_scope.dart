import 'package:lingafriq/services/journey_account_scope.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where each account's chat insights live on the device.
abstract final class ConversationAnalyticsScope {
  /// Device-wide keys from before insights were kept per account.
  static const legacyPrefix = 'conversation_analytics_';
  static const _prefix = 'account_chat_insights:';
  static const syncType = 'conversation_analytics';

  /// Accounts deleted in this run, so a late write cannot bring them back.
  static final _forgotten = <String>{};

  static bool isForgotten(String account) => _forgotten.contains(account);

  static String prefixFor(String account) =>
      '$_prefix${Uri.encodeComponent(account)}:';

  static String keyFor(String account, String language) =>
      '${prefixFor(account)}$language';

  /// Old device-wide data has no known owner, so nobody may inherit it.
  static Future<void> discardLegacy(SharedPreferences prefs) =>
      _remove(prefs, (k) => k.startsWith(legacyPrefix));

  /// Deletes everything stored for [account].
  static Future<void> forget(SharedPreferences prefs, String account) {
    _forgotten.add(account);
    final own = prefixFor(account);
    return _remove(
      prefs,
      (k) => k.startsWith(own) || k.startsWith(legacyPrefix),
    );
  }

  static Future<void> _remove(
    SharedPreferences prefs,
    bool Function(String) match,
  ) async {
    final keys = prefs.getKeys().where(match).toList();
    await Future.wait(keys.map(prefs.remove));
  }

  /// True when [data] is a queued upload of chat insights.
  static bool isSync(Map<String, dynamic> data) => data['type'] == syncType;

  static bool isSyncOf(
    String account,
    String type,
    Map<String, dynamic> data,
  ) =>
      type == 'progress_sync' &&
      isSync(data) &&
      data['user_id']?.toString() == account;

  /// The upload to send, or null when it must be dropped. Only the signed-in
  /// owner's scoped data leaves the device. A dropped upload costs nothing,
  /// because the next one carries the whole history.
  static Future<Map<String, dynamic>?> release(
    Map<String, dynamic> data,
  ) async {
    final owner = data[JourneyAccountScope.outboxOwnerField];
    if (owner is! String || owner != data['user_id']) return null;
    final prefs = await SharedPreferences.getInstance();
    // The background isolate may hold an older copy.
    await prefs.reload();
    if (JourneyAccountScope(prefs).owner != owner) return null;
    return {...data}..remove(JourneyAccountScope.outboxOwnerField);
  }
}
