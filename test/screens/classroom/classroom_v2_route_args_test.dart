import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/classroom/classroom_v2_route_args.dart';

void main() {
  group('ClassroomV2RouteArgs.parse', () {
    test('null arguments yields null tribeId and an unlabeled tribe name', () {
      final r = ClassroomV2RouteArgs.parse(null);
      expect(r.tribeId, isNull);
      expect(r.tribeName, isEmpty);
      expect(r.tribeName, isNot('Classroom'));
    });

    test('blank tribeId yields null tribeId', () {
      final r = ClassroomV2RouteArgs.parse({'tribeId': '  ', 'tribeName': 'My Class'});
      expect(r.tribeId, isNull);
      expect(r.tribeName, 'My Class');
    });

    test('trims tribeId and tribeName', () {
      final r = ClassroomV2RouteArgs.parse({'tribeId': ' abc ', 'tribeName': ' Room '});
      expect(r.tribeId, 'abc');
      expect(r.tribeName, 'Room');
    });

    test('non-map arguments yield null tribeId and an unlabeled tribe name', () {
      final r = ClassroomV2RouteArgs.parse('not-a-map');
      expect(r.tribeId, isNull);
      expect(r.tribeName, isEmpty);
      expect(r.tribeName, isNot('Classroom'));
    });

    test('tribe id without a tribe name does not invent Classroom', () {
      final missing = ClassroomV2RouteArgs.parse({'tribeId': 'tribe-1'});
      expect(missing.tribeId, 'tribe-1');
      expect(missing.tribeName, isEmpty);
      expect(missing.tribeName, isNot('Classroom'));

      final blank = ClassroomV2RouteArgs.parse({
        'tribeId': 'tribe-1',
        'tribeName': '  ',
      });
      expect(blank.tribeId, 'tribe-1');
      expect(blank.tribeName, isEmpty);
      expect(blank.tribeName, isNot('Classroom'));
    });

    test('a stored tribe name is kept', () {
      final r = ClassroomV2RouteArgs.parse({
        'tribeId': 'tribe-1',
        'tribeName': 'Igbo Circle',
      });
      expect(r.tribeId, 'tribe-1');
      expect(r.tribeName, 'Igbo Circle');
    });
  });
}
