import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/screens/onboarding/v2/onboarding_journey.dart';
import 'package:lingafriq/services/account_link_service.dart';
import 'package:lingafriq/services/age_band_service.dart';
import 'package:lingafriq/services/age_tier_service.dart';
import 'package:lingafriq/services/guardian_flow_service.dart';
import 'package:lingafriq/services/journey_age_sync.dart';
import 'package:lingafriq/services/journey_avatar_service.dart';
import 'package:lingafriq/services/journey_placement_source.dart';
import 'package:lingafriq/services/journey_platform.dart';
import 'package:lingafriq/services/journey_voice_service.dart';
import 'package:lingafriq/services/notification_permission_service.dart';
import 'package:lingafriq/services/onboarding_state_service.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import 'kit.dart';

export 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
export 'kit.dart';

final pack = StarterPack.parse(File(starterPackAsset).readAsStringSync());

/// The shipped pack with a recording on every word of [code].
StarterPack voicedPack(String code) {
  final j = jsonDecode(File(starterPackAsset).readAsStringSync()) as Map;
  for (final l in j['languages'] as List) {
    if (l['code'] != code) continue;
    for (final w in l['words'] as List) {
      w['audio'] = 'clips/${w['id']}.mp3';
    }
  }
  return StarterPack.parse(jsonEncode(j));
}

SyllableToneOverlayRow syllable(String label, bool? ok, [double c = 0.9]) =>
    SyllableToneOverlayRow(
      label: label,
      expectedToneLabel: 'high',
      correct: ok,
      confidence: c,
      nativeContour: const [],
      learnerContour: const [],
    );

class FakeAudio implements JourneyAudio {
  final played = <String>[];
  bool works = true;
  @override
  Future<bool> play(String clip, {bool slow = false}) async {
    played.add(clip);
    return works;
  }

  @override
  Future<void> stop() async {}
}

class FakeRecorder implements JourneyRecorder {
  MicAccess now = MicAccess.granted;
  MicAccess onAsk = MicAccess.granted;
  final discarded = <String>[];
  int asked = 0, settings = 0;
  @override
  Future<MicAccess> access() async => now;
  @override
  Future<MicAccess> request() async {
    asked++;
    return now = onAsk;
  }

  @override
  Future<bool> start() async => true;
  @override
  Future<String?> stop() async => 'take.wav';
  @override
  Future<void> discard(String path) async => discarded.add(path);
  @override
  Future<void> openSettings() async => settings++;
}

class FakeScorer implements JourneyScorer {
  LensScoreOutcome outcome = LensScoreOutcome(
    phase: ToneOverlayStatus.scored,
    syllables: [syllable('kú', true)],
  );
  int calls = 0;
  @override
  Future<LensScoreOutcome> score({
    required String audioPath,
    required String expectedText,
    required String language,
  }) async {
    calls++;
    return outcome;
  }
}

class FakeLink implements AccountLinkGateway {
  @override
  bool isSignedIn = false;
  Set<LinkMethod> missing = {};
  LinkOutcome outcome = LinkOutcome.linked;
  bool mergeWorks = true;
  final merged = <Map<String, Object?>>[];

  LinkOutcome _enter() {
    if (outcome == LinkOutcome.linked) isSignedIn = true;
    return outcome;
  }

  @override
  bool supports(LinkMethod m) => !missing.contains(m);
  @override
  Future<LinkOutcome> linkWithProvider(LinkMethod m) async => _enter();
  @override
  Future<LinkOutcome> sendEmailLink(String email) async =>
      outcome == LinkOutcome.linked ? LinkOutcome.linkSent : outcome;
  @override
  Future<LinkOutcome> verifyEmailLink(String token) async => _enter();
  @override
  Future<LinkOutcome> signInWithPasskey() async => _enter();
  @override
  Future<LinkOutcome> addPasskey() async => _enter();
  @override
  Future<bool> merge(Map<String, Object?> payload) async {
    if (mergeWorks) merged.add(payload);
    return mergeWorks;
  }
}

class FakeAge implements JourneyAgeGateway {
  AgeTierAssignmentResult result = AgeTierAssignmentResult(
    ok: true,
    tier: 'adult',
  );
  AgeTierStatus known = AgeTierStatus(assigned: false);
  bool down = false;
  final sent = <int>[];
  @override
  Future<AgeTierAssignmentResult> assign(int birthYear) async {
    if (down) throw StateError('offline');
    sent.add(birthYear);
    return result;
  }

  @override
  Future<AgeTierStatus> status() async => known;
}

class FakeReminders implements ReminderGateway, ReminderStatusReader {
  bool allow = true;
  bool allowedInSettings = false;
  @override
  Future<bool> isAllowed() async => allowedInSettings;
  int asked = 0, settings = 0;
  int? hour;
  @override
  Future<bool> requestPermission() async {
    asked++;
    return allow;
  }

  @override
  Future<void> schedule(int hour, int minute) async => this.hour = hour;
  @override
  Future<void> openSettings() async => settings++;
}

class FakeAvatars implements JourneyAvatarStore {
  var config = const UserAvatarConfig();
  bool works = true;
  @override
  UserAvatarConfig load() => config;
  @override
  Future<bool> save(UserAvatarConfig c) async {
    if (works) config = c;
    return works;
  }
}

class FakeGuardian implements GuardianGateway {
  GuardianStatus now = GuardianStatus.needsContact;
  @override
  bool get isAvailable => true;
  @override
  Future<GuardianStatus> requestConsent(String contact) async =>
      now = GuardianStatus.pending;
  @override
  Future<GuardianStatus> status() async => now;
}

List<Map<String, Object?>> irtBank() => [
  for (final skill in ['listening', 'reading', 'speaking'])
    for (var i = 0; i < 4; i++)
      {
        'id': '$skill$i',
        'skill': skill,
        'prompt': 'Prompt $skill $i',
        'options': skill == 'speaking' ? <String>[] : ['Right', 'Other'],
        'answer': skill == 'speaking' ? -1 : 0,
        'a': 1.5,
        'b': -1.5 + i,
        'audio': skill == 'listening' ? 'clip.mp3' : null,
      },
];

const adult = LearnerProfile(language: 'yo', ageBand: AgeBand.adult);

/// One learner's device with every outside service faked.
class Rig {
  Rig._(this.prefs);
  final SharedPreferences prefs;
  var now = DateTime(2027, 1, 4, 10);
  final audio = FakeAudio();
  final mic = FakeRecorder();
  final scorer = FakeScorer();
  final link = FakeLink();
  final reminders = FakeReminders();
  final avatars = FakeAvatars();
  final age = FakeAge();
  int avatarUploads = 0;
  bool avatarUploadWorks = true;
  GuardianGateway guardian = const UnavailableGuardianGateway();
  StarterPack? content = pack;
  List<Map<String, Object?>> bank = [];
  bool online = true;
  final events = <(String, Map<String, Object?>)>[];
  final outbox = <Map<String, Object?>>[];
  final locales = <String>[];
  JourneyOutbox? queue;
  int entered = 0, signIns = 0, retakes = 0;
  late ProviderContainer container;

  static Future<Rig> create({
    JourneyStep? at,
    LearnerProfile profile = adult,
    JourneyRecord? progress,
    String? unit,
    int index = 0,
    Map<String, Object> prefs = const {},
  }) async {
    final band = at == null ? null : profile.ageBand;
    final year = switch (band) {
      AgeBand.child => 2018,
      AgeBand.teen => 2011,
      _ => 1995,
    };
    SharedPreferences.setMockInitialValues({
      if (band != null) ...{
        AgeBandService.yearKey: year,
        AgeBandService.bandKey: band.name,
      },
      if (progress != null)
        JourneyProgressStore.key: jsonEncode(progress.toJson()),
      ...prefs,
    });
    final rig = Rig._(await SharedPreferences.getInstance());
    if (at != null) {
      await OnboardingStateService(rig.prefs).saveStep(
        step: 1,
        replace: true,
        answer: JourneyState(
          profile: profile,
          step: at,
          stack: at.isOneWay || at == JourneyStep.welcome
              ? const []
              : const [JourneyStep.welcome],
          lessonUnit: unit,
          lessonIndex: index,
        ).toJson(),
      );
    }
    return rig;
  }

  List<Override> get overrides => [
    sharedPreferencesProvider.overrideWithValue(
      SharedPreferencesProvider(prefs),
    ),
    journeyClockProvider.overrideWithValue(() => now),
    starterPackProvider.overrideWith(
      (ref) async => content ?? (throw const FormatException('broken')),
    ),
    journeyTelemetryProvider.overrideWithValue((e, p) => events.add((e, p))),
    journeyOnlineProvider.overrideWith((ref) async => online),
    journeyAgeGatewayProvider.overrideWithValue(age),
    journeyAvatarUploadProvider.overrideWithValue(() async {
      if (avatarUploadWorks) avatarUploads++;
      return avatarUploadWorks;
    }),
    journeyOutboxProvider.overrideWithValue(
      queue ?? (p) async => outbox.add(p),
    ),
    journeyLocaleProvider.overrideWithValue((c) async => locales.add(c)),
    journeyDeviceCountriesProvider.overrideWithValue(const ['NG']),
    journeyAudioProvider.overrideWithValue(audio),
    journeyRecorderProvider.overrideWithValue(mic),
    journeyScorerProvider.overrideWithValue(scorer),
    accountLinkGatewayProvider.overrideWithValue(link),
    accountLinkServiceProvider.overrideWithValue(
      AccountLinkService(prefs, link, now: () => now),
    ),
    reminderGatewayProvider.overrideWithValue(reminders),
    journeyAvatarStoreProvider.overrideWithValue(avatars),
    guardianGatewayProvider.overrideWithValue(guardian),
    journeyPlacementSourceProvider.overrideWithValue((_) async => bank),
    journeyExitsProvider.overrideWithValue(
      JourneyExits(
        signIn: (_) => signIns++,
        enterApp: (_) => entered++,
        retake: (_) async => retakes++,
      ),
    ),
  ];

  /// A fresh controller over the same storage, as after an app kill.
  Future<JourneyController> boot() async {
    container = ProviderContainer(overrides: overrides, retry: (_, _) => null);
    addTearDown(container.dispose);
    await container.read(starterPackProvider.future);
    return controller;
  }

  JourneyController get controller =>
      container.read(journeyControllerProvider.notifier);
  JourneyState get state => container.read(journeyControllerProvider);
  JourneyStep get step => state.step;
  LearnerProfile get profile => state.profile;

  List<Map<String, Object?>> sent(String event) => [
    for (final (e, p) in events)
      if (e == event) p,
  ];

  Future<void> pump(
    WidgetTester tester, {
    Widget home = const OnboardingJourney(),
    double scale = 1,
    bool dark = false,
    String locale = 'en',
    Size size = phone,
    bool reduced = false,
    bool settle = true,
  }) async {
    container = ProviderContainer(overrides: overrides, retry: (_, _) => null);
    addTearDown(container.dispose);
    await pumpJourney(
      tester,
      home,
      container: container,
      scale: scale,
      dark: dark,
      locale: locale,
      size: size,
      reduced: reduced,
      settle: settle,
    );
  }
}

Finder key(String k) => find.byKey(Key(k));
Future<void> tapKey(WidgetTester t, String k) => tapOn(t, key(k));
Future<void> next(WidgetTester t) => tapKey(t, 'journey-next');

/// Goldens at three text scales plus dark, and layout checks on a small
/// phone, in Arabic and with reduced motion.
void screenGoldens(
  String name,
  Future<Rig> Function() make, {
  Widget home = const OnboardingJourney(),
  Future<void> Function(WidgetTester)? act,
}) {
  Future<void> show(
    WidgetTester t, {
    double scale = 1,
    bool dark = false,
    String locale = 'en',
    Size size = phone,
    bool reduced = false,
  }) async {
    final rig = await make();
    await rig.pump(
      t,
      home: home,
      scale: scale,
      dark: dark,
      locale: locale,
      size: size,
      reduced: reduced,
    );
    if (act != null) {
      await act(t);
      await settleJourney(t);
    }
  }

  for (final scale in [1.0, 1.5, 2.0]) {
    testWidgets('$name at text scale $scale', (t) async {
      await show(t, scale: scale);
      await golden(t, '${name}_$scale');
    });
  }
  testWidgets('$name in dark', (t) async {
    await show(t, dark: true);
    await golden(t, '${name}_dark');
  });
  testWidgets('$name holds on a small phone, in Arabic, reduced motion', (
    t,
  ) async {
    await show(t, size: smallPhone, reduced: true);
    expect(t.takeException(), isNull);
    await show(t, locale: 'ar', scale: 2, size: smallPhone);
    expect(t.takeException(), isNull);
    await show(t, locale: 'fr');
    expect(t.takeException(), isNull);
  });
  testWidgets('$name meets tap target and label guidelines', (t) async {
    final handle = t.ensureSemantics();
    await show(t);
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
