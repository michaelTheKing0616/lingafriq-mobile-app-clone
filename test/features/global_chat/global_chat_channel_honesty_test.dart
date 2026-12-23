import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/features/global_chat/global_chat_controller.dart';
import 'package:lingafriq/features/global_chat/global_chat_policy.dart';
import 'package:lingafriq/features/global_chat/global_chat_repository.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/chat/global_chat_screen_material3.dart';
import 'package:lingafriq/services/social/revived_social.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../../compliance/golden_kit.dart';
import 'fakes.dart';

ProfileModel _learner() => ProfileModel(
  id: 42,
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

Future<(ProviderContainer, FakeRepo, FakeLive)> _start({FakeRepo? repo}) async {
  final r = repo ?? FakeRepo();
  final l = FakeLive();
  final c = ProviderContainer(
    overrides: [
      globalChatRepositoryProvider.overrideWithValue(r),
      globalChatLiveProvider.overrideWithValue(l),
      globalChatMeProvider.overrideWithValue(me),
    ],
  );
  addTearDown(c.dispose);
  c.listen(globalChatControllerProvider, (_, _) {});
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
  return (c, r, l);
}

GlobalChatState _s(ProviderContainer c) => c.read(globalChatControllerProvider);
GlobalChatController _n(ProviderContainer c) =>
    c.read(globalChatControllerProvider.notifier);

void _expectUnlabeled(String channel) {
  expect(channel, isEmpty);
  expect(channel, isNot('general'));
  expect(channel, isNot('General'));
}

List<Override> _screenOverrides({required FakeRepo repo, FakeLive? live}) => [
  globalChatAccessProvider.overrideWithValue(GlobalChatAccess.allowed),
  globalChatRepositoryProvider.overrideWithValue(repo),
  globalChatLiveProvider.overrideWithValue(live ?? FakeLive()),
  globalChatMeProvider.overrideWithValue(me),
  userProvider.overrideWith(() => _User(_learner())),
];

Future<void> _acceptPledge() async {
  await ChatWelcomeStore.shared.load();
  ChatWelcomeStore.shared.accept('42');
  await ChatWelcomeStore.shared.flush();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a missing saved channel stays unlabeled and is not joined', () async {
    final repo = FakeRepo(
      server: {
        'general': [msg('1', 'u1', 'Ada', 'should not load')],
      },
    );
    final (c, _, live) = await _start(repo: repo);
    _expectUnlabeled(_s(c).channel);
    expect(live.joined, isEmpty);
    expect(live.left, isEmpty);
    expect(repo.fetchCount, 0);
    expect(_s(c).messages, isEmpty);
    expect(await _n(c).send('hello'), SendResult.empty);
    expect(repo.posts, isEmpty);
    expect(live.sent, isEmpty);
  });

  test('a blank saved channel stays unlabeled', () async {
    final (c, repo, live) = await _start(repo: FakeRepo(last: '   '));
    _expectUnlabeled(_s(c).channel);
    expect(live.joined, isEmpty);
    expect(repo.fetchCount, 0);
  });

  test('an unknown saved channel stays unlabeled and is not general', () async {
    final repo = FakeRepo(
      last: 'hacked',
      server: {
        'general': [msg('1', 'u1', 'Ada', 'secret general')],
      },
    );
    final (c, _, live) = await _start(repo: repo);
    _expectUnlabeled(_s(c).channel);
    expect(live.joined, isEmpty);
    expect(repo.fetchCount, 0);
    expect(_s(c).messages, isEmpty);
  });

  test('a stored general channel still opens general', () async {
    final (c, repo, live) = await _start(
      repo: FakeRepo(
        last: 'general',
        server: {
          'general': [msg('1', 'u1', 'Ada', 'hello general')],
        },
      ),
    );
    expect(_s(c).channel, 'general');
    expect(live.joined, ['general']);
    expect(_s(c).messages.single.text, 'hello general');
    expect(repo.fetchCount, 1);
  });

  test('a stored yoruba channel still opens yoruba', () async {
    final (c, _, live) = await _start(
      repo: FakeRepo(
        last: 'yoruba',
        server: {
          'yoruba': [msg('1', 'u1', 'Ada', 'Ẹ káàárọ̀')],
        },
      ),
    );
    expect(_s(c).channel, 'yoruba');
    expect(live.joined, ['yoruba']);
    expect(live.joined, isNot(contains('general')));
    expect(_s(c).messages.single.text, 'Ẹ káàárọ̀');
  });

  test('a stored hausa channel still opens hausa', () async {
    final (c, _, live) = await _start(repo: FakeRepo(last: 'hausa'));
    expect(_s(c).channel, 'hausa');
    expect(live.joined, ['hausa']);
  });

  test('dispose without a joined room does not leave general', () async {
    final (c, _, live) = await _start(repo: FakeRepo());
    _expectUnlabeled(_s(c).channel);
    expect(live.joined, isEmpty);
    c.dispose();
    expect(live.left, isEmpty);
    expect(live.left, isNot(contains('general')));
  });

  test('choosing general after a missing channel joins general', () async {
    final (c, repo, live) = await _start(repo: FakeRepo());
    _expectUnlabeled(_s(c).channel);
    await _n(c).selectChannel('general');
    expect(_s(c).channel, 'general');
    expect(live.joined, ['general']);
    expect(live.left, isEmpty);
    expect(repo.last, 'general');
  });

  test('channel look and label for a missing channel are not general', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(channelLabel(l, ''), isEmpty);
    expect(channelLabel(l, ''), isNot('General'));
    expect(channelLabel(l, 'hacked'), isEmpty);
    expect(channelLook(''), isNot(channelLook('general')));
    expect(channelLook('hacked').$2, isEmpty);
    expect(channelLook('hacked').$2, isNot(contains('Hello')));
    expect(channelLabel(l, 'general'), 'General');
    expect(channelLook('general').$2, 'Hello · Bonjour · مرحبا');
  });

  testWidgets('missing channel asks the learner to pick and stays unlabeled', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await ChatWelcomeStore.shared.reset();
    await _acceptPledge();
    final repo = FakeRepo(
      server: {
        'general': [msg('1', 'u1', 'Adaeze', 'should not appear')],
      },
    );
    final live = FakeLive();
    await pumpVariant(
      t,
      goldenVariants.first,
      const GlobalChatScreenMaterial3(),
      overrides: _screenOverrides(repo: repo, live: live),
    );
    expect(find.byKey(const Key('gc-pick-channel')), findsOneWidget);
    expect(find.text('General'), findsWidgets);
    expect(find.byKey(const Key('gc-channel')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('gc-channel')),
        matching: find.text('General'),
      ),
      findsNothing,
    );
    expect(find.text('should not appear'), findsNothing);
    expect(find.text('Hello · Bonjour · مرحبا'), findsNothing);
    expect(live.joined, isEmpty);
    expect(repo.fetchCount, 0);

    await t.tap(find.byKey(const Key('gc-pick-yoruba')));
    await t.pumpAndSettle();
    expect(live.joined, ['yoruba']);
    expect(repo.last, 'yoruba');
    expect(find.text('Yoruba'), findsWidgets);
  });
}
