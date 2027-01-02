import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/navigation/hub_village.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/contribute/native_speaker_contribution_screen.dart';
import 'package:lingafriq/screens/village/villages_hub_screen.dart';
import 'package:lingafriq/screens/voice_contribution/voice_contribution_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/adult_age_policy.dart';

class _RouteResponse {
  const _RouteResponse({required this.statusCode, required this.body});

  final int statusCode;
  final String body;
}

class _HonestyAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  _RouteResponse prompts = const _RouteResponse(
    statusCode: 200,
    body: '{"prompts":[]}',
  );
  _RouteResponse stats = const _RouteResponse(
    statusCode: 200,
    body: '{"totals":{"approved":1,"pending":0}}',
  );
  _RouteResponse submit = const _RouteResponse(
    statusCode: 201,
    body: '{"ok":true}',
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
    final String path = '${options.method} ${options.path} ${options.uri.path}';
    final _RouteResponse response;
    if (path.contains('/api/voice/contributions/prompts')) {
      response = prompts;
    } else if (path.contains('/api/voice/contributions/stats/')) {
      response = stats;
    } else if (path.contains('/api/voice/contributions') &&
        options.method == 'POST') {
      response = submit;
    } else {
      response = const _RouteResponse(statusCode: 404, body: '{"ok":false}');
    }
    return ResponseBody.fromString(
      response.body,
      response.statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _SignedInSpeaker extends UserProvider {
  _SignedInSpeaker({this.language});

  final String? language;

  @override
  ProfileModel? build() {
    return ProfileModel(
      id: 7,
      email: 'speaker@example.com',
      username: 'speaker',
      first_name: 'Amina',
      last_name: 'Yusuf',
      is_current_user: true,
      rank: null,
      nationality: 'NG',
      agree_to_privacy_terms: true,
      avatar: null,
      completed_point: 0,
      learningLanguage: language,
    );
  }
}

class _FakeFilePicker extends FilePicker {
  _FakeFilePicker(this.path);

  final String path;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    return FilePickerResult(<PlatformFile>[
      PlatformFile(path: path, name: 'clip.wav', size: 4),
    ]);
  }
}

late _HonestyAdapter _adapter;
late SharedPreferences _prefs;

Widget _host(Widget home, {String? language, bool signedIn = true}) {
  return ProviderScope(
    overrides: [
      adultAgePolicy(),
      if (signedIn)
        userProvider.overrideWith(() => _SignedInSpeaker(language: language)),
    ],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
}

Future<void> _setLargeSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 40,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
  tester.takeException();
}

void _expectNoVoiceMessages() {
  expect(
    _adapter.requests.where((request) {
      final path = '${request.path} ${request.uri.path}';
      return path.contains('/voice-messages') ||
          (path.contains('/api/villages/') && path.contains('voice-messages'));
    }),
    isEmpty,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _prefs = await SharedPreferences.getInstance();
    _adapter = _HonestyAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(dio);
    FilePicker.platform = _FakeFilePicker('/tmp/voice-honesty-clip.wav');
  });

  test(
    'stored contribution id is required and invented prompt labels stay out',
    () {
      expect(storedVoiceContributionId(<String, dynamic>{'ok': true}), isNull);
      expect(
        storedVoiceContributionId(<String, dynamic>{'id': 'contrib-1'}),
        'contrib-1',
      );
      expect(parseStoredVoicePrompts(<String, dynamic>{'ok': true}), isNull);
      expect(
        parseStoredVoicePrompts(<String, dynamic>{
          'prompts': <Map<String, dynamic>>[
            <String, dynamic>{'id': 'p1', 'text': 'Sannu'},
          ],
        })!.single['text'],
        'Sannu',
      );
      final prompt = RecordingPrompt.fromJson(<String, dynamic>{
        'id': 'p1',
        'text': 'Sannu',
      });
      expect(prompt.instructions, isEmpty);
      expect(prompt.category, isEmpty);
      expect(prompt.instructions, isNot('Speak naturally'));
      expect(prompt.category, isNot('words'));
    },
  );

  testWidgets('voice contribution shows stored prompts and no Yoruba default', (
    tester,
  ) async {
    await _setLargeSurface(tester);
    _adapter.prompts = const _RouteResponse(
      statusCode: 200,
      body: '{"prompts":[{"id":"p1","text":"Sannu","translation":"Hello"}]}',
    );

    await tester.pumpWidget(_host(const VoiceContributionScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Select language'));

    expect(find.text('YORUBA'), findsNothing);
    expect(find.text('Select language'), findsWidgets);
    expect(find.text('Sannu'), findsNothing);
    await _unmount(tester);

    await _prefs.setString('learning_language', 'hausa');
    await tester.pumpWidget(
      _host(const VoiceContributionScreen(), language: 'hausa'),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Sannu'));

    expect(find.text('HAUSA'), findsOneWidget);
    expect(find.text('Sannu'), findsOneWidget);
    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('Speak naturally'), findsNothing);
    expect(find.text('YORUBA'), findsNothing);
    _expectNoVoiceMessages();
    await _unmount(tester);
  });

  testWidgets('failed prompt load shows Retry and does not look empty', (
    tester,
  ) async {
    await _setLargeSurface(tester);
    _adapter.prompts = const _RouteResponse(
      statusCode: 400,
      body: '{"error":"nope"}',
    );

    await tester.pumpWidget(
      _host(const VoiceContributionScreen(), language: 'hausa'),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsWidgets);
    expect(find.text('Could not load prompts'), findsOneWidget);
    expect(find.text('No prompts available'), findsNothing);

    _adapter.prompts = const _RouteResponse(
      statusCode: 200,
      body: '{"prompts":[{"id":"p2","text":"Barka"}]}',
    );
    await tester.tap(find.byKey(VoiceContributionScreen.retryKey));
    await tester.pump();
    await _pumpUntil(tester, find.text('Barka'));
    expect(find.text('Barka'), findsOneWidget);
    _expectNoVoiceMessages();
    await _unmount(tester);
  });

  testWidgets('failed stats load shows Retry', (tester) async {
    await _setLargeSurface(tester);
    _adapter.stats = const _RouteResponse(
      statusCode: 400,
      body: '{"error":"stats"}',
    );
    _adapter.prompts = const _RouteResponse(
      statusCode: 200,
      body: '{"prompts":[{"id":"p1","text":"Sannu"}]}',
    );

    await tester.pumpWidget(
      _host(const VoiceContributionScreen(), language: 'hausa'),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Could not load contribution stats'));

    expect(find.text('Could not load contribution stats'), findsOneWidget);
    expect(find.byKey(VoiceContributionScreen.statsRetryKey), findsOneWidget);
    _expectNoVoiceMessages();
    await _unmount(tester);
  });

  testWidgets('failed submit does not look successful', (tester) async {
    await _setLargeSurface(tester);
    _adapter.prompts = const _RouteResponse(
      statusCode: 200,
      body: '{"prompts":[{"id":"p1","text":"Sannu"}]}',
    );
    _adapter.submit = const _RouteResponse(
      statusCode: 201,
      body: '{"ok":true}',
    );

    final audio = File('/tmp/voice-honesty-clip.wav');
    audio.writeAsBytesSync(<int>[1, 2, 3, 4]);
    FilePicker.platform = _FakeFilePicker(audio.path);

    await tester.pumpWidget(
      _host(const VoiceContributionScreen(), language: 'hausa'),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Sannu'));
    await tester.tap(find.text('Sannu'));
    await tester.pump();
    await tester.tap(find.text('Select Audio File'));
    await tester.pump();
    await _pumpUntil(tester, find.text('Submit Contribution'));
    await tester.ensureVisible(find.text('Submit Contribution'));
    final submitButton = tester.widget<PanAfricanButton>(
      find.byType(PanAfricanButton),
    );
    await tester.runAsync(() async {
      submitButton.onPressed?.call();
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await _pumpUntil(tester, find.text('Failed to submit contribution'));

    expect(find.text('Thank you for your contribution! 🎉'), findsNothing);
    expect(find.text('Failed to submit contribution'), findsOneWidget);
    _expectNoVoiceMessages();
    await _unmount(tester);
  });

  testWidgets('live Village Contribute is not stuck empty', (tester) async {
    await _setLargeSurface(tester);
    await _prefs.setString('learning_language', 'hausa');
    _adapter.prompts = const _RouteResponse(
      statusCode: 200,
      body: '{"prompts":[{"id":"p1","text":"Sannu","translation":"Hello"}]}',
    );

    await tester.pumpWidget(
      _host(const VillagesHubScreen(), language: 'hausa'),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(VillageHub.openAnywayKey('create')));
    await tester.tap(find.byKey(VillageHub.openAnywayKey('create')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(VillageHub.contributeKey));
    await tester.pump();
    await _pumpUntil(tester, find.text('Help Teach Your Language'));

    expect(find.byType(NativeSpeakerContributionScreen), findsOneWidget);
    expect(
      tester
          .widget<NativeSpeakerContributionScreen>(
            find.byType(NativeSpeakerContributionScreen),
          )
          .live,
      isTrue,
    );
    expect(find.byKey(NativeSpeakerContributionScreen.emptyKey), findsNothing);
    expect(find.text('No prompt is ready.'), findsNothing);

    await tester.ensureVisible(
      find.text(
        'I agree to contribute my voice recordings for language learning purposes under CC-BY license.',
      ),
    );
    await tester.tap(
      find.text(
        'I agree to contribute my voice recordings for language learning purposes under CC-BY license.',
      ),
    );
    await tester.pump();
    if (find.text('Start Contributing').evaluate().isNotEmpty) {
      await tester.ensureVisible(find.text('Start Contributing'));
      await tester.tap(find.text('Start Contributing'));
      await tester.pump();
    }
    await _pumpUntil(tester, find.text('Sannu'));

    expect(find.text('Sannu'), findsOneWidget);
    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('Speak naturally'), findsNothing);
    expect(find.text('Hausa'), findsWidgets);
    _expectNoVoiceMessages();
    expect(
      _adapter.requests.where((request) {
        final path = '${request.path} ${request.uri.path}';
        return path.contains('/api/voice/contributions/prompts');
      }),
      isNotEmpty,
    );
    await _unmount(tester);
  });

  testWidgets('native speaker live load does not default to Yoruba', (
    tester,
  ) async {
    await _setLargeSurface(tester);
    await tester.pumpWidget(
      _host(const NativeSpeakerContributionScreen.live(), signedIn: true),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Choose a language to load prompts'));

    expect(find.text('Choose a language to load prompts'), findsOneWidget);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.byKey(NativeSpeakerContributionScreen.emptyKey), findsNothing);
    _expectNoVoiceMessages();
    await _unmount(tester);
  });
}
