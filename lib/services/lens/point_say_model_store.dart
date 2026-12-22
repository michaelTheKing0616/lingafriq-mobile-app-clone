/// Delivers the Point & Say MobileNetV4 weights after install.
///
/// The 15 MB TFLite file is not packed in the store APK. The first Lens
/// classification downloads it once, checks SHA-256, and caches it on disk.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:lingafriq/services/env_config.dart';
import 'package:path_provider/path_provider.dart';

/// SHA-256 of `assets/models/point_say_mobilenetv4.tflite` in this repo.
const String kPointSayModelSha256 =
    'f85589b09c857d61bacba2ae5bd9f9398f3d663f7bd114a76ad6a5c60bb72f6c';

const String kPointSayModelFileName = 'point_say_mobilenetv4.tflite';

/// HTTPS URL for the post-install model. Override with `--dart-define`.
String pointSayModelDownloadUrl() {
  const override = String.fromEnvironment('POINT_SAY_MODEL_URL');
  if (override.trim().isNotEmpty) return override.trim();
  final base = EnvConfig.cdnUrl.replaceAll(RegExp(r'/$'), '');
  return '$base/models/$kPointSayModelFileName';
}

typedef PointSayModelBytesLoader = Future<Uint8List> Function();

/// Loads cached weights or downloads them. Side effect: writes the cache file.
class PointSayModelStore {
  PointSayModelStore({
    Dio? dio,
    Future<Directory> Function()? cacheDirectory,
    String Function()? downloadUrl,
    this.expectedSha256 = kPointSayModelSha256,
  })  : _dio = dio ?? Dio(),
        _cacheDirectory = cacheDirectory ?? getApplicationSupportDirectory,
        _downloadUrl = downloadUrl ?? pointSayModelDownloadUrl;

  final Dio _dio;
  final Future<Directory> Function() _cacheDirectory;
  final String Function() _downloadUrl;
  final String expectedSha256;

  Future<File> cacheFile() async {
    final dir = await _cacheDirectory();
    final folder = Directory('${dir.path}/models');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    return File('${folder.path}/$kPointSayModelFileName');
  }

  Future<Uint8List> loadBytes() async {
    final file = await cacheFile();
    if (await file.exists()) {
      final cached = await file.readAsBytes();
      if (_matchesHash(cached)) return cached;
      await file.delete();
    }

    final response = await _dio.get<List<int>>(
      _downloadUrl(),
      options: Options(
        responseType: ResponseType.bytes,
        followRedirects: true,
        receiveTimeout: const Duration(minutes: 2),
      ),
    );
    final data = response.data;
    if (data == null || data.isEmpty) {
      throw StateError('Point & Say model download returned no bytes');
    }
    final bytes = Uint8List.fromList(data);
    if (!_matchesHash(bytes)) {
      throw StateError('Point & Say model download failed the integrity check');
    }
    await file.writeAsBytes(bytes, flush: true);
    return bytes;
  }

  bool _matchesHash(Uint8List bytes) {
    return sha256.convert(bytes).toString() == expectedSha256;
  }
}

/// Default classifier loader: download/cache, never the APK asset bundle.
Future<ByteData> loadPointSayModelBytes(String asset) async {
  if (asset != 'assets/models/point_say_mobilenetv4.tflite') {
    throw ArgumentError.value(asset, 'asset', 'unexpected Point & Say model');
  }
  final bytes = await PointSayModelStore().loadBytes();
  return ByteData.sublistView(bytes);
}
