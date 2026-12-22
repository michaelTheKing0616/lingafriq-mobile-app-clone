import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/lens/point_say_model_store.dart';

class _BytesAdapter implements HttpClientAdapter {
  _BytesAdapter(this.bytes, {this.statusCode = 200});

  final List<int> bytes;
  final int statusCode;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls += 1;
    return ResponseBody.fromBytes(bytes, statusCode);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Directory temp;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('point-say-model-');
  });

  tearDown(() async {
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  test('downloads once, then serves the cached file', () async {
    final payload = Uint8List.fromList(List<int>.generate(32, (i) => i));
    final hash = sha256.convert(payload).toString();
    final adapter = _BytesAdapter(payload);
    final dio = Dio()..httpClientAdapter = adapter;
    final store = PointSayModelStore(
      dio: dio,
      cacheDirectory: () async => temp,
      downloadUrl: () => 'https://example.test/models/point_say.tflite',
      expectedSha256: hash,
    );

    final first = await store.loadBytes();
    final second = await store.loadBytes();

    expect(first, payload);
    expect(second, payload);
    expect(adapter.calls, 1);
  });

  test('rejects a download whose SHA-256 does not match', () async {
    final adapter = _BytesAdapter(Uint8List.fromList(<int>[1, 2, 3]));
    final dio = Dio()..httpClientAdapter = adapter;
    final store = PointSayModelStore(
      dio: dio,
      cacheDirectory: () async => temp,
      downloadUrl: () => 'https://example.test/models/point_say.tflite',
      expectedSha256: kPointSayModelSha256,
    );

    expect(store.loadBytes(), throwsStateError);
  });
}
