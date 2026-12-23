import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/chat/classroom_chat_livekit_screen.dart';
import 'package:lingafriq/screens/chat/live_classroom_screen_material3.dart';
import 'package:lingafriq/widgets/livekit/livekit_video_widgets.dart';
import 'package:livekit_client/livekit_client.dart';

const List<String> _inventedLabels = <String>[
  'Participant',
  'U',
  '?',
  'Unknown',
  'Learner',
  'User',
];

Widget _host(Widget child) {
  return MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(size: Size(390, 844)),
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => Scaffold(body: child),
      ),
    ),
  );
}

Future<void> _setSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await ScreenUtil.ensureScreenSize();
}

void _expectNoInventedParticipantLabels() {
  for (final label in _inventedLabels) {
    expect(find.text(label), findsNothing);
  }
}

Map<String, dynamic> _participant({
  dynamic name,
  String id = 'remote-1',
  bool isLocal = false,
}) {
  return <String, dynamic>{
    'name': name,
    'id': id,
    'isLocal': isLocal,
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('missing, null, or blank participant names stay unlabeled', () {
    expect(storedLiveKitParticipantName(null), isNull);
    expect(storedLiveKitParticipantName(''), isNull);
    expect(storedLiveKitParticipantName('   '), isNull);
    expect(storedLiveKitParticipantInitial(null), '');
    expect(storedLiveKitParticipantInitial(''), '');
    expect(storedLiveKitParticipantInitial('  '), '');
  });

  test('stored participant names still show', () {
    expect(storedLiveKitParticipantName('Adaobi'), 'Adaobi');
    expect(storedLiveKitParticipantName('  Chidi  '), 'Chidi');
    expect(storedLiveKitParticipantInitial('Adaobi'), 'A');
    expect(storedLiveKitParticipantInitial('chidi'), 'C');
  });

  testWidgets('LiveKit tile leaves a missing name unlabeled', (tester) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        LiveKitVideoTile(
          participant: _participant(name: null),
          isDark: false,
        ),
      ),
    );
    _expectNoInventedParticipantLabels();
    expect(find.text('You'), findsNothing);
  });

  testWidgets('LiveKit tile leaves a blank name unlabeled', (tester) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        LiveKitVideoTile(
          participant: _participant(name: '   '),
          isDark: false,
        ),
      ),
    );
    _expectNoInventedParticipantLabels();
  });

  testWidgets('LiveKit tile shows a stored participant name', (tester) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        LiveKitVideoTile(
          participant: _participant(name: 'Adaobi'),
          isDark: false,
        ),
      ),
    );
    expect(find.text('Adaobi'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    _expectNoInventedParticipantLabels();
  });

  testWidgets('LiveKit nameless avatar stays unlabeled', (tester) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        LiveKitVideoTile(
          participant: _participant(name: null),
          isDark: true,
        ),
      ),
    );
    expect(find.text('U'), findsNothing);
    expect(find.text('?'), findsNothing);
    expect(find.byType(CircleAvatar), findsOneWidget);
  });

  testWidgets('classroom chat tile leaves a missing remote name unlabeled',
      (tester) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        ClassroomChatLiveKitVideoTile(
          participant: _participant(name: null),
          isDark: false,
        ),
      ),
    );
    _expectNoInventedParticipantLabels();
    expect(find.text('You'), findsNothing);
  });

  testWidgets('classroom chat tile shows a stored participant name',
      (tester) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        ClassroomChatLiveKitVideoTile(
          participant: _participant(name: 'Chidi'),
          isDark: false,
        ),
      ),
    );
    expect(find.text('Chidi'), findsWidgets);
    expect(find.text('C'), findsOneWidget);
    _expectNoInventedParticipantLabels();
  });

  testWidgets('classroom chat nameless avatar stays unlabeled', (tester) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        ClassroomChatLiveKitVideoTile(
          participant: _participant(name: ''),
          isDark: false,
        ),
      ),
    );
    expect(find.text('U'), findsNothing);
    _expectNoInventedParticipantLabels();
  });

  testWidgets('live classroom tile leaves a missing name unlabeled',
      (tester) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        LiveClassroomMaterial3VideoTile(
          participant: _participant(name: null),
          isDark: false,
        ),
      ),
    );
    _expectNoInventedParticipantLabels();
    expect(find.text('You'), findsNothing);
  });

  testWidgets('live classroom tile shows a stored participant name',
      (tester) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        LiveClassroomMaterial3VideoTile(
          participant: _participant(name: 'Amina'),
          isDark: false,
        ),
      ),
    );
    expect(find.text('Amina'), findsWidgets);
    expect(find.text('A'), findsOneWidget);
    _expectNoInventedParticipantLabels();
  });

  testWidgets('live classroom nameless avatar stays unlabeled', (tester) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        LiveClassroomMaterial3VideoTile(
          participant: _participant(name: '  '),
          isDark: false,
        ),
      ),
    );
    expect(find.text('U'), findsNothing);
    _expectNoInventedParticipantLabels();
  });

  testWidgets(
      'classroom chat participants list keeps a missing remote name unlabeled',
      (tester) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) {
            return TextButton(
              onPressed: () {
                showClassroomChatLiveKitParticipantsList(
                  context,
                  <Map<String, dynamic>>[
                    _participant(name: null, id: 'local', isLocal: true),
                    _participant(name: null, id: 'remote-1'),
                    _participant(name: 'Ngozi', id: 'remote-2'),
                  ],
                  null,
                  const <String, RemoteParticipant>{},
                );
              },
              child: const Text('Open'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Ngozi'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
    expect(find.text('Participant'), findsNothing);
    expect(find.text('Unknown'), findsNothing);
    expect(find.text('U'), findsNothing);
    expect(find.text('Learner'), findsNothing);
    expect(find.text('User'), findsNothing);
  });

  testWidgets(
      'live classroom participants dialog keeps a missing remote name unlabeled',
      (tester) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) {
            return TextButton(
              onPressed: () {
                showLiveClassroomMaterial3ParticipantsDialog(
                  context,
                  <Map<String, dynamic>>[
                    _participant(name: null, id: 'local', isLocal: true),
                    _participant(name: '', id: 'remote-1'),
                    _participant(name: 'Kofi', id: 'remote-2'),
                  ],
                  false,
                );
              },
              child: const Text('Open'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Kofi'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
    expect(find.text('Participant'), findsNothing);
    expect(find.text('U'), findsNothing);
    expect(find.text('Learner'), findsNothing);
    expect(find.text('User'), findsNothing);
  });
}
