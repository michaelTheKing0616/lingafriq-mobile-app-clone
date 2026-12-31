import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

/// LB-6: one streamed voice turn with the AI tutor or a historical persona.
/// Server events: transcript.partial, transcript.final, reply.sentence,
/// tts.audio, tts.unavailable, turn.complete, turn.interrupted, turn.error.
class VoiceTurnEvent {
  const VoiceTurnEvent(this.type, this.data);
  final String type;
  final Map<String, dynamic> data;
}

class RealtimeVoiceTurnClient {
  RealtimeVoiceTurnClient(this._dio);
  final Dio _dio;

  static const String sessionPath = '/api/ai/realtime/session';
  static const String turnPath = '/api/ai/realtime/turn';
  static const String cancelPath = '/api/ai/realtime/turn/cancel';
  static const String progressPath = '/api/ai/realtime/turn/progress';

  CancelToken? _active;

  Future<String> startSession({required String language}) async {
    try {
      final res = await _dio.post<dynamic>(sessionPath, data: {'language': language, 'mode': 'conversation'});
      final data = res.data;
      if (data is Map && data['sessionId'] != null) return data['sessionId'].toString();
    } catch (_) {
      // Fall through to a local id; turns still work over SSE.
    }
    return 'local-${DateTime.now().microsecondsSinceEpoch}';
  }

  Stream<VoiceTurnEvent> runTurn(Map<String, dynamic> body) async* {
    final cancel = CancelToken();
    _active = cancel;
    final Response<dynamic> res;
    try {
      res = await _dio.post<dynamic>(
        turnPath,
        data: {...body, 'mode': 'conversation'},
        options: Options(responseType: ResponseType.stream, headers: {'Accept': 'text/event-stream'}),
        cancelToken: cancel,
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      yield VoiceTurnEvent('turn.error', {
        'code': status == 429 ? 'quota_exceeded' : 'network',
        'fallback': 'text',
      });
      return;
    }
    final stream = res.data;
    if (stream is! ResponseBody) {
      yield const VoiceTurnEvent('turn.error', {'code': 'bad_stream', 'fallback': 'text'});
      return;
    }
    var event = '';
    final data = StringBuffer();
    await for (final chunk in stream.stream.cast<List<int>>().transform(utf8.decoder)) {
      for (final raw in chunk.split('\n')) {
        final line = raw.endsWith('\r') ? raw.substring(0, raw.length - 1) : raw;
        if (line.startsWith('event:')) {
          event = line.substring(6).trim();
        } else if (line.startsWith('data:')) {
          data.write(line.substring(5).trim());
        } else if (line.isEmpty && event.isNotEmpty) {
          Map<String, dynamic> parsed = {};
          try {
            final d = jsonDecode(data.toString());
            if (d is Map) parsed = Map<String, dynamic>.from(d);
          } catch (_) {}
          yield VoiceTurnEvent(event, parsed);
          event = '';
          data.clear();
        }
      }
    }
  }

  void abortActive() {
    _active?.cancel('barge_in');
    _active = null;
  }

  Future<String?> cancelTurn({required String turnId, required int spokenChars}) async {
    abortActive();
    try {
      final res = await _dio.post<dynamic>(cancelPath, data: {'turnId': turnId, 'spokenChars': spokenChars});
      final d = res.data;
      if (d is Map && d['spokenText'] is String) return d['spokenText'] as String;
    } catch (_) {}
    return null;
  }

  Future<void> reportProgress({required String turnId, required int spokenChars}) async {
    try {
      await _dio.post<dynamic>(progressPath, data: {'turnId': turnId, 'spokenChars': spokenChars});
    } catch (_) {}
  }
}

/// Incremental SSE parser exposed for tests.
List<VoiceTurnEvent> parseSseBlock(String block) {
  final out = <VoiceTurnEvent>[];
  var event = '';
  final data = StringBuffer();
  for (final raw in block.split('\n')) {
    final line = raw.trimRight();
    if (line.startsWith('event:')) event = line.substring(6).trim();
    if (line.startsWith('data:')) data.write(line.substring(5).trim());
    if (line.isEmpty && event.isNotEmpty) {
      final d = jsonDecode(data.toString());
      out.add(VoiceTurnEvent(event, d is Map ? Map<String, dynamic>.from(d) : {}));
      event = '';
      data.clear();
    }
  }
  return out;
}
