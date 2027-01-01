import 'dart:typed_data';

import 'package:tflite_flutter/tflite_flutter.dart';

import 'on_device_object_classifier.dart';

class TflitePointSayEngine implements PointSayInferenceEngine {
  TflitePointSayEngine(Uint8List modelBytes)
      : _interpreter = Interpreter.fromBuffer(modelBytes);

  final Interpreter _interpreter;

  @override
  void run(
    List<List<List<List<double>>>> input,
    List<List<double>> output,
  ) {
    _interpreter.run(input, output);
  }

  @override
  void close() => _interpreter.close();
}
