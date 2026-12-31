import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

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

HistoricalPersonality fixture(String id, String name) => HistoricalPersonality(
      id: id,
      name: name,
      country: 'Nigeria',
      language: 'Yoruba',
      biography: 'fixture biography',
      achievements: const [],
      traits: const [],
      speechPatterns: const {},
      knowledgeTopics: const [],
      culturalContext: const {},
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('reply language is saved per persona and sent with every message',
      (tester) async {
    SharedPreferences.setMockInitialValues({'proficiency_language': 'fr'});
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final adapter = _Adapter();
    final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1/'))
      ..httpClientAdapter = adapter;

    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> open(HistoricalPersonality p) async {
      await tester.pumpWidget(const SizedBox.shrink());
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
            home: PersonalityChatScreen(personality: p),
          ),
        ),
      ));
      await settle();
    }

    bool selected(String mode) {
      final finder = find.ancestor(
        of: find.byKey(ValueKey('persona-reply-$mode')),
        matching: find.byType(Semantics),
      );
      return tester.widget<Semantics>(finder.first).properties.selected == true;
    }

    Future<void> choose(String mode) async {
      await tester.tap(find.byKey(ValueKey('persona-reply-$mode')));
      await settle();
      expect(selected(mode), isTrue);
    }

    Future<void> send() async {
      await tester.enterText(find.byType(TextField).last, 'Tell me about food');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.send));
      await settle();
    }

    final a = fixture('persona_a', 'Persona A');
    final b = fixture('persona_b', 'Persona B');
    await open(a);
    expect(find.text('My language'), findsOneWidget);
    expect(find.text('Yoruba'), findsOneWidget);
    expect(find.text('Mix'), findsOneWidget);
    expect(selected('mix'), isTrue);

    for (final mode in ['native', 'target', 'mix', 'native']) {
      await choose(mode);
      await tester.tap(find.text('Hint'));
      await tester.pump();
      expect(find.text('Hint 1/${personaReplyHintSteps(a, mode: mode, learnerLanguage: 'yoruba').length}'),
          findsOneWidget);
      await send();
      final sent = adapter.to('/chat/s1/message').last['context'];
      expect(sent['replyLanguage'], mode);
      expect(sent['proficiencyLanguage'], 'fr');
      expect(sent['target_language'], 'yoruba');
    }

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(personaReplyLanguageKey('persona_a', 1)), 'native');

    await open(b);
    expect(selected('mix'), isTrue);
    expect(adapter.to('/chat/start').last['initial_context']['replyLanguage'], 'mix');

    await open(a);
    expect(selected('native'), isTrue);
    expect(adapter.to('/chat/start').last['initial_context']['replyLanguage'], 'native');
    await send();
    expect(adapter.to('/chat/s1/message').last['context']['replyLanguage'], 'native');
    expect(find.text('This is an AI recreation based on sources.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
