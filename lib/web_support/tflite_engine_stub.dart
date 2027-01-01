import 'dart:typed_data';

import 'package:lingafriq/services/lens/on_device_object_classifier.dart';

/// Web build: TFLite uses dart:ffi, which browsers don't have. Point & Say
/// falls back the same way it does when the model can't load.
class TflitePointSayEngine implements PointSayInferenceEngine {
  TflitePointSayEngine(Uint8List modelBytes) {
    throw UnsupportedError('On-device TFLite is not available on web');
  }

  @override
  void run(List<List<List<List<double>>>> input, List<List<double>> output) {}

  @override
  void close() {}
}
