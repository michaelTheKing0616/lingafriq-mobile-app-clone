import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/providers/gamification_snapshots.dart';

void main() {
  test('missing circle quest XP and member slot stay unlabeled', () {
    final snap = CircleQuestSnapshot.fromJson({
      'empty': false,
      'members': [
        {'isViewer': true},
        {'slot': '   ', 'isViewer': false},
      ],
    });

    expect(snap.goalXp, isNull);
    expect(snap.progressXp, isNull);
    expect(snap.members, hasLength(2));
    expect(snap.members[0].slot, isNull);
    expect(snap.members[1].slot, isNull);
  });

  test('stored circle quest XP of 0 and stored slot are kept', () {
    final snap = CircleQuestSnapshot.fromJson({
      'empty': false,
      'goalXp': 0,
      'progressXp': 0,
      'members': [
        {'slot': 'Amina', 'isViewer': true, 'userId': 'u1'},
      ],
    });

    expect(snap.goalXp, 0);
    expect(snap.progressXp, 0);
    expect(snap.members.single.slot, 'Amina');
    expect(snap.members.single.userId, 'u1');
  });

  test('missing heritage can-do count, stage, and member slot stay unlabeled', () {
    final snap = HeritageTreeSnapshot.fromJson({
      'members': [
        {'isViewer': false},
      ],
    });

    expect(snap.canDoCount, isNull);
    expect(snap.stage, isNull);
    expect(snap.members.single.slot, isNull);
  });

  test('stored heritage can-do count of 0 and stored stage are kept', () {
    final snap = HeritageTreeSnapshot.fromJson({
      'canDoCount': 0,
      'stage': 'sprout',
      'members': [
        {'slot': 'Kwame', 'isViewer': true},
      ],
    });

    expect(snap.canDoCount, 0);
    expect(snap.stage, 'sprout');
    expect(snap.members.single.slot, 'Kwame');
  });
}
