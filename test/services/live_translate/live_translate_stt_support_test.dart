import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/live_translate/live_translate_stt_support.dart';

void main() {
  test('language choices include english and yoruba and reject free text', () {
    expect(liveTranslateLanguageChoices(), containsAll(['english', 'yoruba']));
    expect(normalizeLiveTranslateLanguage('yoruba'), 'yoruba');
    expect(normalizeLiveTranslateLanguage('yo'), 'yoruba');
    expect(normalizeLiveTranslateLanguage('yorubaa'), isNull);
  });

  test('on-device STT supports english and not yoruba or igbo', () {
    expect(liveTranslateOnDeviceSttSupports('english'), isTrue);
    expect(liveTranslateOnDeviceSttSupports('yoruba'), isFalse);
    expect(liveTranslateOnDeviceSttSupports('igbo'), isFalse);
  });
}
