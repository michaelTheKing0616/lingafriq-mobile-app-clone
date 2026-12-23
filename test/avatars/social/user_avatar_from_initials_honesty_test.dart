import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/avatars/avatars.dart';

const List<String> _inventedAvatarLabels = <String>[
  'U',
  '?',
  'Unknown',
  'User',
  'Learner',
  'Participant',
];

Widget _host(Widget child) {
  return MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );
}

void _expectNoInventedAvatarLabels() {
  for (final label in _inventedAvatarLabels) {
    expect(find.text(label), findsNothing);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('missing, null, or blank avatar username stays unlabeled', () {
    expect(storedAvatarUsername(null), isNull);
    expect(storedAvatarUsername(''), isNull);
    expect(storedAvatarUsername('   '), isNull);
    expect(storedAvatarInitial(null), '');
    expect(storedAvatarInitial(''), '');
    expect(storedAvatarInitial('  '), '');
  });

  test('stored avatar username still shows its stored initial', () {
    expect(storedAvatarUsername('Adaobi'), 'Adaobi');
    expect(storedAvatarUsername('  Chidi  '), 'Chidi');
    expect(storedAvatarInitial('Adaobi'), 'A');
    expect(storedAvatarInitial('chidi'), 'C');
  });

  testWidgets('fromInitials leaves a missing username unlabeled', (tester) async {
    await tester.pumpWidget(_host(LingAfriqAvatar.fromInitials()));
    _expectNoInventedAvatarLabels();
  });

  testWidgets('fromInitials leaves a null username unlabeled', (tester) async {
    await tester.pumpWidget(
      _host(LingAfriqAvatar.fromInitials(username: null)),
    );
    _expectNoInventedAvatarLabels();
  });

  testWidgets('fromInitials leaves a blank username unlabeled', (tester) async {
    await tester.pumpWidget(
      _host(LingAfriqAvatar.fromInitials(username: '')),
    );
    _expectNoInventedAvatarLabels();
  });

  testWidgets('fromInitials leaves a whitespace username unlabeled',
      (tester) async {
    await tester.pumpWidget(
      _host(LingAfriqAvatar.fromInitials(username: '   ')),
    );
    _expectNoInventedAvatarLabels();
  });

  testWidgets('fromInitials shows a stored username initial', (tester) async {
    await tester.pumpWidget(
      _host(LingAfriqAvatar.fromInitials(username: 'Adaobi')),
    );
    expect(find.text('A'), findsOneWidget);
    _expectNoInventedAvatarLabels();
  });

  testWidgets('fromInitials keeps a stored lowercase initial uppercase',
      (tester) async {
    await tester.pumpWidget(
      _host(LingAfriqAvatar.fromInitials(username: 'chidi')),
    );
    expect(find.text('C'), findsOneWidget);
    expect(find.text('c'), findsNothing);
    _expectNoInventedAvatarLabels();
  });
}
