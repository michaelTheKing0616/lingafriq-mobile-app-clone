import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_screen.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/onboarding_data_model.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/chat/live_classroom_screen_material3.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  bool failClassroomCreate = false;
  bool failTokens = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = '${options.path} ${options.uri.path}';
    if (path.contains('livekit-token')) {
      if (failTokens) {
        return ResponseBody.fromString(
          '{"error":"token unavailable"}',
          404,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      }
      return ResponseBody.fromString(
        '{"success":true,"data":{}}',
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    if (path.contains('/token')) {
      return ResponseBody.fromString(
        '{"success":true,"data":{}}',
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    if (options.method.toUpperCase() == 'POST' &&
        path.contains('tribes/classrooms')) {
      if (failClassroomCreate) {
        return ResponseBody.fromString(
          '{"error":"create failed"}',
          404,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      }
      return ResponseBody.fromString(
        '{"success":true,"data":{"id":"room-created"}}',
        201,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      '{"success":true,"data":{}}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _SeededOnboarding extends OnboardingNotifier {
  _SeededOnboarding(this.language);

  final String? language;

  @override
  OnboardingData build() {
    return OnboardingData(selectedLanguage: language);
  }
}

bool _requestedVillageToken(_RecordingAdapter adapter, String code) {
  return adapter.requests.any((request) {
    final path = '${request.path} ${request.uri.path}';
    return path.contains('/api/villages/$code/livekit-token') ||
        path.contains('villages/$code/livekit-token');
  });
}

Map<String, dynamic>? _createBody(_RecordingAdapter adapter) {
  for (final request in adapter.requests) {
    final path = '${request.path} ${request.uri.path}';
    if (request.method.toUpperCase() == 'POST' &&
        path.contains('tribes/classrooms')) {
      final data = request.data;
      if (data is Map) return Map<String, dynamic>.from(data);
      if (data is String && data.trim().isNotEmpty) {
        final decoded = jsonDecode(data);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      }
    }
  }
  return null;
}

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  String? onboardingLanguage,
  List<Override> extraOverrides = const [],
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 1600);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  SharedPreferences.setMockInitialValues(<String, Object>{
    'registration_age_band': 'adult',
    if (onboardingLanguage != null)
      'onboarding_data': OnboardingData(
        selectedLanguage: onboardingLanguage,
      ).toJson(),
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          SharedPreferencesProvider(prefs),
        ),
        onboardingProvider.overrideWith(
          () => _SeededOnboarding(onboardingLanguage),
        ),
        ...extraOverrides,
      ],
      child: ScreenUtilInit(
        designSize: const Size(800, 1600),
        builder: (_, __) => MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ),
      ),
    ),
  );
}

Future<void> _flush(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 900));
}

Future<void> _chooseLanguage(WidgetTester tester, String displayName) async {
  await tester.tap(find.byType(DropdownButtonFormField<String?>));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(find.text(displayName).last);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingAdapter adapter;
  late Dio dio;

  setUp(() {
    adapter = _RecordingAdapter();
    dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  test('missing or blank language stays unlabeled and does not invent a tag', () {
    expect(liveClassroomChosenLanguage(null), isNull);
    expect(liveClassroomChosenLanguage('  '), isNull);
    expect(liveClassroomLanguageDisplayName(null), isNull);
    expect(liveClassroomLanguageDisplayName(''), isNull);
    expect(liveClassroomVillageTokenLanguageCode(null), isNull);
    expect(liveClassroomVillageTokenLanguageCode('   '), isNull);

    final missing = liveClassroomCreateBody(name: 'Evening class');
    expect(missing.containsKey('language_tag'), isFalse);
    expect(missing['language_tag'], isNot('general'));
    expect(missing.values, isNot(contains('yoruba')));
    expect(missing.values, isNot(contains('swahili')));
  });

  test('explicit yoruba, hausa, and yo keep the stored language', () {
    expect(liveClassroomChosenLanguage('yoruba'), 'yoruba');
    expect(liveClassroomLanguageDisplayName('yoruba'), 'Yoruba');
    expect(liveClassroomVillageTokenLanguageCode('yoruba'), 'yo');
    expect(
      liveClassroomCreateBody(name: 'Yoruba class', language: 'yoruba'),
      <String, dynamic>{'name': 'Yoruba class', 'language_tag': 'yoruba'},
    );

    expect(liveClassroomChosenLanguage('hausa'), 'hausa');
    expect(liveClassroomLanguageDisplayName('hausa'), 'Hausa');
    expect(liveClassroomVillageTokenLanguageCode('hausa'), 'ha');
    expect(
      liveClassroomCreateBody(name: 'Hausa class', language: 'hausa')['language_tag'],
      'hausa',
    );

    expect(liveClassroomChosenLanguage('yo'), 'yo');
    expect(liveClassroomLanguageDisplayName('yo'), 'Yoruba');
    expect(liveClassroomVillageTokenLanguageCode('yo'), 'yo');
    expect(
      liveClassroomCreateBody(name: 'Yo class', language: 'yo')['language_tag'],
      'yo',
    );
  });

  testWidgets(
    'missing selected language does not open Polie as Yoruba',
    (tester) async {
      await _pump(tester, const LiveClassroomScreenMaterial3());
      await _flush(tester);

      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Pre-class with LingAI'), findsNothing);
      final unavailable = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, 'Unavailable'),
      );
      expect(unavailable.onPressed, isNull);

      await tester.tap(find.text('Unavailable'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(PolieWorkspaceScreen), findsNothing);
      expect(find.text('Yoruba'), findsNothing);
      expect(find.text('yoruba'), findsNothing);
    },
  );

  testWidgets(
    'create classroom with no selected language does not post language_tag general',
    (tester) async {
      await _pump(tester, const LiveClassroomScreenMaterial3());
      await _flush(tester);

      await tester.enterText(find.byType(TextField), 'Evening class');
      await tester.tap(find.text('Create Classroom'));
      await _flush(tester);

      final body = _createBody(adapter);
      expect(body, isNotNull);
      expect(body!['name'], 'Evening class');
      expect(body.containsKey('language_tag'), isFalse);
      expect(body['language_tag'], isNot('general'));
      expect(body.values, isNot(contains('general')));
      expect(body.values, isNot(contains('yoruba')));
    },
  );

  testWidgets('explicit yoruba still opens Polie as Yoruba', (tester) async {
    await _pump(tester, const LiveClassroomScreenMaterial3());
    await _flush(tester);

    await _chooseLanguage(tester, 'Yoruba');
    expect(find.text('Pre-class with LingAI'), findsOneWidget);

    await tester.tap(find.text('Pre-class with LingAI'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(PolieWorkspaceScreen), findsOneWidget);
    final polie = tester.widget<PolieWorkspaceScreen>(
      find.byType(PolieWorkspaceScreen),
    );
    expect(polie.targetLanguage, 'Yoruba');
    expect(polie.targetLanguage, isNot('Hausa'));
  });

  testWidgets('explicit hausa still opens Polie as Hausa', (tester) async {
    await _pump(tester, const LiveClassroomScreenMaterial3());
    await _flush(tester);

    await _chooseLanguage(tester, 'Hausa');
    await tester.tap(find.text('Pre-class with LingAI'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(PolieWorkspaceScreen), findsOneWidget);
    expect(
      tester
          .widget<PolieWorkspaceScreen>(find.byType(PolieWorkspaceScreen))
          .targetLanguage,
      'Hausa',
    );
  });

  testWidgets('explicit hausa still posts language_tag hausa', (tester) async {
    await _pump(tester, const LiveClassroomScreenMaterial3());
    await _flush(tester);

    await _chooseLanguage(tester, 'Hausa');
    await tester.enterText(find.byType(TextField), 'Hausa class');
    await tester.tap(find.text('Create Classroom'));
    await _flush(tester);

    final body = _createBody(adapter);
    expect(body, isNotNull);
    expect(body!['language_tag'], 'hausa');
    expect(body['language_tag'], isNot('general'));
  });

  testWidgets(
    'missing onboarding language does not request a swahili LiveKit token',
    (tester) async {
      await _pump(
        tester,
        const LiveClassroomScreenMaterial3(
          roomId: 'room-1',
          roomName: 'Igbo Circle',
        ),
      );
      await _flush(tester);

      expect(_requestedVillageToken(adapter, 'sw'), isFalse);
      expect(
        adapter.requests.any(
          (request) =>
              '${request.path} ${request.uri.path}'.contains('livekit-token'),
        ),
        isFalse,
      );
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    },
  );

  testWidgets('blank onboarding language does not request a swahili token', (
    tester,
  ) async {
    await _pump(
      tester,
      const LiveClassroomScreenMaterial3(
        roomId: 'room-1',
        roomName: 'Igbo Circle',
      ),
      onboardingLanguage: '  ',
    );
    await _flush(tester);

    expect(_requestedVillageToken(adapter, 'sw'), isFalse);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('stored hausa onboarding language requests the hausa token', (
    tester,
  ) async {
    await _pump(
      tester,
      const LiveClassroomScreenMaterial3(
        roomId: 'room-1',
        roomName: 'Igbo Circle',
      ),
      onboardingLanguage: 'hausa',
    );
    await _flush(tester);

    expect(_requestedVillageToken(adapter, 'ha'), isTrue);
    expect(_requestedVillageToken(adapter, 'sw'), isFalse);
  });

  testWidgets('stored yo onboarding language requests the yo token', (
    tester,
  ) async {
    await _pump(
      tester,
      const LiveClassroomScreenMaterial3(
        roomId: 'room-1',
        roomName: 'Igbo Circle',
      ),
      onboardingLanguage: 'yo',
    );
    await _flush(tester);

    expect(_requestedVillageToken(adapter, 'yo'), isTrue);
    expect(_requestedVillageToken(adapter, 'sw'), isFalse);
  });

  testWidgets('failed token load shows Retry', (tester) async {
    adapter.failTokens = true;
    await _pump(
      tester,
      const LiveClassroomScreenMaterial3(
        roomId: 'room-1',
        roomName: 'Igbo Circle',
      ),
      onboardingLanguage: 'hausa',
    );
    await _flush(tester);

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(_requestedVillageToken(adapter, 'ha'), isTrue);
    expect(_requestedVillageToken(adapter, 'sw'), isFalse);
  });
}
