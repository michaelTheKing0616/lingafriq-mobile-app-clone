import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/features/global_chat/global_chat_policy.dart';
import 'package:lingafriq/features/global_chat/global_chat_repository.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/chat/global_chat_screen_material3.dart';
import 'package:lingafriq/services/social/revived_social.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../../compliance/golden_kit.dart';
import '../../features/global_chat/fakes.dart';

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

Future<void> _acceptPledge() async {
  await ChatWelcomeStore.shared.load();
  ChatWelcomeStore.shared.accept('42');
  await ChatWelcomeStore.shared.flush();
}

class _FailingRepo extends FakeRepo {
  _FailingRepo({super.server, super.last});

  @override
  Future<String> report(String messageId, String reason) async {
    reports.add((messageId, reason));
    throw StateError('report failed');
  }

  @override
  Future<void> block(String userId) async {
    throw StateError('block failed');
  }
}

List<Override> _o({
  FakeRepo? repo,
  FakeLive? live,
  GlobalChatAccess access = GlobalChatAccess.allowed,
}) => [
  globalChatAccessProvider.overrideWithValue(access),
  globalChatRepositoryProvider.overrideWithValue(
    repo ??
        FakeRepo(
          last: 'general',
          server: {
            'general': [msg('1', 'u1', 'Adaeze', 'Ẹ káàárọ̀ everyone!')],
          },
        ),
  ),
  globalChatLiveProvider.overrideWithValue(live ?? FakeLive()),
  globalChatMeProvider.overrideWithValue(me),
  userProvider.overrideWith(() => _User(_learner())),
];

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await ChatWelcomeStore.shared.reset();
  });
  final base = goldenVariants.first;

  testWidgets('a payload with empty sender name is not shown', (t) async {
    await _acceptPledge();
    await pumpVariant(
      t,
      base,
      const GlobalChatScreenMaterial3(),
      overrides: _o(
        repo: FakeRepo(
          last: 'general',
          server: {
            'general': [
              msg('1', 'u1', 'Adaeze', 'visible hello'),
              const ChatMessage(
                id: 'ghost',
                senderId: 'u9',
                senderName: '',
                text: 'should not appear',
              ),
            ],
          },
        ),
      ),
    );
    expect(find.text('visible hello'), findsOneWidget);
    expect(find.text('should not appear'), findsNothing);
    expect(find.text('?'), findsNothing);
  });

  testWidgets('a failed report does not return a fake reference', (t) async {
    final repo = _FailingRepo(
      last: 'general',
      server: {
        'general': [msg('1', 'u1', 'Adaeze', 'please review')],
      },
    );
    await _acceptPledge();
    await pumpVariant(
      t,
      base,
      const GlobalChatScreenMaterial3(),
      overrides: _o(repo: repo),
    );
    await t.tap(find.byKey(const Key('gc-actions-1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('gc-act-report')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('gc-reason-spam')));
    await t.pumpAndSettle();
    expect(repo.reports.single, ('1', 'spam'));
    expect(find.textContaining('R-42'), findsNothing);
    expect(find.textContaining('FAKE'), findsNothing);
    expect(find.textContaining('Reference'), findsNothing);
    expect(find.text('Couldn’t send the report. Try again.'), findsOneWidget);
  });

  testWidgets('a failed block does not mark the user blocked', (t) async {
    final repo = _FailingRepo(
      last: 'general',
      server: {
        'general': [msg('1', 'u1', 'Adaeze', 'still here')],
      },
    );
    final live = FakeLive();
    await _acceptPledge();
    await pumpVariant(
      t,
      base,
      const GlobalChatScreenMaterial3(),
      overrides: _o(repo: repo, live: live),
    );
    await t.tap(find.byKey(const Key('gc-actions-1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('gc-act-block')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('gc-block-confirm')));
    await t.pumpAndSettle();
    expect(find.text('still here'), findsOneWidget);
    expect(find.textContaining('is blocked'), findsNothing);
    expect(find.text('Couldn’t block. Try again.'), findsOneWidget);
    expect(live.marked, isEmpty);
  });

  testWidgets('mute is a personal hide, not a server timeout or slow-mode', (
    t,
  ) async {
    await _acceptPledge();
    await pumpVariant(
      t,
      base,
      const GlobalChatScreenMaterial3(),
      overrides: _o(),
    );
    await t.tap(find.byKey(const Key('gc-actions-1')));
    await t.pumpAndSettle();
    expect(
      find.text('Hide their messages on this device. They aren’t told.'),
      findsOneWidget,
    );
    expect(find.textContaining('slow-mode'), findsNothing);
    expect(find.textContaining('timeout'), findsNothing);
    expect(find.textContaining('Timeout'), findsNothing);
  });

  for (final access in [
    GlobalChatAccess.deniedChild,
    GlobalChatAccess.deniedTeen,
    GlobalChatAccess.deniedUnknown,
  ]) {
    testWidgets('${access.name} stays denied', (t) async {
      final repo = FakeRepo(
        last: 'general',
        server: {
          'general': [msg('1', 'u1', 'Adaeze', 'secret adult chat')],
        },
      );
      final live = FakeLive();
      await pumpVariant(
        t,
        base,
        const GlobalChatScreenMaterial3(),
        overrides: _o(access: access, repo: repo, live: live),
      );
      expect(find.byKey(const Key('gc-locked')), findsOneWidget);
      expect(find.byKey(const Key('gc-input')), findsNothing);
      expect(find.text('secret adult chat'), findsNothing);
      expect(repo.fetchCount, 0);
      expect(live.joined, isEmpty);
    });
  }

  testWidgets('load failure stays the existing error state with Retry', (
    t,
  ) async {
    await _acceptPledge();
    await pumpVariant(
      t,
      base,
      const GlobalChatScreenMaterial3(),
      overrides: _o(repo: FakeRepo(last: 'general')..fetchFails = true),
    );
    expect(find.byKey(const Key('gc-error')), findsOneWidget);
    expect(find.text("Global chat didn't load"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
