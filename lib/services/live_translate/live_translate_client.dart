import 'package:dio/dio.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/services/env_config.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

/// Live (hybrid) translate: create an HTTP session, then stream on-device STT
/// text segments over the existing Socket.IO connection used by the backend.
class LiveTranslateSessionResponse {
  LiveTranslateSessionResponse({
    required this.sessionId,
    required this.socketToken,
    required this.socketPath,
    required this.expiresAtMs,
  });

  final String sessionId;
  final String socketToken;
  final String socketPath;
  final int expiresAtMs;

  factory LiveTranslateSessionResponse.fromJson(Map<String, dynamic> json) {
    return LiveTranslateSessionResponse(
      sessionId: json['sessionId']?.toString() ?? '',
      socketToken: json['token']?.toString() ?? '',
      socketPath: json['socketPath']?.toString() ?? '/socket.io',
      expiresAtMs: (json['expiresAt'] is num)
          ? (json['expiresAt'] as num).toInt()
          : int.tryParse(json['expiresAt']?.toString() ?? '') ?? 0,
    );
  }
}

typedef LiveTranslateServerCallback = void Function(Map<String, dynamic> event);

/// Primary Socket.IO transports: WebSocket first, then HTTP long-polling.
List<String> liveTranslateSocketTransports() => ['websocket', 'polling'];

/// Retry transport when the first connection attempt (upgrade + fallback) fails.
List<String> liveTranslatePollingOnlyTransports() => ['polling'];

io.OptionBuilder liveTranslateSocketOptionBuilder(
  String socketToken,
  List<String> transports,
) {
  return io.OptionBuilder()
      .setTransports(transports)
      .setAuth({'token': socketToken})
      .enableForceNew()
      .enableReconnection();
}

/// Thin Socket.IO wrapper aligned with `live_translate_event` on the server.
class LiveTranslateRealtimeClient {
  io.Socket? _socket;
  int _connectEpoch = 0;
  bool _pollingRetryUsed = false;

  bool get isConnected => _socket?.connected == true;

  /// Origin only, e.g. `https://admin.lingafriq.com` (no path).
  static String socketOrigin() {
    final base = EnvConfig.backendBaseUrl.trim();
    final uri = Uri.parse(base);
    if (uri.hasScheme && uri.host.isNotEmpty) {
      return uri.origin;
    }
    return base;
  }

  void connect({
    required String socketToken,
    void Function(dynamic data)? onAnyError,
    void Function()? onConnect,
    void Function(dynamic reason)? onDisconnect,
    void Function(dynamic error)? onConnectError,
    required LiveTranslateServerCallback onServerEvent,
  }) {
    disconnect();
    _pollingRetryUsed = false;
    final epoch = _connectEpoch;
    final origin = socketOrigin();

    void attachHandlers(io.Socket socket, {required bool retryWithPollingOnError}) {
      socket.on('connect', (_) {
        if (epoch != _connectEpoch || !identical(_socket, socket)) return;
        onConnect?.call();
      });
      socket.on('disconnect', (reason) {
        if (epoch != _connectEpoch || !identical(_socket, socket)) return;
        onDisconnect?.call(reason);
      });
      socket.on('error', (e) {
        if (epoch != _connectEpoch || !identical(_socket, socket)) return;
        onAnyError?.call(e);
      });
      socket.on('connect_error', (e) {
        if (epoch != _connectEpoch || !identical(_socket, socket)) return;
        if (!retryWithPollingOnError || _pollingRetryUsed) {
          onConnectError?.call(e);
          return;
        }
        _pollingRetryUsed = true;
        try {
          socket.disconnect();
        } catch (_) {}
        final retrySocket = io.io(
          origin,
          liveTranslateSocketOptionBuilder(
            socketToken,
            liveTranslatePollingOnlyTransports(),
          ).build(),
        );
        _socket = retrySocket;
        attachHandlers(retrySocket, retryWithPollingOnError: false);
        retrySocket.connect();
      });
      socket.on(
        'live_translate_event',
        (dynamic data) {
          if (epoch != _connectEpoch) return;
          if (data is Map<String, dynamic>) {
            onServerEvent(data);
          } else if (data is Map) {
            onServerEvent(Map<String, dynamic>.from(data));
          }
        },
      );
    }

    final socket = io.io(
      origin,
      liveTranslateSocketOptionBuilder(
        socketToken,
        liveTranslateSocketTransports(),
      ).build(),
    );
    _socket = socket;
    attachHandlers(socket, retryWithPollingOnError: true);
    socket.connect();
  }

  void disconnect() {
    _connectEpoch++;
    try {
      _socket?.disconnect();
    } catch (_) {}
    _socket = null;
  }

  void emitClientEvent(Map<String, dynamic> payload) {
    final s = _socket;
    if (s == null || !s.connected) {
      throw StateError('Socket not connected');
    }
    s.emit('live_translate_event', payload);
  }

  /// POST `/api/live-translate/session` — requires authenticated Dio (Bearer).
  static Future<LiveTranslateSessionResponse> createSession(
    Dio dio, {
    required Map<String, dynamic> body,
  }) async {
    final res = await dio.post<Map<String, dynamic>>(
      ApiContract.liveTranslate.session,
      data: body,
    );
    final data = res.data;
    if (data == null) {
      throw StateError('Empty session response');
    }
    return LiveTranslateSessionResponse.fromJson(data);
  }
}
