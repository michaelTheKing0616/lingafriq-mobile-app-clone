// Source contract: pronunciation feedback retry uses Retry, not Try Again.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _widgetPath = 'lib/widgets/voice/pronunciation_feedback_widget.dart';

String _codeWithoutComments(String path) {
  final file = File(path);
  expect(file.existsSync(), isTrue, reason: '$path must exist');
  return file
      .readAsStringSync()
      .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
      .replaceAll(RegExp(r'//[^\n]*'), '');
}

void main() {
  test('FeedbackCard retry action label is Retry when shouldRetry', () {
    final code = _codeWithoutComments(_widgetPath);

    expect(code, contains('class FeedbackCard'));
    expect(code, contains('response.shouldRetry && onRetry != null'));
    expect(code, contains("const Text('Retry')"));
    expect(code, isNot(contains("'Try Again'")));
    expect(code, contains("const Text('Continue')"));
  });
}