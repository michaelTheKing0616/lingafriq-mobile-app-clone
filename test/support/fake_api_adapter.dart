import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:lingafriq/utils/api_service.dart';

/// Labelled fixture for code that calls [ApiService].
class FakeApiAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  int statusCode = 200;
  Object Function(RequestOptions options) respond = (_) => <String, Object>{
    'data': <Object>[],
  };

  static FakeApiAdapter bind() {
    final FakeApiAdapter adapter = FakeApiAdapter();
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.test/'))
      ..httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
    return adapter;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    await requestStream?.drain<void>();
    return ResponseBody.fromString(
      jsonEncode(respond(options)),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
