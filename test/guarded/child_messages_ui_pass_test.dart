import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/guardian/child_messages_screen.dart';
import 'package:lingafriq/services/guarded_messaging_service.dart';

import '../compliance/golden_kit.dart';
import 'fake_guarded.dart';

const _threads = 'GET /api/v2/guardian/children/7/dm-threads';

const _smallRtl200 = GoldenVariant(
  'small_320_scale200_rtl',
  Size(320, 568),
  locale: Locale('ar'),
  scale: 2,
);

const _smallEn200 = GoldenVariant(
  'small_320_scale200',
  Size(320, 568),
  scale: 2,
);

AppLocalizations _l10n(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(GuardianChildMessagesScreen)))!;

Future<void> _scrollTo(WidgetTester t, Finder finder) async {
  await t.scrollUntilVisible(
    finder,
    80,
    scrollable: find.byType(Scrollable).last,
  );
  await t.pumpAndSettle();
}

void _expectUnclipped(WidgetTester t, Finder finder, {required String reason}) {
  expect(finder, findsOneWidget, reason: reason);
  final rect = t.getRect(finder);
  expect(rect.width, greaterThan(0), reason: reason);
  expect(rect.height, greaterThan(0), reason: reason);
  expect(rect.left, greaterThanOrEqualTo(-0.5), reason: '$reason left');
  expect(rect.right, lessThanOrEqualTo(320.5), reason: '$reason right');
  final rich = find.descendant(of: finder, matching: find.byType(RichText));
  if (rich.evaluate().isNotEmpty) {
    final paragraph = t.renderObject<RenderParagraph>(rich.first);
    expect(paragraph.didExceedMaxLines, isFalse, reason: reason);
  }
}

void main() {
  setUpAll(
    () => loadComplianceFonts('test/guarded/child_messages_ui_pass_test.dart'),
  );

  for (final variant in [_smallRtl200, _smallEn200]) {
    testWidgets(
      'headline wraps without overflow at 320dp 200% ${variant.name}',
      (t) async {
        final f = FakeGuarded({
          _threads: const GuardedResponse(200, threadsJson),
        });
        await pumpVariant(
          t,
          variant,
          GuardianChildMessagesScreen(
            childUserId: 7,
            childName: 'Ada',
            service: f.service,
            now: () => DateTime.utc(2026, 10, 29),
          ),
        );
        expectNoLayoutErrors(t);
        final title = find.byKey(const ValueKey('gdm-title'));
        _expectUnclipped(t, title, reason: 'headline');
        final paragraph = t.renderObject<RenderParagraph>(
          find.descendant(of: title, matching: find.byType(RichText)),
        );
        expect(paragraph.textScaler.scale(10), closeTo(16, 0.01));
        expect(t.getRect(title).bottom, lessThanOrEqualTo(568));
      },
    );

    testWidgets(
      'Stopped filter and Messages stopped stay unclipped at 320dp 200% ${variant.name}',
      (t) async {
        final f = FakeGuarded({
          _threads: const GuardedResponse(200, threadsJson),
        });
        await pumpVariant(
          t,
          variant,
          GuardianChildMessagesScreen(
            childUserId: 7,
            service: f.service,
            now: () => DateTime.utc(2026, 10, 29),
          ),
        );
        expectNoLayoutErrors(t);
        final l = _l10n(t);
        final stoppedChip = find.byKey(const ValueKey('gdm-filter-stopped'));
        await _scrollTo(t, stoppedChip);
        _expectUnclipped(
          t,
          find.descendant(
            of: stoppedChip,
            matching: find.textContaining(l.gdmFilterStopped),
          ),
          reason: 'Stopped filter',
        );
        await _scrollTo(t, find.text(l.gdmStopped));
        _expectUnclipped(
          t,
          find.text(l.gdmStopped),
          reason: 'Messages stopped',
        );
        expectNoLayoutErrors(t);
      },
    );

    testWidgets(
      'empty state names the gap and offers the messaging guide at 320dp 200% ${variant.name}',
      (t) async {
        final empty = FakeGuarded({
          _threads: const GuardedResponse(200, {'ok': true, 'threads': []}),
        });
        await pumpVariant(
          t,
          variant,
          GuardianChildMessagesScreen(childUserId: 7, service: empty.service),
        );
        expectNoLayoutErrors(t);
        final l = _l10n(t);
        expect(find.text(l.gdmEmptyTitle), findsOneWidget);
        _expectUnclipped(t, find.text(l.gdmEmptyTitle), reason: 'empty title');
        expect(
          t.getRect(find.text(l.gdmEmptyTitle)).bottom,
          lessThanOrEqualTo(568.5),
        );
        await _scrollTo(t, find.text(l.gdmEmptyBody));
        _expectUnclipped(t, find.text(l.gdmEmptyBody), reason: 'empty body');
        await _scrollTo(t, find.byKey(const ValueKey('gdm-empty-guide')));
        expect(find.byKey(const ValueKey('gdm-empty-guide')), findsOneWidget);
        _expectUnclipped(
          t,
          find.text(l.gdmEmptyAction),
          reason: 'empty action',
        );
        expectNoLayoutErrors(t);
      },
    );

    testWidgets('error state offers Retry at 320dp 200% ${variant.name}', (
      t,
    ) async {
      final f = FakeGuarded({});
      await pumpVariant(
        t,
        variant,
        GuardianChildMessagesScreen(childUserId: 7, service: f.service),
      );
      expectNoLayoutErrors(t);
      final l = _l10n(t);
      expect(find.text(l.gdmError), findsOneWidget);
      await _scrollTo(t, find.text(l.gdmRetry));
      _expectUnclipped(t, find.text(l.gdmRetry), reason: 'Retry');
      f.routes[_threads] = const GuardedResponse(200, {
        'ok': true,
        'threads': [],
      });
      await t.tap(find.text(l.gdmRetry));
      await t.pumpAndSettle();
      expect(find.text(l.gdmEmptyTitle), findsOneWidget);
      expectNoLayoutErrors(t);
    });
  }
}
