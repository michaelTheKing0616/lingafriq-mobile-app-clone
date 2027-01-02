import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/navigation/unlock_stages.dart';
import 'package:lingafriq/screens/passport/passport_credential_screen.dart';
import 'package:lingafriq/screens/passport/passport_gate.dart';
import 'package:lingafriq/screens/passport/passport_proctored_session_screen.dart';
import 'package:lingafriq/services/passport/passport_service.dart';
import 'package:lingafriq/utils/api_service.dart';

import '../../onboarding_v2/harness.dart';

const _refusal = PassportUnavailableException();

class _Service extends PassportService {
  final started = <(String, Map<String, dynamic>)>[];
  var checks = 0;
  var blocked = false;
  var offline = false;
  var refuseStart = false;
  var refuseSubmit = false;
  Map<String, dynamic> upload = {'itemScore': 0.8, 'storageKey': 'k'};
  Map<String, dynamic> result = {};

  @override
  Future<PassportPortfolioResult> fetchPortfolio() async {
    checks++;
    if (offline) throw StateError('offline');
    return PassportPortfolioResult(prereqBlocked: blocked, entries: const []);
  }

  @override
  Future<Map<String, dynamic>> uploadRecording({
    required String sessionId,
    required String promptId,
    required String filePath,
    required int durationSec,
  }) async => upload;

  @override
  Future<PassportPrompt?> advanceCatStep({
    required String sessionId,
    required String sessionToken,
    required String promptId,
    required double itemScore,
  }) async => null;

  @override
  Future<Map<String, dynamic>> submit({
    required String sessionId,
    required String sessionToken,
    required List<Map<String, dynamic>> recordings,
    required Map<String, dynamic> rubric,
    required Map<String, dynamic> integritySignals,
  }) async {
    if (refuseSubmit) throw _refusal;
    return result;
  }

  @override
  Future<PassportSessionStart> startSession({
    required String language,
    required String proctorMode,
    required Map<String, dynamic> integritySignals,
  }) async {
    started.add((language, integritySignals));
    if (refuseStart) throw _refusal;
    return PassportSessionStart(
      sessionId: 's1',
      sessionToken: 't1',
      rules: const {'maxBreakSec': 10},
      prompts: [
        PassportPrompt(
          promptId: 'p1',
          type: 'speak',
          seconds: 30,
          text: 'Sọ̀rọ̀.',
        ),
      ],
    );
  }
}

class _Recorder extends PassportRecorder {
  var _on = false;
  var _time = DateTime(2027);

  @override
  bool get isRecording => _on;

  @override
  Future<String?> start() async {
    _on = true;
    return 'voice.wav';
  }

  @override
  Future<String?> stop() async {
    _on = false;
    _time = _time.add(const Duration(seconds: 5));
    return 'voice.wav';
  }

  @override
  DateTime now() => _time;
}

class _Server implements HttpClientAdapter {
  _Server(this.status, this.body);
  final int status;
  final Map<String, Object> body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void _serve(int status, Map<String, Object> body) => ApiService.bindSharedDio(
  Dio(BaseOptions(baseUrl: 'https://passport.test/'))
    ..httpClientAdapter = _Server(status, body),
);

late _Service _service;
final _checks = <String?>[];
String? _result;
var _checkFails = false;

Future<Rig> _rig(String? level, {String? language = 'yo'}) => Rig.create(
  progress: level == null
      ? null
      : JourneyRecord(validatedLevel: level, validatedLanguage: language),
);

Future<void> _open(
  WidgetTester t,
  Rig rig, {
  Widget home = const PassportProctoredSessionScreen(language: 'yoruba'),
  double scale = 1,
  bool dark = false,
  String locale = 'en',
  bool? enabled = true,
}) => pumpJourney(
  t,
  ScreenUtilInit(designSize: phone, builder: (_, _) => home),
  scale: scale,
  dark: dark,
  locale: locale,
  reduced: true,
  overrides: [
    ...rig.overrides,
    passportServiceProvider.overrideWithValue(_service),
    passportRecorderProvider.overrideWithValue(_Recorder()),
    if (enabled != null) passportEnabledProvider.overrideWithValue(enabled),
    passportLevelCheckProvider.overrideWithValue((_, {language}) async {
      _checks.add(language);
      if (_checkFails) throw StateError('closed');
      if (_result != null) {
        await JourneyProgressStore.noteValidatedLevel(_result!, language);
      }
    }),
  ],
);

Future<void> _takeTest(WidgetTester t) async {
  await _open(t, await _rig('B1'));
  await tapKey(t, 'passport-agree');
  await tapOn(t, find.text('Start recording'));
  await tapOn(t, find.text('Stop & continue'));
}

void _expectClosed() {
  expect(key('passport-unavailable'), findsOneWidget);
  expect(find.text('Passport is not available yet'), findsOneWidget);
  expect(key('passport-agree'), findsNothing);
  expect(key('passport-check'), findsNothing);
  expect(find.byType(PassportCredentialScreen), findsNothing);
}

void main() {
  setUpAll(
    () => loadJourneyFonts('test/screens/passport/passport_gate_test.dart'),
  );
  setUp(() {
    _service = _Service();
    _checks.clear();
    _result = null;
    _checkFails = false;
  });

  test('access follows the unlock table and fails closed', () {
    final table = UnlockStages.parse(
      File(kUnlockStagesAsset).readAsStringSync(),
    );
    for (final level in ['A1', 'A2', 'B1', 'B2', 'C1', 'C2']) {
      expect(
        passportAccess(level) == PassportAccess.open,
        table.decide(UnlockLearner(level: level), 'passport').open,
        reason: level,
      );
    }
    for (final level in [null, '', 'unsure', 'advanced', 'Z9']) {
      expect(passportAccess(level), PassportAccess.unknown);
    }
  });

  testWidgets('below A2 Passport stays locked and says why', (t) async {
    await _open(t, await _rig('A1'));
    expect(key('passport-locked'), findsOneWidget);
    expect(find.text('Passport opens at A2'), findsOneWidget);
    expect(find.text('Your level now: A1'), findsOneWidget);
    expect(
      find.text('Reach level A2 or higher in this language.'),
      findsOneWidget,
    );
    expect(key('passport-agree'), findsNothing);
    expect(_service.started, isEmpty);
  });

  for (final (name, level, language) in [
    ('no level', null, null),
    ('an unreadable level', 'expert', 'yo'),
    ('a level in another language', 'B2', 'sw'),
    ('a level with no language', 'B2', null),
  ]) {
    testWidgets('$name keeps Passport locked', (t) async {
      await _open(t, await _rig(level, language: language));
      expect(key('passport-unknown'), findsOneWidget);
      expect(find.text('Take the level check'), findsOneWidget);
      expect(_service.started, isEmpty);
    });
  }

  testWidgets('passing the level check opens the consent step', (t) async {
    await _open(t, await _rig(null));
    _result = 'a2';
    await tapKey(t, 'passport-check');
    expect(_checks, ['yo']);
    expect(key('passport-consent'), findsOneWidget);
  });

  testWidgets('leaving the level check keeps Passport locked', (t) async {
    await _open(t, await _rig(null));
    await tapKey(t, 'passport-check');
    expect(key('passport-locked'), findsOneWidget);
    _checkFails = true;
    await tapKey(t, 'passport-check');
    expect(
      find.text('The level check did not open. Try again.'),
      findsOneWidget,
    );
  });

  testWidgets('consent is sent only after the learner agrees', (t) async {
    await _open(
      t,
      await _rig('A2'),
      home: const PassportProctoredSessionScreen(language: 'yo'),
    );
    expect(key('passport-consent'), findsOneWidget);
    expect(_service.started, isEmpty);
    await tapKey(t, 'passport-agree');
    expect(_service.started.single.$1, 'yoruba');
    expect(_service.started.single.$2['voiceConsent'], isTrue);
    expect(find.text('Sọ̀rọ̀.'), findsOneWidget);
  });

  testWidgets('the Me entry uses the stored language', (t) async {
    final rig = await Rig.create(
      prefs: {'learning_language': 'swahili'},
      progress: const JourneyRecord(
        validatedLevel: 'A1',
        validatedLanguage: 'sw',
      ),
    );
    await _open(t, rig, home: const Scaffold(body: PassportEntry()));
    await tapKey(t, 'me-passport');
    expect(key('passport-below'), findsOneWidget);
    await tapKey(t, 'passport-back');
    expect(key('passport-locked'), findsNothing);
  });

  testWidgets('without a language Passport asks for one', (t) async {
    await _open(
      t,
      await _rig(null),
      home: const PassportProctoredSessionScreen(language: ''),
    );
    expect(key('passport-no-language'), findsOneWidget);
  });

  testWidgets('unreadable storage keeps Passport closed', (t) async {
    final rig = await Rig.create(prefs: {'learning_language': 7});
    await _open(
      t,
      rig,
      home: const PassportProctoredSessionScreen(language: ''),
    );
    expect(key('passport-error'), findsOneWidget);
    await rig.prefs.setString('learning_language', 'yoruba');
    await tapKey(t, 'passport-retry');
    expect(key('passport-unknown'), findsOneWidget);
  });

  testWidgets('both steps hold at 200% text in Arabic', (t) async {
    for (final level in ['A1', 'B1']) {
      await _open(t, await _rig(level), scale: 2, locale: 'ar');
      expect(t.takeException(), isNull);
    }
  });

  group('availability', () {
    const scored = {'verifyToken': 'v1', 'level': 'B1', 'score': 82};

    testWidgets('Passport is off by default', (t) async {
      _service.result = scored;
      await _open(t, await _rig('B1'), enabled: null);
      _expectClosed();
      expect(_service.checks, 0);
      expect(_service.started, isEmpty);
    });

    testWidgets('the Me entry promises nothing while off', (t) async {
      await _open(
        t,
        await _rig('B1'),
        enabled: null,
        home: const Scaffold(body: PassportEntry()),
      );
      expect(find.text('Not available yet'), findsOneWidget);
      expect(find.textContaining('credential'), findsNothing);
      await tapKey(t, 'me-passport');
      _expectClosed();
      expect(_service.started, isEmpty);
    });

    testWidgets('unmet server prerequisites keep it closed', (t) async {
      _service.blocked = true;
      for (final level in ['A1', 'B1']) {
        await _open(t, await _rig(level));
        _expectClosed();
        expect(key('passport-retry'), findsNothing);
      }
      expect(_service.started, isEmpty);
      await _open(
        t,
        await _rig('B1'),
        home: const Scaffold(body: PassportEntry()),
      );
      expect(find.text('Not available yet'), findsOneWidget);
    });

    testWidgets('an unknown answer keeps it closed until a retry', (t) async {
      _service.offline = true;
      await _open(t, await _rig('B1'));
      _expectClosed();
      expect(_service.started, isEmpty);
      _service.offline = false;
      await tapKey(t, 'passport-retry');
      expect(key('passport-consent'), findsOneWidget);
    });

    testWidgets('a refusal at the start shows the same state', (t) async {
      _service.refuseStart = true;
      await _open(t, await _rig('B1'));
      await tapKey(t, 'passport-agree');
      _expectClosed();
      expect(find.textContaining(passportPrereqCode), findsNothing);
    });

    testWidgets('a refusal at the end shows no credential', (t) async {
      _service.refuseSubmit = true;
      await _takeTest(t);
      _expectClosed();
      _service
        ..refuseSubmit = false
        ..result = {...scored, 'code': passportPrereqCode};
      await _takeTest(t);
      _expectClosed();
    });

    test('the service reads the refusal code from every call', () async {
      final service = PassportService();
      for (final status in [403, 200]) {
        _serve(status, {'success': false, 'code': passportPrereqCode});
        expect((await service.fetchPortfolio()).prereqBlocked, isTrue);
        final refused = throwsA(isA<PassportUnavailableException>());
        await expectLater(
          service.startSession(
            language: 'yoruba',
            proctorMode: 'device_rules',
            integritySignals: const {},
          ),
          refused,
        );
        await expectLater(service.resumeSession('s1'), refused);
        await expectLater(
          service.submit(
            sessionId: 's1',
            sessionToken: 't1',
            recordings: const [],
            rubric: const {},
            integritySignals: const {},
          ),
          refused,
        );
      }
      _serve(403, {'success': false, 'error': 'Forbidden'});
      await expectLater(service.fetchPortfolio(), throwsException);
    });
  });

  group('result', () {
    void expectNoScore() {
      expect(key('passport-no-score'), findsOneWidget);
      expect(find.text('Scoring is not available'), findsOneWidget);
      expect(find.textContaining('did not get a credential'), findsOneWidget);
      expect(key('passport-unsure'), findsNothing);
      expect(find.byType(PassportCredentialScreen), findsNothing);
    }

    testWidgets('a recording without a score says scoring is off', (t) async {
      _service.upload = {'storageKey': 'k'};
      await _takeTest(t);
      expectNoScore();
    });

    testWidgets('a test without a score says scoring is off', (t) async {
      _service.result = {'verifyToken': 'v1', 'level': 'B1'};
      await _takeTest(t);
      expectNoScore();
    });

    testWidgets('only an explicit unsure result asks for clarity', (t) async {
      _service.result = {'unsure': true};
      await _takeTest(t);
      expect(key('passport-unsure'), findsOneWidget);
      expect(find.byType(PassportCredentialScreen), findsNothing);
    });
  });

  testWidgets('the closed state holds at 200% text in Arabic', (t) async {
    await _open(t, await _rig('B1'), enabled: null, scale: 2, locale: 'ar');
    expect(key('passport-unavailable'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  for (final dark in [false, true]) {
    final name = dark ? 'dark' : 'light';
    testWidgets('passport golden off_$name', (t) async {
      await _open(t, await _rig('B1'), enabled: null, dark: dark);
      await golden(t, 'passport_off_$name');
    });
  }

  testWidgets('passport golden no_score', (t) async {
    await _takeTest(t);
    await golden(t, 'passport_no_score_light');
  });

  for (final (name, level, dark, scale) in [
    ('locked_light', 'A1', false, 1.0),
    ('locked_dark', null, true, 1.0),
    ('locked_large', null, false, 2.0),
    ('consent_light', 'A2', false, 1.0),
    ('consent_dark', 'A2', true, 1.0),
  ]) {
    testWidgets('passport golden $name', (t) async {
      await _open(t, await _rig(level), dark: dark, scale: scale);
      await golden(t, 'passport_$name');
    });
  }
}
