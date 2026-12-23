import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/chat/live_classroom_screen_material3.dart';
import 'package:lingafriq/widgets/livekit/livekit_video_widgets.dart';

void main() {
  test('classroom LiveKit helpers keep missing language and names unlabeled', () {
    expect(liveClassroomChosenLanguage(null), isNull);
    expect(liveClassroomChosenLanguage('  '), isNull);
    expect(liveClassroomLanguageDisplayName(null), isNull);
    expect(liveClassroomVillageTokenLanguageCode(null), isNull);

    final missingLanguage = liveClassroomCreateBody(name: 'Evening class');
    expect(missingLanguage.containsKey('language_tag'), isFalse);
    expect(missingLanguage.values, isNot(contains('yoruba')));
    expect(missingLanguage.values, isNot(contains('general')));
    expect(missingLanguage.values, isNot(contains('swahili')));

    expect(storedLiveKitParticipantName(null), isNull);
    expect(storedLiveKitParticipantName(''), isNull);
    expect(storedLiveKitParticipantInitial(null), '');
    expect(storedLiveKitParticipantName('Zainab'), 'Zainab');
  });
}
