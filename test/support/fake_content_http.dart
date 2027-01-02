import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Labelled HTTP fixture for content screens that build their own Dio client.
class FakeContentHttp extends HttpOverrides {
  final List<Uri> uris = <Uri>[];
  final List<String> requestBodies = <String>[];
  int statusCode = 200;

  /// Returns the JSON body for a request.
  Object Function(Uri uri) respond = (Uri uri) => <String, Object>{};

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _CapturingHttpClient(this);
  }
}

class _CapturingHttpClient implements HttpClient {
  _CapturingHttpClient(this._capture);

  final FakeContentHttp _capture;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    return _CapturingHttpClientRequest(_capture, method, url);
  }

  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);

  @override
  Future<HttpClientRequest> postUrl(Uri url) => openUrl('POST', url);

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _CapturingHttpClientRequest implements HttpClientRequest {
  _CapturingHttpClientRequest(this._capture, this.method, this.uri);

  final FakeContentHttp _capture;

  @override
  final String method;

  @override
  final Uri uri;

  @override
  bool followRedirects = true;

  @override
  int maxRedirects = 5;

  @override
  int contentLength = -1;

  @override
  bool persistentConnection = true;

  @override
  bool bufferOutput = true;

  final List<int> _sent = <int>[];

  final _CapturingHttpHeaders _headers = _CapturingHttpHeaders();

  @override
  HttpHeaders get headers => _headers;

  @override
  void add(List<int> data) => _sent.addAll(data);

  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    await stream.forEach(_sent.addAll);
  }

  @override
  Future<HttpClientResponse> close() async {
    _capture.uris.add(uri);
    _capture.requestBodies.add(utf8.decode(_sent));
    return _CapturingHttpClientResponse(
      _capture.statusCode,
      jsonEncode(_capture.respond(uri)),
    );
  }

  @override
  Future<HttpClientResponse> get done => close();

  @override
  void abort([Object? exception, StackTrace? stackTrace]) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _CapturingHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  _CapturingHttpClientResponse(this.statusCode, String body)
    : _bytes = utf8.encode(body);

  @override
  final int statusCode;

  final List<int> _bytes;

  @override
  int get contentLength => _bytes.length;

  @override
  HttpHeaders get headers => _CapturingHttpHeaders(
    values: <String, List<String>>{
      HttpHeaders.contentTypeHeader: <String>['application/json'],
    },
  );

  @override
  bool get isRedirect => false;

  @override
  bool get persistentConnection => false;

  @override
  String get reasonPhrase => 'OK';

  @override
  List<RedirectInfo> get redirects => const <RedirectInfo>[];

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable(<List<int>>[_bytes]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _CapturingHttpHeaders implements HttpHeaders {
  _CapturingHttpHeaders({Map<String, List<String>>? values})
    : _values = values ?? <String, List<String>>{};

  final Map<String, List<String>> _values;

  @override
  List<String>? operator [](String name) => _values[name.toLowerCase()];

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {
    _values.putIfAbsent(name.toLowerCase(), () => <String>[]).add('$value');
  }

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    _values[name.toLowerCase()] = <String>['$value'];
  }

  @override
  void forEach(void Function(String name, List<String> values) action) {
    _values.forEach(action);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
