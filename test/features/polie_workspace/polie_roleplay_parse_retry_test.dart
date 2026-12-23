import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _handlersPath =
    'lib/features/polie_workspace/build_host/polie_workspace_host_handlers_2.dart';

void main() {
  test('failed Polie roleplay parse uses Retry, not Try again', () {
    final String source = File(_handlersPath).readAsStringSync();

    expect(
      source,
      contains(
        "english: '(Polie could not parse this response. Retry!)'",
      ),
    );
    expect(
      source,
      isNot(
        contains(
          "english: '(Polie could not parse this response. Try again!)'",
        ),
      ),
    );
    expect(
      source,
      contains(
        "'There was a parsing error. Please try your line again.'",
      ),
    );
  });
}