import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/age_band_service.dart';
import 'package:lingafriq/services/first_word_feedback_service.dart';
import 'package:lingafriq/services/guardian_flow_service.dart';
import 'package:lingafriq/services/journey_voice_service.dart';
import 'package:lingafriq/services/onboarding_metrics.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'harness.dart';

class _Slow implements JourneyScorer {
  @override
  Future<LensScoreOutcome> score({
    required String audioPath,
    required String expectedText,
    required String language,
  }) => Completer<LensScoreOutcome>().future;
}

class _Broken extends FakeGuardian {
  @override
  Future<GuardianStatus> status() async => throw Exception('down');
}

void main() {
  late SharedPreferences prefs;
  var now = DateTime(2027, 3, 1, 10);
  setUp(() async {
    now = DateTime(2027, 3, 1, 10);
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  group('AgeBandService', () {
    AgeBandService svc([List<String> c = const []]) =>
        AgeBandService(prefs, countries: c, now: () => now);

    test('validates input', () {
      expect(svc().validate('').error, AgeInputError.empty);
      expect(svc().validate('19').error, AgeInputError.malformed);
      expect(svc().validate('2028').error, AgeInputError.future);
      expect(svc().validate('1899').error, AgeInputError.tooEarly);
    });

    test('bands by country threshold', () {
      expect(svc().bandFor(2014), AgeBand.child);
      expect(svc().bandFor(2013), AgeBand.teen);
      expect(svc().bandFor(2008), AgeBand.adult);
      expect(svc(['de']).bandFor(2012), AgeBand.child);
    });

    test('a child answer cannot be widened', () async {
      await svc().submit('2018');
      now = now.add(const Duration(days: 3));
      expect((await svc().submit('1990')).error, AgeInputError.retryBlocked);
      expect(svc().storedBand, AgeBand.child);
      expect(prefs.getBool('needs_guardian_consent'), isTrue);
    });

    test('sync carries band and hash only', () async {
      await svc().submit('1995');
      final p = svc().syncPayload();
      expect(p['age_band'], 'adult');
      expect(p['age_check'], hasLength(64));
      expect(jsonEncode(p), isNot(contains('1995')));
    });
  });

  group('GuardianFlowService', () {
    test('unavailable by default', () async {
      final s = GuardianFlowService(const UnavailableGuardianGateway());
      expect(await s.request('a@b.co'), GuardianStatus.unavailable);
      expect(s.mayContinue, isFalse);
    });

    test('opens only on consent', () async {
      final g = FakeGuardian();
      final s = GuardianFlowService(g);
      expect(await s.request('x'), GuardianStatus.invalidContact);
      expect(await s.request('a@b.co'), GuardianStatus.pending);
      expect(s.mayContinue, isFalse);
      g.now = GuardianStatus.consented;
      await s.refresh();
      expect(s.mayContinue, isTrue);
      expect(s.socialBlocked, isTrue);
    });

    test('failures and server rejections are typed', () async {
      expect(
        await GuardianFlowService(_Broken()).refresh(),
        GuardianStatus.failed,
      );
      expect(
        GuardianFlowService.isServerRejection({'code': 'AGE_TIER_REQUIRED'}),
        isTrue,
      );
      expect(GuardianFlowService.isServerRejection('x'), isFalse);
    });
  });

  group('FirstWordFeedbackService', () {
    FirstWordFeedback read(List<SyllableToneOverlayRow> s) =>
        FirstWordFeedbackService.interpret(
          LensScoreOutcome(phase: ToneOverlayStatus.scored, syllables: s),
        );

    test('picks the one syllable to practise', () {
      final f = read([syllable('a', true), syllable('ba', false)]);
      expect(f.kind, FeedbackKind.practice);
      expect(f.syllable, 'ba');
    });

    test('low certainty is unsure', () {
      expect(read([syllable('a', true, 0.4)]).kind, FeedbackKind.unsure);
      expect(read([]).kind, FeedbackKind.unsure);
    });

    test('never uploads for a child or unknown age', () async {
      final scorer = FakeScorer(), mic = FakeRecorder();
      final s = FirstWordFeedbackService(scorer, mic);
      for (final b in [null, AgeBand.child]) {
        await s.evaluate(
          audioPath: 'x',
          expectedText: 'y',
          language: 'z',
          band: b,
        );
      }
      expect(scorer.calls, 0);
      expect(mic.discarded, hasLength(2));
    });

    test('a slow scorer is unavailable', () async {
      final s = FirstWordFeedbackService(
        _Slow(),
        FakeRecorder(),
        timeout: const Duration(milliseconds: 5),
      );
      final f = await s.evaluate(
        audioPath: 'x',
        expectedText: 'y',
        language: 'z',
        band: AgeBand.adult,
      );
      expect(f.kind, FeedbackKind.unavailable);
    });
  });

  group('OnboardingMetrics', () {
    late List<(String, Map<String, Object?>)> out;
    OnboardingMetrics make() =>
        OnboardingMetrics(prefs, (e, p) => out.add((e, p)), now: () => now);
    setUp(() => out = []);

    test('holds events until age is known', () {
      final m = make()..entered('welcome');
      expect(out, isEmpty);
      m.resolveAudience(isAdult: true);
      m.left('welcome', StepOutcome.completed);
      expect(out.map((e) => e.$1), [
        'onboarding_step_entered',
        'onboarding_step_left',
      ]);
    });

    test('drops everything for minors', () async {
      final m = make()..entered('welcome');
      m.resolveAudience(isAdult: false);
      m.entered('age');
      await m.startCohort();
      expect(out, isEmpty);
      expect(prefs.getKeys(), isEmpty);
    });

    test('sends nothing without consent', () async {
      await prefs.setBool(OnboardingMetrics.consentKey, false);
      make()
        ..resolveAudience(isAdult: true)
        ..entered('welcome');
      expect(out, isEmpty);
    });

    test('records seconds to first word once', () {
      final m = make()..resolveAudience(isAdult: true);
      now = now.add(const Duration(seconds: 42));
      m
        ..firstWordSpoken(recorded: true)
        ..firstWordSpoken(recorded: true);
      expect(out.single.$2['seconds'], 42);
    });

    test('reports D1 and D7 by entry path', () async {
      final m = make()
        ..resolveAudience(isAdult: true)
        ..path = EntryPath.placed;
      await m.startCohort();
      now = now.add(const Duration(days: 1));
      final later = make()..resolveAudience(isAdult: true);
      expect(await later.reportReturn(), 1);
      expect(await later.reportReturn(), isNull);
      now = now.add(const Duration(days: 6));
      expect(await later.reportReturn(), 7);
      expect(out.last.$2, {'day': 7, 'entry_path': 'placed'});
    });
  });
}
