import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/live_translate/live_translate_client.dart';

void main() {
  group('LiveTranslateRealtimeClient transports', () {
    test('default transports prefer websocket with polling fallback', () {
      final transports = liveTranslateSocketTransports();
      expect(transports.first, 'websocket');
      expect(transports, contains('polling'));
    });

    test('polling-only transports used for connect retry', () {
      expect(liveTranslatePollingOnlyTransports(), ['polling']);
    });
  });
}