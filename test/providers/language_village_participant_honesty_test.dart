import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/language_village_model.dart';
import 'package:lingafriq/providers/language_village_provider.dart';
import 'package:lingafriq/screens/social/language_villages_screen.dart';
import 'package:lingafriq/widgets/livekit/livekit_video_widgets.dart';

const List<String> _inventedLabels = <String>[
  'Participant',
  'Learner',
  'User',
  'Unknown',
];

Widget _host(Widget home, {Object? arguments}) {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) {
            if (arguments == null) return home;
            return Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                settings: RouteSettings(arguments: arguments),
                builder: (_) => home,
              ),
            );
          },
        ),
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

void _expectUnlabeledUsername(String username) {
  expect(username, isEmpty);
  expect(username, isNot('Participant'));
  expect(username, isNot('Learner'));
  expect(username, isNot('User'));
  expect(username, isNot('Unknown'));
}

void _expectNoInventedParticipantLabels() {
  for (final label in _inventedLabels) {
    expect(find.text(label), findsNothing);
  }
  expect(find.text('PA'), findsNothing);
}

VillageParticipant _remote({
  required String userId,
  required dynamic name,
}) {
  return villageParticipantFromLiveKitRemote(
    userId: userId,
    name: name,
    joinedAt: DateTime.utc(2026, 1, 1),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('missing, null, or blank LiveKit remote names stay unlabeled', () {
    expect(storedLiveKitParticipantName(null), isNull);
    expect(storedLiveKitParticipantName(''), isNull);
    expect(storedLiveKitParticipantName('   '), isNull);

    _expectUnlabeledUsername(_remote(userId: 'remote-null', name: null).username);
    _expectUnlabeledUsername(_remote(userId: 'remote-empty', name: '').username);
    _expectUnlabeledUsername(
      _remote(userId: 'remote-blank', name: '   ').username,
    );
  });

  test('stored LiveKit remote names still show', () {
    expect(_remote(userId: 'remote-ada', name: 'Adaobi').username, 'Adaobi');
    expect(_remote(userId: 'remote-chidi', name: '  Chidi  ').username, 'Chidi');
    expect(
      _remote(userId: 'remote-ada', name: 'Adaobi').username,
      isNot('Participant'),
    );
  });

  testWidgets(
    'village UI does not show Participant for a missing remote name',
    (tester) async {
      await _setSurface(tester);

      final missing = _remote(userId: 'remote-missing', name: null);
      final blank = _remote(userId: 'remote-blank', name: '  ');
      final stored = _remote(userId: 'remote-stored', name: 'Nia B.');

      await tester.pumpWidget(
        _host(
          LanguageVillagesScreen(
            villagesLoader: ({routeArgs}) async => <String, dynamic>{
              'languageDisplayName': 'Igbo',
              'languageCode': 'ig',
              'onlineCount': 3,
              'participants': [
                {'name': missing.username, 'username': missing.username},
                {'name': blank.username, 'username': blank.username},
                {'name': stored.username, 'username': stored.username},
              ],
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Igbo'), findsOneWidget);
      expect(find.text('NB'), findsOneWidget);
      _expectNoInventedParticipantLabels();
      expect(find.textContaining('Participant'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'village roster labels leave a missing mapped name unlabeled',
    (tester) async {
      await _setSurface(tester);

      final missing = _remote(userId: 'remote-missing', name: '');
      final stored = _remote(userId: 'remote-stored', name: 'Kojo D.');

      await tester.pumpWidget(
        _host(
          Scaffold(
            body: Column(
              children: [
                Text(missing.username),
                Text(stored.username),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Kojo D.'), findsOneWidget);
      _expectNoInventedParticipantLabels();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
