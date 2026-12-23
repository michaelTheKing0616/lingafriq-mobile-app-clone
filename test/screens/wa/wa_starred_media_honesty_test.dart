import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/wa/wa_media_gallery_screen.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/screens/wa/wa_starred_messages_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _HonestyAdapter implements HttpClientAdapter {
  _HonestyAdapter();

  final List<RequestOptions> requests = <RequestOptions>[];
  int starredStatus = 200;
  String starredBody = '{"data":[]}';
  int conversationsStatus = 200;
  String conversationsBody = '{"data":[]}';
  int messagesStatus = 200;
  String messagesBody = '{"data":{"docs":[]}}';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = '${options.path} ${options.uri.path}';
    if (path.contains('/voice-messages')) {
      return _json('{"error":"voice-messages must not be requested"}', 500);
    }
    if (path.contains('/api/wa/messages/starred')) {
      return _json(starredBody, starredStatus);
    }
    if (path.contains('/api/wa/conversations')) {
      return _json(conversationsBody, conversationsStatus);
    }
    if (path.contains('/chat/private/')) {
      return _json(messagesBody, messagesStatus);
    }
    return _json('{"ok":false}', 404);
  }

  ResponseBody _json(String body, int statusCode) {
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Widget _host(Widget home) {
  return MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(size: Size(390, 844)),
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => home,
      ),
    ),
  );
}

Future<void> _setSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await ScreenUtil.ensureScreenSize();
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

bool _requestedVoiceMessages(_HonestyAdapter adapter) {
  return adapter.requests.any((request) {
    final path = '${request.path} ${request.uri.path}';
    return path.contains('/voice-messages') ||
        path.contains('/api/villages/') && path.contains('voice-messages');
  });
}

void _expectNoStarredSamples() {
  expect(find.textContaining('Nanga def'), findsNothing);
  expect(find.textContaining('Wolof'), findsNothing);
  expect(find.textContaining('Amina'), findsNothing);
  expect(find.textContaining('Yoruba'), findsNothing);
  expect(find.textContaining('Asante'), findsNothing);
  expect(find.textContaining('Swahili'), findsNothing);
  expect(find.textContaining('Jërejëf'), findsNothing);
  expect(find.textContaining('Sundiata'), findsNothing);
}

void _expectNoGallerySamples() {
  expect(find.text('yoruba-grammar-guide.org'), findsNothing);
  expect(find.text('african-languages.blog'), findsNothing);
  expect(find.text('Lesson Notes.pdf'), findsNothing);
  expect(find.text('Phrase Checklist.docx'), findsNothing);
  expect(find.text('Shared 2 days ago'), findsNothing);
  expect(find.text('Shared 1 week ago'), findsNothing);
  expect(find.text('220 KB'), findsNothing);
  expect(find.text('78 KB'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _HonestyAdapter adapter;

  setUp(() async {
    const MethodChannel channel =
        MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      if (methodCall.method == 'getApplicationDocumentsDirectory') {
        return Directory.systemTemp.path;
      }
      return null;
    });
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await SharedPreferences.getInstance();
    adapter = _HonestyAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  testWidgets(
    'starred screen hides sample rows and shows empty Retry',
    (tester) async {
      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaStarredMessagesScreen()));
      await _pumpUntil(tester, find.text('No starred messages yet'));

      expect(find.text('No starred messages yet'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoStarredSamples();
      expect(_requestedVoiceMessages(adapter), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'starred failed load shows Retry and does not look like a sample list',
    (tester) async {
      adapter.starredStatus = 401;
      adapter.starredBody = '{"error":"unauthorized"}';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaStarredMessagesScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Could not load starred messages.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('No starred messages yet'), findsNothing);
      _expectNoStarredSamples();
      expect(_requestedVoiceMessages(adapter), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'starred screen shows stored items only',
    (tester) async {
      adapter.starredBody = '''
{
  "data": [
    {
      "message": "Stored greeting from chat",
      "message_type": "text",
      "timestamp": "2026-12-01T18:00:00.000Z"
    }
  ]
}
''';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaStarredMessagesScreen()));
      await _pumpUntil(tester, find.text('Stored greeting from chat'));

      expect(find.text('Stored greeting from chat'), findsOneWidget);
      expect(find.text('TEXT'), findsOneWidget);
      _expectNoStarredSamples();
      expect(find.text('Retry'), findsNothing);
      expect(_requestedVoiceMessages(adapter), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'starred item without a stored learning language is not saved to My Words',
    (tester) async {
      adapter.starredBody = '''
{
  "data": [
    {
      "message": "Stored greeting from chat",
      "message_type": "text",
      "timestamp": "2026-12-01T18:00:00.000Z"
    }
  ]
}
''';
      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaStarredMessagesScreen()));
      await _pumpUntil(tester, find.text('Stored greeting from chat'));

      final save = find.byKey(
        const ValueKey<String>(
          'starred-save-my-words-Stored greeting from chat',
        ),
      );
      expect(save, findsOneWidget);
      await tester.tap(save);
      await _pumpUntil(
        tester,
        find.text('Choose a learning language before saving to My Words.'),
      );
      expect(
        find.text('Choose a learning language before saving to My Words.'),
        findsOneWidget,
      );
      expect(find.text('Saved to My Words.'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'starred item saves stored text to My Words in the stored language',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'yoruba',
      });
      await tester.runAsync(() async {
        await LocalDatabaseService().init();
      });
      adapter.starredBody = '''
{
  "data": [
    {
      "message": "Ẹ kú àárọ̀",
      "message_type": "text",
      "timestamp": "2026-12-01T18:00:00.000Z"
    }
  ]
}
''';
      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaStarredMessagesScreen()));
      await _pumpUntil(tester, find.text('Ẹ kú àárọ̀'));

      await tester.runAsync(() async {
        await tester.tap(
          find.byKey(
            const ValueKey<String>('starred-save-my-words-Ẹ kú àárọ̀'),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await _pumpUntil(tester, find.text('Saved to My Words.'));
      expect(find.text('Saved to My Words.'), findsOneWidget);
      final saved = LocalDatabaseService().getAllVocabulary().where(
            (v) => v.word == 'Ẹ kú àárọ̀',
          );
      expect(saved, isNotEmpty);
      expect(saved.first.language, 'yoruba');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'media gallery hides placeholder tiles, fake links, and fake docs',
    (tester) async {
      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaMediaGalleryScreen()));
      await _pumpUntil(tester, find.text('No shared media yet'));

      expect(find.text('No shared media yet'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoGallerySamples();
      expect(_requestedVoiceMessages(adapter), isFalse);

      await tester.tap(find.text('Links'));
      await tester.pumpAndSettle();
      expect(find.text('No shared links yet'), findsOneWidget);
      _expectNoGallerySamples();

      await tester.tap(find.text('Docs'));
      await tester.pumpAndSettle();
      expect(find.text('No shared docs yet'), findsOneWidget);
      _expectNoGallerySamples();
      expect(_requestedVoiceMessages(adapter), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'media gallery failed load shows Retry and does not look like samples',
    (tester) async {
      adapter.conversationsStatus = 500;
      adapter.conversationsBody = '{"error":"unavailable"}';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaMediaGalleryScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Could not load media gallery.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('No shared media yet'), findsNothing);
      _expectNoGallerySamples();
      expect(_requestedVoiceMessages(adapter), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'media gallery shows stored media, links, and docs only',
    (tester) async {
      adapter.conversationsBody = '''
{
  "data": [
    {
      "_id": "private_1_2",
      "participants": [
        {"id": 1, "username": "ada"},
        {"id": 2, "username": "kofi"}
      ]
    }
  ]
}
''';
      adapter.messagesBody = '''
{
  "data": {
    "docs": [
      {
        "_id": "m-image",
        "message_type": "image",
        "file_url": "https://cdn.example.test/stored-photo.jpg",
        "message": ""
      },
      {
        "_id": "m-link",
        "message_type": "text",
        "message": "See https://stored.example.test/notes"
      },
      {
        "_id": "m-doc",
        "message_type": "document",
        "file_name": "Stored Notes.pdf",
        "file_url": "https://cdn.example.test/stored-notes.pdf",
        "file_size": 12
      }
    ]
  }
}
''';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaMediaGalleryScreen()));
      await _pumpUntil(tester, find.byType(Image));

      _expectNoGallerySamples();
      expect(find.text('Retry'), findsNothing);

      await tester.tap(find.text('Links'));
      await tester.pumpAndSettle();
      expect(find.text('https://stored.example.test/notes'), findsOneWidget);
      _expectNoGallerySamples();

      await tester.tap(find.text('Docs'));
      await tester.pumpAndSettle();
      expect(find.text('Stored Notes.pdf'), findsOneWidget);
      expect(find.text('12 B'), findsOneWidget);
      _expectNoGallerySamples();
      expect(_requestedVoiceMessages(adapter), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
