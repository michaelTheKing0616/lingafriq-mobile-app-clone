import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/chat/dm_safety_policy.dart';
import 'package:lingafriq/services/guarded_messaging_service.dart';
import 'package:lingafriq/services/social/revived_social.dart';

void main() {
  group('DM offer policy', () {
    test('unknown peer age is treated as minor', () {
      expect(dmAgeBandFromMap(null), DmAgeBand.unknown);
      expect(dmAgeBandFromMap(const <String, dynamic>{}), DmAgeBand.unknown);
      expect(dmAgeIsMinorOrUnknown(DmAgeBand.unknown), isTrue);
      expect(dmAgeIsMinorOrUnknown(DmAgeBand.minor), isTrue);
      expect(dmAgeIsMinorOrUnknown(DmAgeBand.adult), isFalse);
    });

    test('adult client does not offer a DM to unknown or under-18 peers', () {
      expect(
        mayOfferDirectMessage(viewer: DmAgeBand.adult, peer: DmAgeBand.unknown),
        isFalse,
      );
      expect(
        mayOfferDirectMessage(viewer: DmAgeBand.adult, peer: DmAgeBand.minor),
        isFalse,
      );
      expect(
        mayOfferDirectMessage(viewer: DmAgeBand.adult, peer: DmAgeBand.adult),
        isTrue,
      );
      expect(
        GuardedMessagingService.adultMayOfferDirectMessage(
          viewerAgeBand: 'adult',
          peer: const <String, dynamic>{},
        ),
        isFalse,
      );
      expect(
        revivedAdultMayOfferDirectMessage(
          viewer: SocialAgeBand.adult,
          peer: socialAgeBandFromPeer(const <String, dynamic>{}),
        ),
        isFalse,
      );
    });

    test('birth year under 18 is a minor and missing band stays unknown', () {
      expect(
        dmAgeBandFromMap(const <String, dynamic>{
          'birth_year': 2012,
        }, nowYear: 2026),
        DmAgeBand.minor,
      );
      expect(
        dmAgeBandFromMap(const <String, dynamic>{
          'age_band': 'teen',
        }),
        DmAgeBand.minor,
      );
      expect(
        dmAgeBandFromMap(const <String, dynamic>{'age_band': 'adult'}),
        DmAgeBand.adult,
      );
    });
  });

  group('cross-room reply policy', () {
    test('reply cannot target another room when the room id is present', () {
      expect(
        replyAllowedInRoom(
          currentRoomId: 'private_1_2',
          quotedRoomId: 'private_3_4',
        ),
        isFalse,
      );
      expect(
        sanitizedReplyToId(
          replyToId: 'msg-9',
          currentRoomId: 'private_1_2',
          quotedRoomId: 'tribe_88',
        ),
        isNull,
      );
      expect(
        sanitizedReplyToId(
          replyToId: 'msg-9',
          currentRoomId: 'private_1_2',
          quotedRoomId: 'private_1_2',
        ),
        'msg-9',
      );
    });

    test('missing quoted room id does not invent a room check', () {
      expect(
        replyAllowedInRoom(currentRoomId: 'private_1_2', quotedRoomId: null),
        isTrue,
      );
      expect(
        sanitizedReplyToId(
          replyToId: 'msg-9',
          currentRoomId: 'private_1_2',
          quotedRoomId: '',
        ),
        'msg-9',
      );
    });
  });
}
