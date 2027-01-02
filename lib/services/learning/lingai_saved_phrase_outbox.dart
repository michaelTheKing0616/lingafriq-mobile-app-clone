import 'package:dio/dio.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/config/sync_outbox_operation_types.dart';
import 'package:lingafriq/services/journey_account_scope.dart';
import 'package:lingafriq/services/learning/living_dictionary_list_cache.dart';
import 'package:lingafriq/services/offline/persisted_outbox_service.dart';
import 'package:lingafriq/services/sync/outbox_service.dart';
import 'package:lingafriq/services/sync/outbox_worker.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where a saved phrase ended up.
enum SavedPhraseResult {
  /// The server stored it in the Living Dictionary.
  synced,

  /// It is on this device and will be sent later.
  queued,

  /// The server refused it.
  rejected,
}

/// The durable queue a saved phrase waits in.
abstract class SavedPhraseQueue {
  Future<String> add(Map<String, dynamic> payload);
  Future<void> flush();
  OutboxRecord? find(String id);
}

class _PersistedQueue implements SavedPhraseQueue {
  const _PersistedQueue();

  @override
  Future<String> add(Map<String, dynamic> payload) => PersistedOutboxService
      .instance
      .enqueue(type: kLivingDictionaryAddOutboxType, payload: payload);

  @override
  Future<void> flush() => PersistedOutboxService.instance.flushPending();

  @override
  OutboxRecord? find(String id) => PersistedOutboxService.instance.record(id);
}

/// Saves a phrase from a LingAI conversation to the Living Dictionary, which
/// the Review deck reads. The phrase goes through the outbox so it survives
/// being offline.
class LingAiSavedPhraseOutbox {
  const LingAiSavedPhraseOutbox({SavedPhraseQueue? queue})
    : _queue = queue ?? const _PersistedQueue();

  static const Duration _flushWait = Duration(seconds: 6);

  final SavedPhraseQueue _queue;

  /// Writes the phrase to the outbox, then tries to send it.
  ///
  /// Throws when the phrase could not be written on this device. A failed
  /// send leaves it queued.
  Future<SavedPhraseResult> save({
    required String language,
    required String phrase,
    String? translation,
  }) async {
    final lang = language.trim();
    final lemma = phrase.trim();
    final meaning = translation?.trim() ?? '';
    if (lang.isEmpty || lemma.isEmpty) {
      throw ArgumentError('A saved phrase needs a language and text.');
    }
    final prefs = await SharedPreferences.getInstance();
    final owner = JourneyAccountScope(prefs).owner;
    if (owner == null || owner.isEmpty) {
      throw StateError('A saved phrase needs a signed-in account.');
    }
    final id = await _queue.add({
      JourneyAccountScope.outboxOwnerField: owner,
      'language': lang,
      'lemma': lemma,
      if (meaning.isNotEmpty) 'translation': meaning,
      'idiom': false,
      'entrySource': 'conversation',
      'reviewStatus': 'unreviewed',
      'consentAcknowledged': true,
    });
    try {
      await _queue.flush().timeout(_flushWait);
    } catch (error) {
      logger.warn(
        'Saved phrase stays queued',
        tag: 'lingai-saved-phrase',
        context: {'error': '$error'},
      );
    }
    final row = _queue.find(id);
    if (row == null) return SavedPhraseResult.synced;
    return row.isDeadLetter
        ? SavedPhraseResult.rejected
        : SavedPhraseResult.queued;
  }
}

typedef SavedPhrasePost =
    Future<Response<dynamic>> Function(String path, Map<String, dynamic> body);

Future<Response<dynamic>> _post(String path, Map<String, dynamic> body) =>
    ApiService.post(
      path,
      data: body,
      // 401 stays an error so the client can refresh the session.
      options: Options(validateStatus: (s) => s != null && s != 401 && s < 500),
    );

/// Sends one queued phrase. The row counts as done only when the server
/// returns the stored entry.
Future<OutboxItemResult> deliverSavedPhrase(
  OutboxRecord row, {
  SavedPhrasePost post = _post,
}) async {
  OutboxItemResult failed(String error) =>
      OutboxItemResult(clientOperationId: row.id, ok: false, error: error);

  if (!row.payload.containsKey(JourneyAccountScope.outboxOwnerField)) {
    return failed('invalid_operation');
  }
  final body = await JourneyAccountScope.releaseOutbox(row.payload);
  // Another account's phrase waits until that account is back.
  if (body == null) return failed('owner_mismatch');

  final Response<dynamic> response;
  try {
    response = await post(ApiContract.learningV2.livingDictionaryEntries, body);
  } catch (error) {
    logger.warn(
      'Saved phrase was not sent',
      tag: 'lingai-saved-phrase',
      context: {'error': '$error'},
    );
    return failed('transport_error');
  }
  final code = response.statusCode ?? 0;
  final data = response.data;
  if ((code == 200 || code == 201) &&
      data is Map &&
      data['success'] == true &&
      data['entry'] is Map) {
    await clearLivingDictionaryListCaches();
    return OutboxItemResult(clientOperationId: row.id, ok: true);
  }
  // A signed-out device can send the phrase after the next sign-in.
  if (code != 401 && isPermanentOutboxStatus(code)) {
    return failed('invalid_operation');
  }
  return failed('http_$code');
}
