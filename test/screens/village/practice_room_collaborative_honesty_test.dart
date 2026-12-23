import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/village/practice_room_collaborative_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
    return ResponseBody.fromString(
      '{"error":"unavailable"}',
      503,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const Size _kSurface = Size(390, 1400);

Widget _host(Widget home) {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: _kSurface),
        child: ScreenUtilInit(
          designSize: _kSurface,
          builder: (_, __) => home,
        ),
      ),
    ),
  );
}

Future<void> _prepareSurface(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = _kSurface;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await ScreenUtil.ensureScreenSize();
}

Future<Room> _joinedRoom() async => Room();

Future<void> _pumpLive(
  WidgetTester tester, {
  String? languageTag,
}) async {
  await _prepareSurface(tester);
  await tester.pumpWidget(
    _host(
      PracticeRoomCollaborativeScreen(
        roomId: 'room-1',
        roomName: 'Evening practice',
        languageTag: languageTag,
        liveJoin: _joinedRoom,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void _expectNoInventedPracticeRoomCopy() {
  expect(find.text('Ẹ kú àárọ̀'), findsNothing);
  expect(find.text('Good morning'), findsNothing);
  expect(find.text('Greeting used before noon'), findsNothing);
  expect(find.text('Learner'), findsNothing);
  expect(find.text('User'), findsNothing);
  expect(find.text('Try again'), findsNothing);
  expect(find.text('General'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _FailingAdapter();
    ApiService.bindSharedDio(dio);
  });

  test('missing or blank language does not map to the Yoruba flashcard', () {
    expect(practiceRoomFlashcardForLanguage(null), isNull);
    expect(practiceRoomFlashcardForLanguage(''), isNull);
    expect(practiceRoomFlashcardForLanguage('   '), isNull);
    expect(practiceRoomFlashcardForLanguage('yo')?.front, 'Ẹ kú àárọ̀');
    expect(practiceRoomFlashcardForLanguage('yoruba')?.front, 'Ẹ kú àárọ̀');
    expect(practiceRoomFlashcardForLanguage('YO')?.front, 'Ẹ kú àárọ̀');
  });

  testWidgets(
    'missing language does not show the Yoruba fallback card',
    (tester) async {
      await _pumpLive(tester);
      _expectNoInventedPracticeRoomCopy();
      expect(find.text('Flashcard'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets(
    'blank language does not show the Yoruba fallback card',
    (tester) async {
      await _pumpLive(tester, languageTag: '  ');
      _expectNoInventedPracticeRoomCopy();
      expect(find.text('Flashcard'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored yo still shows the Yoruba card',
    (tester) async {
      await _pumpLive(tester, languageTag: 'yo');
      expect(find.text('Ẹ kú àárọ̀'), findsOneWidget);
      expect(find.text('Learner'), findsNothing);
      expect(find.text('User'), findsNothing);
      expect(find.text('Try again'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored yoruba still shows the Yoruba card',
    (tester) async {
      await _pumpLive(tester, languageTag: 'yoruba');
      expect(find.text('Ẹ kú àárọ̀'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets(
    'failed live practice-room load shows Retry, not Try again',
    (tester) async {
      await _prepareSurface(tester);
      await tester.pumpWidget(
        _host(
          const PracticeRoomCollaborativeScreen(
            roomId: 'room-1',
            roomName: 'Evening practice',
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(seconds: 3));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Ẹ kú àárọ̀'), findsNothing);
      expect(find.text('Learner'), findsNothing);
      expect(find.text('User'), findsNothing);

      await _unmount(tester);
    },
  );
}
