import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unused fallback vocab payload is removed so it cannot invent lesson words', () {
    final String models = File(
      'lib/features/polie_workspace/polie_workspace_models_tail.dart',
    ).readAsStringSync();
    expect(models, isNot(contains('fallbackVocabPayload')));
    expect(models, isNot(contains('Think of EKO as learning in action.')));
    expect(models, isNot(contains("word: 'learning'")));
  });

  test('vocab loading does not call a fallback vocab payload', () {
    final String handlers = File(
      'lib/features/polie_workspace/build_host/polie_workspace_host_handlers_3.dart',
    ).readAsStringSync();
    expect(handlers, isNot(contains('fallbackVocabPayload')));
  });
}
