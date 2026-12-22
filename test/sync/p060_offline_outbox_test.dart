import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/db/app_database.dart';
import 'package:lingafriq/services/sync/outbox_service.dart';
import 'package:lingafriq/services/sync/outbox_worker.dart';

void main() {
  test('OfflineHandler stays gone and the live path still flushes the outbox', () {
    expect(File('lib/services/offline/offline_handler.dart').existsSync(), isFalse);

    final mainSource = File('lib/main.dart').readAsStringSync();
    expect(mainSource, contains('PersistedOutboxService.instance.start()'));

    final appSource = File('lib/my_app.dart').readAsStringSync();
    expect(appSource, contains('PersistedOutboxService.instance.flushPending()'));
    expect(appSource, contains('AppLifecycleState.resumed'));

    final outboxSource =
        File('lib/services/offline/persisted_outbox_service.dart').readAsStringSync();
    expect(outboxSource, contains('await worker.flush(batchSize: batchSize)'));
    expect(outboxSource, contains('A permanent 4xx stays in the dead-letter list'));
    expect(outboxSource.contains('OfflineHandler'), isFalse);
  });

  test('a permanent failure is dead-lettered and is not retried as success', () async {
    final db = LingAfriqDatabase.memory();
    addTearDown(db.close);
    final store = OutboxService(
      clock: () => DateTime.utc(2026, 1, 1),
      newId: () => 'op-p060',
    );
    await store.open(db);
    await store.enqueue(
      type: 'noop',
      payload: const {'n': 1},
      idempotencyKey: 'p060-permanent',
    );

    var pushes = 0;
    final worker = OutboxWorker(
      store: store,
      random: Random(1),
      transport: _ScriptedTransport(() {
        pushes += 1;
        return const OutboxBatchResponse(statusCode: 403);
      }),
    );

    expect(await worker.flush(), 0);
    expect(pushes, 1);
    expect(store.pendingCount, 0);
    expect(store.deadLetterCount, 1);
    expect(store.deadLetters.single.lastError, 'http_403');
    expect(store.deadLetters.single.lastStatusCode, 403);
    expect(store.due(), isEmpty);

    expect(await worker.flush(), 0);
    expect(pushes, 1);
    expect(store.pendingCount, 0);
    expect(store.deadLetterCount, 1);
  });
}

class _ScriptedTransport implements OutboxTransport {
  _ScriptedTransport(this._next);

  final OutboxBatchResponse Function() _next;

  @override
  Future<OutboxBatchResponse> push(List<OutboxRecord> batch) async => _next();
}
