import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/personalities/personality_chat_screen.dart';
import 'package:lingafriq/services/ai/historical_personality_service.dart';

class _User extends UserProvider {
  @override
  ProfileModel? build() => ProfileModel(
        id: 1,
        email: 'learner@example.com',
        username: 'learner',
        first_name: 'Test',
        last_name: 'Learner',
        is_current_user: true,
        rank: null,
        nationality: 'Nigeria',
        agree_to_privacy_terms: true,
        avatar: null,
        completed_point: 0,
        level: 'A2',
        learningLanguage: 'yoruba',
      );
}

class _Adapter implements HttpClientAdapter {
  final List<MapEntry<String, Map<String, dynamic>>> requests = [];
  int replies = 0;
  bool failNextMessage = false;

  List<Map<String, dynamic>> to(String part) => requests
      .where((r) => r.key.contains(part))
      .map((r) => r.value)
      .toList();

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream,
      Future<void>? cancelFuture) async {
    final path = options.uri.toString();
    final data = options.data;
    final body = data is Map
        ? Map<String, dynamic>.from(data)
        : data is String && data.isNotEmpty
            ? Map<String, dynamic>.from(jsonDecode(data) as Map)
            : <String, dynamic>{};
    requests.add(MapEntry(path, body));
    var status = 200;
    Object result = <String, dynamic>{};
    if (path.contains('/chat/start')) {
      status = 201;
      result = {
        'data': {
          'session_id': 's1',
          'personality_id': 'mandela_nelson',
          'user_id': '1',
          'messages': [],
          'created_at': DateTime.now().toIso8601String(),
          'context': {},
        }
      };
    } else if (path.contains('/chat/s1/message')) {
      if (failNextMessage) {
        failNextMessage = false;
        status = 429;
        result = {'error': 'Too many requests', 'code': 'rate_limited'};
      } else {
        replies++;
        result = {
          'data': {
            'response': {
              'role': 'personality',
              'content': 'Persona reply $replies',
              'timestamp': DateTime.now().toIso8601String(),
            }
          }
        };
      }
    } else if (path.contains('/api/rewards/learning-event')) {
      result = {
        'data': {'cowries_awarded': 10, 'duplicate': false}
      };
    }
    return ResponseBody.fromString(jsonEncode(result), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('persona chat stays open after the dismissible reward note',
      (tester) async {
    const viewport = Size(390, 1800);
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final adapter = _Adapter();
    final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1/'))
      ..httpClientAdapter = adapter;
    final personality = HistoricalPersonality(
      id: 'mandela_nelson',
      name: 'Nelson Mandela',
      country: 'South Africa',
      language: 'English/Xhosa',
      biography: 'fixture biography',
      achievements: const [],
      traits: const [],
      speechPatterns: const {},
      knowledgeTopics: const [],
      culturalContext: const {},
    );

    await tester.pumpWidget(ProviderScope(
      overrides: [
        client.overrideWithValue(dio),
        userProvider.overrideWith(_User.new),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PersonalityChatScreen(personality: personality),
        ),
      ),
    ));

    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> send(String text) async {
      final input = find.byType(TextField).last;
      expect(tester.widget<TextField>(input).enabled ?? true, isTrue);
      await tester.enterText(input, text);
      await tester.pump();
      final button = find.ancestor(
          of: find.byIcon(Icons.send), matching: find.byType(IconButton));
      expect(tester.widget<IconButton>(button).onPressed, isNotNull);
      await tester.tap(button);
      await settle();
    }

    await settle();
    final start = adapter.to('/chat/start');
    expect(start, hasLength(1));
    expect(start.single['initial_context'], {
      'replyLanguage': 'mix',
      'target_language': 'yoruba',
      'learner_level': 'A2',
    });

    for (var i = 1; i <= 3; i++) {
      await send('Question $i');
      expect(find.text('Persona reply $i'), findsOneWidget);
    }
    expect(adapter.to('/api/rewards/learning-event'), hasLength(1));
    final note = find.byKey(const ValueKey('persona-reward-note'));
    expect(note, findsOneWidget);
    expect(find.ancestor(of: note, matching: find.byType(ListView)),
        findsOneWidget);
    expect(find.text('You earned Cowries for this conversation.'),
        findsOneWidget);
    expect(find.text('Conversation complete'), findsNothing);

    await send('A completely new topic');
    expect(find.text('Persona reply 4'), findsOneWidget);

    await tester.tap(find.byTooltip('Dismiss note'));
    await tester.pump();
    expect(note, findsNothing);

    adapter.failNextMessage = true;
    await send('Please try this again');
    expect(tester.widget<TextField>(find.byType(TextField).last).controller!.text,
        'Please try this again');
    // Retry the restored message through the keyboard in the same session.
    await tester.showKeyboard(find.byType(TextField).last);
    tester.widget<TextField>(find.byType(TextField).last).onSubmitted!(
      'Please try this again',
    );
    await settle();
    expect(find.text('Persona reply 5'), findsOneWidget);

    await tester.tap(find.text('Dismiss'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Dismiss'), findsNothing);
    await send('One more follow-up');
    expect(find.text('Persona reply 6'), findsOneWidget);
    expect(adapter.to('/chat/start'), hasLength(1));
    expect(adapter.to('/api/rewards/learning-event'), hasLength(1));
    for (final m in adapter.to('/chat/s1/message')) {
      expect(m['context']['target_language'], 'yoruba');
      expect(m['context']['learner_level'], 'A2');
    }
    expect(find.text('This is an AI recreation based on sources.'),
        findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });
}
