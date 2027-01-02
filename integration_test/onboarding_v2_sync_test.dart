import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/db/app_database.dart';
import 'package:lingafriq/screens/onboarding/v2/onboarding_entry.dart';
import 'package:lingafriq/services/journey_voice_service.dart';
import 'package:lingafriq/services/sync/outbox_service.dart';
import 'package:lingafriq/services/sync/outbox_worker.dart';

import '../test/onboarding_v2/harness.dart';

class _Backend implements OutboxTransport {
  final received = <Map<String, dynamic>>[];
  @override
  Future<OutboxBatchResponse> push(List<OutboxRecord> batch) async {
    received.addAll([for (final r in batch) r.payload]);
    return OutboxBatchResponse(
      statusCode: 200,
      results: [
        for (final r in batch)
          OutboxItemResult(clientOperationId: r.id, ok: true),
      ],
    );
  }
}

void main() {
  setUpAll(
    () => loadJourneyFonts('integration_test/onboarding_v2_sync_test.dart'),
  );

  testWidgets('v2 onboarding, kill, first lesson as guest, then sync', (
    t,
  ) async {
    final rig = await Rig.create();
    rig.mic.now = MicAccess.unavailable;
    rig.online = false;
    rig.content = StarterPack.parse(
      (await t.runAsync(() => rootBundle.loadString(starterPackAsset)))!,
    );
    final db = LingAfriqDatabase.memory();
    final store = OutboxService();
    await t.runAsync(() => store.open(db));
    rig.queue = (p) async {
      await store.enqueue(
        type: 'onboarding_sync',
        payload: Map<String, dynamic>.of(p),
        idempotencyKey: 'onboarding-v2',
      );
    };
    Future<void> launch() => rig.pump(t, home: onboardingEntry(rig.prefs));

    await launch();
    expect(key('journey-offline'), findsOneWidget);
    await next(t);
    await next(t);
    await tapKey(t, 'lang-sw');
    await next(t);
    await t.enterText(find.byType(EditableText), '1994');
    await next(t);
    await tapKey(t, 'said-it');
    await next(t);

    await launch();
    expect(rig.step, JourneyStep.experience);
    await tapKey(t, 'exp-beginner');
    await next(t);
    await tapKey(t, 'goal-family');
    await tapKey(t, 'minutes-5');
    await next(t);
    await tapKey(t, 'journey-skip');
    await next(t);

    final plan = rig.container.read(learningPlanProvider)!;
    expect(plan.path.first.theme, StarterTheme.family);
    for (final e in buildLesson(plan.path.first, plan.language, minutes: 5)) {
      if (e.isChoice) {
        await tapKey(t, 'option-${e.word.id}');
        await tapKey(t, 'lesson-check');
      }
      if (e.kind == ExerciseKind.speak) await tapKey(t, 'said-it');
      await next(t);
    }
    await next(t);
    await tapKey(t, 'journey-skip');
    await tapKey(t, 'journey-skip');
    expect(rig.step, JourneyStep.home);
    expect(hasGuestJourney(rig.prefs), isTrue);

    rig.online = true;
    rig.link.isSignedIn = true;
    await launch();
    await t.runAsync(() => Future<void>.delayed(Duration.zero));
    await t.pumpAndSettle();
    expect(rig.entered, 1);

    final backend = _Backend();
    await t.runAsync(() async {
      final worker = OutboxWorker(
        store: store,
        random: Random(1),
        transport: backend,
      );
      expect(await worker.flush(), 1);
      await db.close();
    });
    final body = backend.received.single;
    expect(body['learning_language'], 'sw');
    expect(body['age_band'], 'adult');
    expect(body['onboarding_v2']['completed_lessons'], ['sw:family']);
  });
}
