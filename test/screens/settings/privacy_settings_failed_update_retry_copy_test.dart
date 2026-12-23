import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('failed privacy setting updates say Retry, not Try again', () {
    final String source = File(
      'lib/screens/settings/privacy_settings_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        'We could not update training contribution right now. Retry when you are online.',
      ),
    );
    expect(
      source,
      contains(
        'Training contribution settings need a connection. Retry when you are online.',
      ),
    );
    expect(
      source,
      contains(
        'We could not save your choice. Check your connection and Retry.',
      ),
    );
    expect(
      source,
      contains(
        'We could not update voice storage right now. Retry when you are online.',
      ),
    );
    expect(
      source,
      contains(
        'Voice storage settings are not available offline yet. Connect and Retry.',
      ),
    );

    expect(source, isNot(contains('Try again')));
    expect(source, isNot(contains('try again')));

    expect(
      source,
      contains(
        'We removed your clips from future training runs and queued any saved ones for removal.',
      ),
    );
    expect(
      source,
      contains(
        'We turned off recording storage. Any saved clips will be removed within 30 days.',
      ),
    );
  });
}