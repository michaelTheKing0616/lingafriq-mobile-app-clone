import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_screen_widget.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/app_theme.dart';
import 'package:lingafriq/services/ai/conversation_persistence_service.dart';
import 'package:lingafriq/services/journey_account_scope.dart';
import 'package:lingafriq/services/offline/persisted_outbox_service.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _shotDir = String.fromEnvironment('LINGAI_SHOT_DIR');
const String _suggestionA = 'Ẹ ṣé púpọ̀!';
const String _suggestionB = 'Omi tútù dà?';

class _OfflineAdapter implements HttpClientAdapter {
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
      '{"error":"offline"}',
      503,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Widget _host() {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://example.test/',
      validateStatus: (int? status) => true,
    ),
  );
  dio.httpClientAdapter = _OfflineAdapter();
  ApiService.bindSharedDio(dio);
  return ProviderScope(
    overrides: [client.overrideWithValue(dio)],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (BuildContext context, Widget? _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PolieWorkspaceScreen(
            sourceLanguage: 'English',
            targetLanguage: 'Yoruba',
            initialMode: PolieMode.conversation,
          ),
        );
      },
    ),
  );
}

Future<void> _shoot(WidgetTester tester, String name) async {
  if (_shotDir.isEmpty) return;
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary).first,
    );
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_shotDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

Future<void> _settle(WidgetTester tester, [Finder? until]) async {
  for (var i = 0; i < (until == null ? 6 : 60); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    tester.takeException();
    if (until != null && until.evaluate().isNotEmpty) return;
  }
}

Future<void> _seedConversation() async {
  final DateTime now = DateTime.now();
  await ConversationPersistenceService().saveLocal(
    ConversationDoc(
      conversationId: 'shot-conversation',
      title: 'Conversation',
      language: 'Yoruba',
      persona: 'encouraging_mentor',
      createdAt: now,
      lastUpdated: now,
      turns: <PersistedTurn>[
        PersistedTurn(
          role: 'user',
          text: 'Tell me how to ask for water politely.',
          language: 'Yoruba',
          createdAt: now,
        ),
        PersistedTurn(
          role: 'assistant',
          text: 'Ẹ jọ̀wọ́, ṣé mo lè rí omi mu?',
          language: 'Yoruba',
          englishTranslation: 'Please, may I have some water to drink?',
          correction: const PersistedCorrection(
            tier: 'correct',
            hasCorrection: true,
            wasCorrect: true,
            correction: 'Ẹ jọ̀wọ́, ẹ fún mi ní omi.',
            note: '',
          ),
          suggestedReplies: const <String>[_suggestionA, _suggestionB],
          newVocab: const <PersistedVocab>[
            PersistedVocab(word: 'Ẹ jọ̀wọ́', meaning: 'please'),
            PersistedVocab(word: 'omi', meaning: 'water'),
          ],
          createdAt: now,
        ),
      ],
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final Directory dir =
        Directory.systemTemp.createTempSync('lingai-phrase-');
    const MethodChannel channel =
        MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      return dir.path;
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.llfbandit.record/messages'),
      (MethodCall call) async => null,
    );
    final String manifestJson =
        await rootBundle.loadString('FontManifest.json');
    final List<dynamic> families = jsonDecode(manifestJson) as List<dynamic>;
    for (final dynamic fam in families) {
      final Map<String, dynamic> f = (fam as Map).cast<String, dynamic>();
      final FontLoader loader = FontLoader(f['family'] as String);
      for (final dynamic a in f['fonts'] as List<dynamic>) {
        final String asset = ((a as Map)['asset']) as String;
        loader.addFont(rootBundle.load(asset));
      }
      await loader.load();
    }
    final String flutterRoot =
        Platform.environment['FLUTTER_ROOT'] ?? '/home/box/flutter';
    final File icons = File(
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (icons.existsSync()) {
      final FontLoader il = FontLoader('MaterialIcons')
        ..addFont(
          Future<ByteData>.value(ByteData.sublistView(icons.readAsBytesSync())),
        );
      await il.load();
    }
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{
      JourneyAccountScope.ownerKey: '7',
    });
  });

  testWidgets(
    'tapping a reply opens Tone Lens and meaning, and saves offline',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.runAsync(_seedConversation);
      await tester.runAsync(PersistedOutboxService.instance.ensureOpen);
      await tester.pumpWidget(RepaintBoundary(child: _host()));
      for (var i = 0; i < 80; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        tester.takeException();
        if (find.text(_suggestionA).evaluate().isNotEmpty) break;
      }
      await tester.pump(const Duration(milliseconds: 600));
      tester.takeException();
      final Finder line = find.text('Ẹ jọ̀wọ́, ṣé mo lè rí omi mu?').first;
      await tester.ensureVisible(line);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Study this phrase'), findsOneWidget);
      await _shoot(tester, 'bubble');
      await tester.tap(line);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();

      final Finder sheet = find.byType(BottomSheet);
      expect(sheet, findsOneWidget);
      Finder inSheet(String text) =>
          find.descendant(of: sheet, matching: find.text(text));
      expect(inSheet('Tone Lens'), findsOneWidget);
      expect(inSheet('Please, may I have some water to drink?'), findsOneWidget);
      expect(inSheet('Save phrase'), findsOneWidget);
      await _settle(tester, inSheet('please'));
      expect(inSheet('please'), findsOneWidget);
      await _shoot(tester, 'sheet');

      final before = PersistedOutboxService.instance.pendingCount;
      await tester.tap(inSheet('Save phrase'));
      final queued = find.descendant(
        of: sheet,
        matching: find.textContaining('Saved on this phone'),
      );
      await _settle(tester, queued);
      expect(queued, findsOneWidget);
      expect(PersistedOutboxService.instance.pendingCount, before + 1);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 40));
      while (tester.takeException() != null) {}
    },
  );
}
