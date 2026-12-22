import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/classroom/class_code_join_sheet.dart';
import 'package:lingafriq/services/guarded_messaging_service.dart';

import '../compliance/golden_kit.dart';
import 'fake_guarded.dart';

const _join = 'POST /api/tribes/classrooms/join';
const _preview = 'POST /api/tribes/classrooms/preview';

const _variants = <GoldenVariant>[
  GoldenVariant('small_320', Size(320, 568)),
  GoldenVariant('scale200_390', Size(390, 844), scale: 2),
  GoldenVariant('rtl_390', Size(390, 844), locale: Locale('ar')),
  GoldenVariant(
    'small_320_scale200_rtl',
    Size(320, 568),
    locale: Locale('ar'),
    scale: 2,
  ),
];

void main() {
  setUpAll(
    () => loadComplianceFonts('test/guarded/class_code_join_ui_test.dart'),
  );

  for (final v in _variants) {
    testWidgets('preview shows the API class before join on ${v.name}', (
      t,
    ) async {
      final f = FakeGuarded({
        _preview: const GuardedResponse(200, {
          'ok': true,
          'class_name': 'Nile Beginners',
          'teacher_name': 'Mr Okonkwo',
          'member_count': 7,
          'language_tag': 'ig',
          'is_member': false,
        }),
        _join: const GuardedResponse(201, {'class_name': 'Nile Beginners'}),
      });
      await _openModal(t, v, f);
      await t.enterText(find.byKey(const ValueKey('gcc-field')), 'nile07');
      await t.pump();
      await t.tap(find.byKey(const ValueKey('gcc-submit')));
      await t.pumpAndSettle();

      expect(f.calls.single.path, '/api/tribes/classrooms/preview');
      expect(f.calls.single.data, {'code': 'NILE07'});
      expect(find.byKey(const ValueKey('gcc-preview')), findsOneWidget);
      expect(find.text('Nile Beginners'), findsOneWidget);
      expect(find.textContaining('Mr Okonkwo'), findsOneWidget);
      expect(find.textContaining('7'), findsOneWidget);
      expect(
        f.calls.map((c) => c.path),
        isNot(contains('/api/tribes/classrooms/join')),
      );

      final l = _l10n(t);
      _expectUntruncated(t, v, find.text(l.gccTitle));
      _expectUntruncated(t, v, find.text('Nile Beginners'));
      _expectUntruncated(t, v, find.textContaining('Mr Okonkwo'));
      _expectFullyOnScreen(t, v, find.byKey(const ValueKey('gcc-preview')));
      _expectFullyOnScreen(t, v, find.byKey(const ValueKey('gcc-join')));
      expectNoLayoutErrors(t);
    });

    testWidgets('guardian hint is fully visible on ${v.name}', (t) async {
      final f = FakeGuarded({
        _preview: const GuardedResponse(500, {}),
        _join: const GuardedResponse(403, {'code': 'guardian_link_required'}),
      });
      await _openModal(t, v, f);
      await t.enterText(find.byKey(const ValueKey('gcc-field')), 'YOR201');
      await t.pump();
      await t.tap(find.byKey(const ValueKey('gcc-submit')));
      await t.pumpAndSettle();

      final l = _l10n(t);
      expect(find.byKey(const ValueKey('gcc-guidance')), findsOneWidget);
      expect(find.text(l.gccNeedLink), findsOneWidget);
      expect(find.byKey(const ValueKey('gcc-family-hub')), findsOneWidget);

      _expectUntruncated(t, v, find.text(l.gccNeedLink));
      _expectFullyOnScreen(t, v, find.byKey(const ValueKey('gcc-guidance')));
      _expectFullyOnScreen(t, v, find.byKey(const ValueKey('gcc-family-hub')));
      _expectFullyOnScreen(t, v, find.byKey(const ValueKey('gcc-submit')));
      expectNoLayoutErrors(t);
    });

    testWidgets('default copy is not truncated on ${v.name}', (t) async {
      final f = FakeGuarded({_join: const GuardedResponse(201, {})});
      await _openModal(t, v, f);
      final l = _l10n(t);
      for (final text in [
        l.gccTitle,
        l.gccHint,
        l.gccLabel,
        l.gccFormatHint,
        l.gccCheck,
      ]) {
        expect(find.text(text), findsOneWidget);
        _expectUntruncated(t, v, find.text(text));
      }
      expectNoLayoutErrors(t);
    });
  }
}

AppLocalizations _l10n(WidgetTester t) =>
    AppLocalizations.of(t.element(find.byType(ClassCodeJoinSheet)))!;

Future<void> _openModal(WidgetTester t, GoldenVariant v, FakeGuarded f) async {
  await pumpVariant(
    t,
    v,
    Builder(
      builder: (ctx) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => ClassCodeJoinSheet.show(ctx, service: f.service),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

void _expectFullyOnScreen(WidgetTester t, GoldenVariant v, Finder finder) {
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

void _expectUntruncated(WidgetTester t, GoldenVariant v, Finder finder) {
  _expectFullyOnScreen(t, v, finder);
  final paragraph = t.renderObject<RenderParagraph>(finder);
  expect(paragraph.didExceedMaxLines, isFalse);
  expect(
    paragraph.overflow,
    isNot(anyOf(TextOverflow.ellipsis, TextOverflow.fade)),
  );
}
