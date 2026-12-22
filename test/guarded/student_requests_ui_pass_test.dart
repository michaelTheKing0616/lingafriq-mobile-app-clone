import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/classroom/classroom_student_requests_screen.dart';
import 'package:lingafriq/services/guarded_messaging_service.dart';

import '../compliance/golden_kit.dart';
import 'fake_guarded.dart';

const _requests = 'GET /api/v2/classroom/guarded/t1/pending-students';
const _approve31 =
    'POST /api/v2/classroom/guarded/t1/students/31/approve-teacher-dm';
const _revoke32 =
    'POST /api/v2/classroom/guarded/t1/students/32/revoke-teacher-dm';

const _base = GoldenVariant('ltr_390', Size(390, 844));

AppLocalizations _l10n(WidgetTester t) => AppLocalizations.of(
  t.element(find.byType(ClassroomStudentRequestsScreen)),
)!;

double _linearize(double channel) {
  return channel <= 0.04045
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
}

double _relativeLuminance(Color color) {
  final r = _linearize(color.r);
  final g = _linearize(color.g);
  final b = _linearize(color.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contrastRatio(Color a, Color b) {
  final lighter = math.max(_relativeLuminance(a), _relativeLuminance(b));
  final darker = math.min(_relativeLuminance(a), _relativeLuminance(b));
  return (lighter + 0.05) / (darker + 0.05);
}

Color _textColor(WidgetTester t, Finder finder) {
  final text = t.widget<Text>(finder);
  return text.style?.color ??
      DefaultTextStyle.of(t.element(finder)).style.color!;
}

void main() {
  setUpAll(
    () =>
        loadComplianceFonts('test/guarded/student_requests_ui_pass_test.dart'),
  );

  testWidgets(
    'Allow-until chip uses the server expiry and is omitted when the date is missing',
    (t) async {
      final f = FakeGuarded({
        _requests: const GuardedResponse(200, requestsJson),
      });
      await pumpVariant(
        t,
        _base,
        ClassroomStudentRequestsScreen(tribeId: 't1', service: f.service),
      );
      final l = _l10n(t);
      final loc = MaterialLocalizations.of(
        t.element(find.byType(ClassroomStudentRequestsScreen)),
      );
      final serverExpiry = DateTime.parse('2027-06-30T00:00:00.000Z').toLocal();
      expect(
        find.text(l.gtpAllowUntil(loc.formatMediumDate(serverExpiry))),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('gtp-allow-until-32')), findsOneWidget);
      expect(find.byKey(const ValueKey('gtp-allow-until-31')), findsNothing);
      expect(find.byKey(const ValueKey('gtp-allow-until-33')), findsNothing);
      expect(find.text(l.gtpVerified), findsNothing);
    },
  );

  testWidgets(
    'a successful toggle does not invent a 365-day expiry when the server date is missing',
    (t) async {
      final f = FakeGuarded({
        _requests: const GuardedResponse(200, requestsJson),
        _approve31: const GuardedResponse(200, {'ok': true}),
      });
      await pumpVariant(
        t,
        _base,
        ClassroomStudentRequestsScreen(tribeId: 't1', service: f.service),
      );
      final l = _l10n(t);
      final loc = MaterialLocalizations.of(
        t.element(find.byType(ClassroomStudentRequestsScreen)),
      );
      await t.tap(find.byKey(const ValueKey('gtp-dm-31')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('gtp-dm-confirm-yes')));
      await t.pumpAndSettle();
      expect(
        t.widget<SwitchListTile>(find.byKey(const ValueKey('gtp-dm-31'))).value,
        isTrue,
      );
      expect(find.byKey(const ValueKey('gtp-allow-until-31')), findsNothing);
      final invented = DateTime.now().add(const Duration(days: 365));
      expect(
        find.text(l.gtpAllowUntil(loc.formatMediumDate(invented))),
        findsNothing,
      );
      expect(
        find.text(l.gtpDmUntil(loc.formatMediumDate(invented))),
        findsNothing,
      );
      // The existing server chip stays on the student who already had a date.
      expect(find.byKey(const ValueKey('gtp-allow-until-32')), findsOneWidget);
    },
  );

  testWidgets(
    'turning messages off keeps no invented chip and drops the previous server chip',
    (t) async {
      final f = FakeGuarded({
        _requests: const GuardedResponse(200, requestsJson),
        _revoke32: const GuardedResponse(200, {'ok': true}),
      });
      await pumpVariant(
        t,
        _base,
        ClassroomStudentRequestsScreen(tribeId: 't1', service: f.service),
      );
      expect(find.byKey(const ValueKey('gtp-allow-until-32')), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('gtp-dm-32')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('gtp-dm-confirm-yes')));
      await t.pumpAndSettle();
      expect(
        t.widget<SwitchListTile>(find.byKey(const ValueKey('gtp-dm-32'))).value,
        isFalse,
      );
      expect(find.byKey(const ValueKey('gtp-allow-until-32')), findsNothing);
    },
  );

  testWidgets('locked row text and disabled toggle stay readable', (t) async {
    final f = FakeGuarded({
      _requests: const GuardedResponse(200, requestsJson),
    });
    await pumpVariant(
      t,
      _base,
      ClassroomStudentRequestsScreen(tribeId: 't1', service: f.service),
    );
    final l = _l10n(t);
    final lockedTile = t.widget<SwitchListTile>(
      find.byKey(const ValueKey('gtp-dm-33')),
    );
    expect(lockedTile.onChanged, isNull);

    final scheme = Theme.of(
      t.element(find.byKey(const ValueKey('gtp-dm-33'))),
    ).colorScheme;
    final titleFinder = find.descendant(
      of: find.byKey(const ValueKey('gtp-dm-33')),
      matching: find.text('Femi'),
    );
    final subtitleFinder = find.descendant(
      of: find.byKey(const ValueKey('gtp-dm-33')),
      matching: find.text(l.gtpLocked),
    );
    expect(_textColor(t, titleFinder), scheme.onSurface);
    expect(_textColor(t, subtitleFinder), scheme.onSurface);

    final surface = scheme.surface;
    expect(
      _contrastRatio(_textColor(t, titleFinder), surface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(_textColor(t, subtitleFinder), surface),
      greaterThanOrEqualTo(4.5),
    );

    final switchFinder = find.descendant(
      of: find.byKey(const ValueKey('gtp-dm-33')),
      matching: find.byType(Switch),
    );
    expect(t.widget<Switch>(switchFinder).onChanged, isNull);
    final switchTheme = Theme.of(t.element(switchFinder)).switchTheme;
    const disabled = <WidgetState>{WidgetState.disabled};
    final thumb = switchTheme.thumbColor!.resolve(disabled)!;
    final track = switchTheme.trackColor!.resolve(disabled)!;
    expect(_contrastRatio(thumb, track), greaterThanOrEqualTo(3.0));
    expect(_contrastRatio(thumb, surface), greaterThanOrEqualTo(3.0));
  });
}
