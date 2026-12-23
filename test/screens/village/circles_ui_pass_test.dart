import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/village/circles_screen.dart';

import '../../compliance/golden_kit.dart';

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

const _small320 = GoldenVariant('small_320', Size(320, 568));

const _rtl390 = GoldenVariant('rtl_390', Size(390, 844), locale: Locale('ar'));

Future<Object?> _emptyCircles() async => {'ok': true, 'circles': <Object>[]};

/// Fixture shaped like GET /api/v2/circles. No section field.
Future<Object?> _listedCircles() async => {
  'ok': true,
  'circles': [
    {
      'id': 'c1',
      'name': 'Yoruba beginners',
      'status': 'open',
      'member_count': 12,
      'max_members': 50,
      'last_activity_at': '2026-10-29T09:00:00Z',
      'member_preview': [
        {'initial': 'A', 'is_me': true},
        {'initial': 'T', 'is_me': false},
      ],
    },
    {
      'id': 'c2',
      'name': 'Swahili stories',
      'status': 'draft',
      'member_count': 3,
      'max_members': 50,
      'min_open': 5,
    },
  ],
};

/// Sectioned GET /api/v2/circles payload with joined and suggested lists.
Future<Object?> _sectionedCircles() async => {
  'ok': true,
  'circles': [
    {
      'id': 'c1',
      'name': 'Yoruba beginners',
      'status': 'open',
      'member_count': 12,
      'max_members': 50,
      'section': 'joined',
    },
    {
      'id': 'c3',
      'name': 'Igbo stories',
      'status': 'open',
      'member_count': 4,
      'max_members': 20,
      'section': 'suggested',
    },
  ],
  'joined': [
    {
      'id': 'c1',
      'name': 'Yoruba beginners',
      'status': 'open',
      'member_count': 12,
      'max_members': 50,
      'section': 'joined',
    },
  ],
  'suggested': [
    {
      'id': 'c3',
      'name': 'Igbo stories',
      'status': 'open',
      'member_count': 4,
      'max_members': 20,
      'section': 'suggested',
    },
  ],
};

AppLocalizations _l10n(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(CirclesScreen)))!;

void _expectFullyOnScreen(WidgetTester t, GoldenVariant v, Finder finder) {
  expect(finder, findsOneWidget);
  final rect = t.getRect(finder);
  expect(rect.width, greaterThan(0), reason: '$finder has no width');
  expect(rect.height, greaterThan(0), reason: '$finder has no height');
  expect(rect.left, greaterThanOrEqualTo(-0.5), reason: '$finder clipped left');
  expect(rect.top, greaterThanOrEqualTo(-0.5), reason: '$finder clipped top');
  expect(
    rect.right,
    lessThanOrEqualTo(v.size.width + 0.5),
    reason: '$finder clipped right',
  );
  expect(
    rect.bottom,
    lessThanOrEqualTo(v.size.height + 0.5),
    reason: '$finder clipped bottom',
  );
}

void _expectUntruncated(WidgetTester t, Finder finder) {
  expect(finder, findsOneWidget);
  final rich = find.descendant(of: finder, matching: find.byType(RichText));
  final target = rich.evaluate().isNotEmpty ? rich.first : finder;
  final paragraph = t.renderObject<RenderParagraph>(target);
  expect(paragraph.didExceedMaxLines, isFalse);
  expect(
    paragraph.overflow,
    isNot(anyOf(TextOverflow.ellipsis, TextOverflow.fade)),
  );
}

void main() {
  setUpAll(
    () => loadComplianceFonts('test/screens/village/circles_ui_pass_test.dart'),
  );

  for (final v in [_small320, _smallEn200, _rtl390, _smallRtl200]) {
    testWidgets('empty primary stays fully visible on ${v.name}', (t) async {
      await pumpVariant(t, v, const CirclesScreen(fetchCircles: _emptyCircles));
      expectNoLayoutErrors(t);
      final l = _l10n(t);
      final primary = find.byKey(const ValueKey('gcir-join-code'));
      _expectFullyOnScreen(t, v, primary);
      _expectUntruncated(
        t,
        find.descendant(of: primary, matching: find.text(l.gcirJoinWithCode)),
      );
      expect(find.text(l.gcirJoinWithCode), findsOneWidget);
      final icon = find.descendant(
        of: primary,
        matching: find.byIcon(Icons.vpn_key_outlined),
      );
      _expectFullyOnScreen(t, v, icon);
    });
  }

  testWidgets(
    'listed circles come from API data and do not invent Joined or Suggested',
    (t) async {
      await pumpVariant(
        t,
        _smallRtl200,
        const CirclesScreen(fetchCircles: _listedCircles),
      );
      expectNoLayoutErrors(t);
      expect(find.text('Yoruba beginners'), findsOneWidget);
      expect(find.text('Swahili stories'), findsOneWidget);
      expect(find.text('Joined'), findsNothing);
      expect(find.text('Suggested'), findsNothing);
      expect(find.byKey(const ValueKey('gcir-section-joined')), findsNothing);
      expect(
        find.byKey(const ValueKey('gcir-section-suggested')),
        findsNothing,
      );
      _expectUntruncated(t, find.text('Yoruba beginners'));
    },
  );

  testWidgets(
    'joined and suggested headers appear when those lists are present',
    (t) async {
      await pumpVariant(
        t,
        _smallRtl200,
        const CirclesScreen(fetchCircles: _sectionedCircles),
      );
      expectNoLayoutErrors(t);
      expect(find.byKey(const ValueKey('gcir-section-joined')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('gcir-section-suggested')),
        findsOneWidget,
      );
      expect(find.text('Joined'), findsOneWidget);
      expect(find.text('Suggested'), findsOneWidget);
      expect(find.text('Yoruba beginners'), findsOneWidget);
      expect(find.text('Igbo stories'), findsOneWidget);
    },
  );

  testWidgets('error retry stays unclipped at 320dp 200% RTL', (t) async {
    await pumpVariant(
      t,
      _smallRtl200,
      CirclesScreen(fetchCircles: () async => {'ok': false}),
    );
    expectNoLayoutErrors(t);
    final l = _l10n(t);
    final retry = find.widgetWithText(FilledButton, l.gcirRetry);
    await t.scrollUntilVisible(
      retry,
      80,
      scrollable: find.byType(Scrollable).last,
    );
    await t.pumpAndSettle();
    _expectFullyOnScreen(t, _smallRtl200, retry);
    _expectUntruncated(t, find.text(l.gcirRetry));
  });
}
