import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/providers/language_village_provider.dart';

void _expectUnlabeledName(String name) {
  expect(name, isEmpty);
  expect(name, isNot('Unknown Village'));
  expect(name, isNot('Unknown'));
  expect(name, isNot('Village'));
}

void main() {
  test('missing village name stays unlabeled and is not Unknown Village', () {
    final missingKey = languageVillageFromListRecord(<String, dynamic>{
      'id': 'village-missing-name',
      'lang': 'ig',
    });
    final missingNull = languageVillageFromListRecord(<String, dynamic>{
      'id': 'village-null-name',
      'name': null,
      'language': 'yo',
    });
    final blank = languageVillageFromListRecord(<String, dynamic>{
      'id': 'village-blank-name',
      'name': '   ',
      'lang': 'sw',
    });

    _expectUnlabeledName(missingKey.name);
    _expectUnlabeledName(missingNull.name);
    _expectUnlabeledName(blank.name);
  });

  test('stored village names still load', () {
    final village = languageVillageFromListRecord(<String, dynamic>{
      '_id': 'village-stored-name',
      'name': '  Enugu Circle  ',
      'lang': 'ig',
    });

    expect(village.name, 'Enugu Circle');
    expect(village.name, isNot('Unknown Village'));
    expect(village.language, 'ig');
  });

  test('missing participant counts stay unlabeled and are not 0 or 50', () {
    final village = languageVillageFromListRecord(<String, dynamic>{
      'id': 'village-missing-counts',
      'name': 'Open Circle',
      'lang': 'yo',
    });

    expect(village.name, 'Open Circle');
    expect(village.currentParticipants, isNull);
    expect(village.maxParticipants, isNull);
    expect(village.currentParticipants, isNot(0));
    expect(village.maxParticipants, isNot(50));
  });

  test('stored participant zero still loads as 0', () {
    final village = languageVillageFromListRecord(<String, dynamic>{
      'id': 'village-zero',
      'name': 'Quiet Start',
      'current_participants': 0,
      'maxParticipants': 50,
    });

    expect(village.currentParticipants, 0);
    expect(village.maxParticipants, 50);
  });
}
