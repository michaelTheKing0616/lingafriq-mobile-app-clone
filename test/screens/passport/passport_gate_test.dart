import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/navigation/unlock_stages.dart';
import 'package:lingafriq/screens/passport/passport_gate.dart';
import 'package:lingafriq/screens/passport/passport_proctored_session_screen.dart';
import 'package:lingafriq/services/passport/passport_service.dart';

import '../../onboarding_v2/harness.dart';

class _Service extends PassportService {
  final started = <(String, Map<String, dynamic>)>[];

  @override
  Future<PassportSessionStart> startSession({
    required String language,
    required String proctorMode,
    required Map<String, dynamic> integritySignals,
  }) async {
    started.add((language, integritySignals));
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
    passportLevelCheckProvider.overrideWithValue((_, {language}) async {
      _checks.add(language);
      if (_checkFails) throw StateError('closed');
      if (_result != null) {
        await JourneyProgressStore.noteValidatedLevel(_result!, language);
      }
    }),
  ],
);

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
