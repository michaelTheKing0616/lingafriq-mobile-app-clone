import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/lens/lens_language_chip.dart';

void main() {
  test('normalizeLensLanguageCode accepts list codes and rejects typos', () {
    expect(normalizeLensLanguageCode('yoruba'), 'yoruba');
    expect(normalizeLensLanguageCode('yo'), 'yoruba');
    expect(normalizeLensLanguageCode('yorubaa'), isNull);
  });
}
