import 'dart:typed_data';
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/voice/realtime_voice_chat_screen.dart';
import 'package:lingafriq/services/ai/polie_voice_input_service.dart';
import 'package:lingafriq/services/realtime_voice_turn_client.dart';

class _FakeMic extends VoiceChatMic {
  final _ctrl = StreamController<PolieVoiceTranscript>.broadcast();
  bool available = true;
  @override
  Stream<PolieVoiceTranscript> get transcripts => _ctrl.stream;
  @override
  Future<bool> initialize() async => available;
  @override
  Future<void> start({required String language}) async {}
  @override
  Future<void> stop() async {}
  void say(String text, {bool isFinal = false}) =>
      _ctrl.add(PolieVoiceTranscript(text: text, isFinal: isFinal, confidence: 1));
}

class _FakePlayer implements VoiceChatPlayer {
  final played = <int>[];
  int stops = 0;
  Completer<void>? hold;
  @override
  Future<void> play(List<int> bytes) async {
    played.add(bytes.length);
    if (hold != null) await hold!.future;
  }

  @override
  Future<void> stop() async {
    stops++;
    hold?.complete();
    hold = null;
  }
}

class _FakeTurns extends RealtimeVoiceTurnClient {
  _FakeTurns() : super(Dio());
  final bodies = <Map<String, dynamic>>[];
  List<VoiceTurnEvent> script = const [];
  int cancels = 0;
  Completer<void>? gate;

  @override
  Future<String> startSession({required String language}) async => 'sess';

  @override
  Stream<VoiceTurnEvent> runTurn(Map<String, dynamic> body) async* {
    bodies.add(body);
    for (final e in script) {
      yield e;
    }
    if (gate != null) await gate!.future;
  }

  @override
  Future<String?> cancelTurn({required String turnId, required int spokenChars}) async {
    cancels++;
    gate?.complete();
    gate = null;
    return null;
  }

  @override
  void abortActive() {}

  @override
  Future<void> reportProgress({required String turnId, required int spokenChars}) async {}
}

class _RecordingMic extends _FakeMic {
  @override
  Future<Uint8List?> stopRecording() async => Uint8List.fromList([82, 73, 70, 70]);
}

void main() {
  testWidgets('uploads recorded audio with the device transcript and persona context', (tester) async {
    final turns = _FakeTurns()
      ..script = const [
        VoiceTurnEvent('reply.sentence', {'text': 'Mo wà.'}),
        VoiceTurnEvent('turn.complete', {'reply': 'Mo wà.'}),
      ];
    await tester.pumpWidget(MaterialApp(
      home: RealtimeVoiceChatScreen(
        language: 'Yoruba',
        partner: 'persona',
        personaName: 'Queen Amina',
        personaId: 'queen-amina',
        requestContext: const {'target_language': 'Yoruba'},
        mic: _RecordingMic(),
        player: _FakePlayer(),
        turnClient: turns,
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('This is an AI recreation based on sources.'), findsOneWidget);
    await tester.tap(find.text('Type'));
    await tester.pumpAndSettle();
    // Typed turns carry no audio; spoken turns upload the recording.
    await tester.enterText(find.byKey(const Key('voice_text_field')), 'Báwo ni');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(turns.bodies.single.containsKey('audioBase64'), isFalse);
    expect(turns.bodies.single['personaId'], 'queen-amina');
    expect((turns.bodies.single['requestContext'] as Map)['replyLanguage'], 'mix');
  });

  testWidgets('voice chat shows partial transcript, streams reply captions, keeps going', (tester) async {
    final mic = _FakeMic();
    final turns = _FakeTurns()
      ..script = const [
        VoiceTurnEvent('reply.sentence', {'text': 'Ẹ káàsán!'}),
        VoiceTurnEvent('turn.complete', {'reply': 'Ẹ káàsán!'}),
      ];
    await tester.pumpWidget(MaterialApp(
      home: RealtimeVoiceChatScreen(
        language: 'Yoruba',
        partner: 'persona',
        personaName: 'Queen Amina',
        mic: mic,
        player: _FakePlayer(),
        turnClient: turns,
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Voice chat with Queen Amina'), findsOneWidget);
    expect(find.text('Listening…'), findsOneWidget);

    mic.say('Ẹ kú');
    await tester.pump();
    await tester.pump();
    expect(find.text('Ẹ kú'), findsOneWidget);

    mic.say('Ẹ kú ilé', isFinal: true);
    await tester.pumpAndSettle();
    expect(turns.bodies.single['transcript'], 'Ẹ kú ilé');
    expect(turns.bodies.single['replyLanguage'], 'mix');
    expect(find.text('Ẹ káàsán!'), findsOneWidget);
    // Open-ended: after the reply the chat listens again.
    expect(find.text('Listening…'), findsOneWidget);
    expect(find.text('Push to talk'), findsOneWidget);
    expect(find.text('Type'), findsOneWidget);
  });

  testWidgets('barge-in stops playback and cancels the turn', (tester) async {
    final mic = _FakeMic();
    final player = _FakePlayer()..hold = Completer<void>();
    final turns = _FakeTurns()
      ..gate = Completer<void>()
      ..script = const [
        VoiceTurnEvent('reply.sentence', {'text': 'Mo wà dáadáa, ẹ ṣé. Njẹ́ o ti jẹun?'}),
        VoiceTurnEvent('tts.audio', {'audioBase64': 'UklGRg==', 'mime': 'audio/wav'}),
      ];
    await tester.pumpWidget(MaterialApp(
      home: RealtimeVoiceChatScreen(language: 'Yoruba', mic: mic, player: player, turnClient: turns),
    ));
    await tester.pumpAndSettle();
    mic.say('Báwo ni', isFinal: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(player.played, isNotEmpty);

    mic.say('Dúró');
    await tester.pumpAndSettle();
    expect(player.stops, greaterThan(0));
    expect(turns.cancels, 1);
  });

  testWidgets('falls back to text when speech recognition is unavailable', (tester) async {
    final mic = _FakeMic()..available = false;
    await tester.pumpWidget(MaterialApp(
      home: RealtimeVoiceChatScreen(language: 'Yoruba', mic: mic, player: _FakePlayer(), turnClient: _FakeTurns()),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('voice_text_field')), findsOneWidget);
    expect(find.textContaining('type instead'), findsOneWidget);
  });

  test('SSE parser reads event blocks', () {
    final events = parseSseBlock('event: transcript.partial\ndata: {"text":"báwo"}\n\nevent: turn.complete\ndata: {"reply":"ok"}\n\n');
    expect(events.map((e) => e.type), ['transcript.partial', 'turn.complete']);
    expect(events.first.data['text'], 'báwo');
  });
}
