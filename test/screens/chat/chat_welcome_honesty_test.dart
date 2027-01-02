import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/features/global_chat/global_chat_policy.dart';
import 'package:lingafriq/features/global_chat/global_chat_repository.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/my_app.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/chat/global_chat_screen_material3.dart';
import 'package:lingafriq/screens/social/revived_social_screens.dart';
import 'package:lingafriq/services/social/revived_social.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/global_chat/fakes.dart';

import '../../helpers/adult_age_policy.dart';

const int _learnerId = 42;

ProfileModel _learner({int id = _learnerId}) => ProfileModel(
  id: id,
  email: 'ada@example.com',
  username: 'ada',
  first_name: 'Ada',
  last_name: 'Okeke',
  is_current_user: true,
  rank: null,
  nationality: 'NG',
  agree_to_privacy_terms: true,
  avatar: null,
  completed_point: 0,
);

class _User extends UserProvider {
  _User(this.profile);
  final ProfileModel? profile;

  @override
  ProfileModel? build() => profile;
}

List<Override> _chatOverrides({
  required ProfileModel? user,
  GlobalChatAccess access = GlobalChatAccess.allowed,
}) => [
  globalChatAccessProvider.overrideWithValue(access),
  globalChatRepositoryProvider.overrideWithValue(
    FakeRepo(
      last: 'general',
      server: {
        'general': [msg('1', 'u1', 'Adaeze', 'Ẹ káàárọ̀ everyone!')],
      },
    ),
  ),
  globalChatLiveProvider.overrideWithValue(FakeLive()),
  globalChatMeProvider.overrideWithValue(me),
  userProvider.overrideWith(() => _User(user)),
];

Widget _app({required Widget home, required List<Override> overrides}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

Future<void> _pumpChat(
  WidgetTester tester, {
  required ProfileModel? user,
  required ChatWelcomeStore store,
  GlobalChatAccess access = GlobalChatAccess.allowed,
}) async {
  await tester.pumpWidget(
    _app(
      home: GlobalChatScreenMaterial3(welcomeStore: store),
      overrides: _chatOverrides(user: user, access: access),
    ),
  );
  await tester.pumpAndSettle();
}

void _expectSendHidden() {
  expect(find.byKey(const Key('gc-send')), findsNothing);
  expect(find.byKey(const Key('gc-input')), findsNothing);
  expect(find.byKey(const Key('gc-say-hello')), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await ChatWelcomeStore.shared.reset();
  });

  test('placeholder route id is never treated as a signed-in learner', () {
    expect(signedInChatWelcomeUserId('route'), isNull);
    expect(signedInChatWelcomeUserId('local'), isNull);
    expect(signedInChatWelcomeUserId(''), isNull);
    expect(signedInChatWelcomeUserId(null), isNull);
    expect(signedInChatWelcomeUserId(_learnerId), '42');
  });

  test('acceptance persists for a learner id and ignores route', () async {
    final ChatWelcomeStore store = ChatWelcomeStore();
    await store.load();
    store.accept('route');
    store.accept('42');
    await store.flush();
    expect(store.hasAccepted('route'), isFalse);
    expect(store.hasAccepted('42'), isTrue);

    final ChatWelcomeStore later = ChatWelcomeStore();
    await later.load();
    expect(later.hasAccepted('42'), isTrue);
    expect(later.hasAccepted('route'), isFalse);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(ChatWelcomeStore.prefsKey), <String>['42']);
  });

  testWidgets(
    'first Global Chat open for an adult shows the pledge and hides send',
    (tester) async {
      final ChatWelcomeStore store = ChatWelcomeStore();
      await _pumpChat(tester, user: _learner(), store: store);

      expect(find.byKey(const Key('gc-welcome')), findsOneWidget);
      expect(find.text('Chat guidelines'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              w.data?.replaceAll('\u2060', '') ==
                  'Be kind. Do not share private information. Report a problem if someone is unsafe.',
        ),
        findsOneWidget,
      );
      expect(find.text('I agree'), findsOneWidget);
      _expectSendHidden();
      expect(find.byKey(const Key('gc-locked')), findsNothing);
    },
  );

  testWidgets('accepting stores the signed-in user id, not route', (
    tester,
  ) async {
    final ChatWelcomeStore store = ChatWelcomeStore();
    await _pumpChat(tester, user: _learner(), store: store);

    await tester.tap(find.byKey(RevivedChatWelcomeScreen.acceptKey));
    await tester.pumpAndSettle();

    expect(store.hasAccepted('42'), isTrue);
    expect(store.hasAccepted('route'), isFalse);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(ChatWelcomeStore.prefsKey), <String>['42']);
    expect(
      prefs.getStringList(ChatWelcomeStore.prefsKey),
      isNot(contains('route')),
    );

    expect(find.byKey(const Key('gc-send')), findsOneWidget);
    expect(find.byKey(const Key('gc-input')), findsOneWidget);

    await tester.tap(find.byKey(const Key('gc-more')));
    await tester.pumpAndSettle();
    expect(find.text('Community guidelines'), findsOneWidget);
  });

  testWidgets('a later open for that user does not ask again', (tester) async {
    final ChatWelcomeStore first = ChatWelcomeStore();
    await _pumpChat(tester, user: _learner(), store: first);
    await tester.tap(find.byKey(RevivedChatWelcomeScreen.acceptKey));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gc-send')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    final ChatWelcomeStore later = ChatWelcomeStore();
    await _pumpChat(tester, user: _learner(), store: later);

    expect(find.byKey(const Key('gc-welcome')), findsNothing);
    expect(find.text('I agree'), findsNothing);
    expect(find.byKey(const Key('gc-send')), findsOneWidget);
    expect(later.hasAccepted('42'), isTrue);
  });

  testWidgets('missing user id does not unlock send', (tester) async {
    final ChatWelcomeStore store = ChatWelcomeStore();
    await store.load();
    store.accept('route');
    await store.flush();

    await _pumpChat(tester, user: null, store: store);

    expect(find.byKey(const Key('gc-welcome')), findsOneWidget);
    expect(find.text('Chat guidelines'), findsOneWidget);
    _expectSendHidden();
    expect(store.hasAccepted('route'), isFalse);

    await tester.tap(find.byKey(RevivedChatWelcomeScreen.acceptKey));
    await tester.pumpAndSettle();

    _expectSendHidden();
    expect(store.hasAccepted('42'), isFalse);
    expect(find.byKey(RevivedChatWelcomeScreen.acceptedKey), findsNothing);
  });

  for (final GlobalChatAccess access in <GlobalChatAccess>[
    GlobalChatAccess.deniedChild,
    GlobalChatAccess.deniedTeen,
    GlobalChatAccess.deniedUnknown,
  ]) {
    testWidgets('${access.name} stays denied', (tester) async {
      final ChatWelcomeStore store = ChatWelcomeStore();
      await store.load();
      store.accept('42');
      await store.flush();

      await _pumpChat(tester, user: _learner(), store: store, access: access);

      expect(find.byKey(const Key('gc-locked')), findsOneWidget);
      expect(find.byKey(const Key('gc-welcome')), findsNothing);
      _expectSendHidden();
      expect(find.text('Ẹ káàárọ̀ everyone!'), findsNothing);
    });
  }

  testWidgets('village chat-welcome route binds the signed-in learner', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userProvider.overrideWith(() => _User(_learner())),
          adultAgePolicy(),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          onGenerateRoute: generateAppRoute,
          home: Builder(
            builder: (BuildContext context) {
              return TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, 'village/chat-welcome'),
                child: const Text('open welcome'),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('open welcome'));
    await tester.pumpAndSettle();

    expect(find.text('Chat guidelines'), findsOneWidget);
    await tester.tap(find.byKey(RevivedChatWelcomeScreen.acceptKey));
    await tester.pumpAndSettle();

    expect(ChatWelcomeStore.shared.hasAccepted('42'), isTrue);
    expect(ChatWelcomeStore.shared.hasAccepted('route'), isFalse);
    expect(find.byKey(RevivedChatWelcomeScreen.acceptedKey), findsOneWidget);
    expect(find.byKey(RevivedChatWelcomeScreen.reopenKey), findsOneWidget);
  });
}
