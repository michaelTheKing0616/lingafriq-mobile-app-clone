import 'package:flutter/material.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Copy keys and one-sentence tips revived from preloader intro text.
abstract final class FirstUseTipIds {
  static const games = 'tip.games';
  static const gamification = 'tip.gamification';
  static const polie = 'tip.polie';
  static const features = 'tip.features';

  static const all = [games, gamification, polie, features];
}

abstract final class FirstUseTipCopy {
  static const games =
      'Learn through play! 35 unique games designed for African language learning.';
  static const gamification =
      'Earn XP, level up, collect currencies, and unlock badges as you learn!';
  static const polie =
      'Your AI language assistant with 6 powerful modes for comprehensive learning.';
  static const features =
      'Informative pre-loader screen that explains new features and terminologies.';
}

enum FirstUseTipPhase { shown, hidden }

String firstUseTipPrefKey(String tipId) => 'first_use_tip_dismissed_$tipId';

/// Injectable persistence for dismissed tip ids (SharedPreferences or shared map).
class FirstUseTipDismissStorage {
  FirstUseTipDismissStorage(
    this._dismissed, {
    SharedPreferences? prefs,
    required bool persistToSharedPreferences,
  })  : _prefs = prefs,
        _persistToSharedPreferences = persistToSharedPreferences;

  final Map<String, bool> _dismissed;
  SharedPreferences? _prefs;
  final bool _persistToSharedPreferences;

  factory FirstUseTipDismissStorage.inMemory(Map<String, bool> dismissed) {
    return FirstUseTipDismissStorage(
      dismissed,
      persistToSharedPreferences: false,
    );
  }

  factory FirstUseTipDismissStorage.sharedPreferences(SharedPreferences prefs) {
    final dismissed = <String, bool>{};
    for (final id in FirstUseTipIds.all) {
      final key = firstUseTipPrefKey(id);
      if (prefs.getBool(key) ?? false) {
        dismissed[key] = true;
      }
    }
    return FirstUseTipDismissStorage(
      dismissed,
      prefs: prefs,
      persistToSharedPreferences: true,
    );
  }

  /// App default: memory cache hydrated and written through to SharedPreferences.
  static FirstUseTipDismissStorage createLazySharedPreferences() {
    final dismissed = <String, bool>{};
    final storage = FirstUseTipDismissStorage(
      dismissed,
      persistToSharedPreferences: true,
    );
    SharedPreferences.getInstance().then((prefs) {
      storage._prefs = prefs;
      for (final id in FirstUseTipIds.all) {
        final key = firstUseTipPrefKey(id);
        if (prefs.getBool(key) ?? false) {
          dismissed[key] = true;
        }
      }
    });
    return storage;
  }

  bool isDismissed(String tipId) {
    return _dismissed[firstUseTipPrefKey(tipId)] ?? false;
  }

  void dismiss(String tipId) {
    final key = firstUseTipPrefKey(tipId);
    _dismissed[key] = true;
    if (!_persistToSharedPreferences) {
      return;
    }
    if (_prefs != null) {
      _prefs!.setBool(key, true);
      return;
    }
    SharedPreferences.getInstance().then((prefs) {
      _prefs = prefs;
      prefs.setBool(key, true);
    });
  }
}

/// Records dismissed tip ids; construct per test or use [defaultStore] in app code.
class FirstUseTipStore {
  FirstUseTipStore(this._storage);

  final FirstUseTipDismissStorage _storage;

  static FirstUseTipStore? _defaultStore;

  static FirstUseTipStore get defaultStore {
    return _defaultStore ??= FirstUseTipStore(
      FirstUseTipDismissStorage.createLazySharedPreferences(),
    );
  }

  /// Tests: share [dismissedMap] across multiple store instances.
  factory FirstUseTipStore.inMemory([Map<String, bool>? dismissedMap]) {
    return FirstUseTipStore(
      FirstUseTipDismissStorage.inMemory(dismissedMap ?? {}),
    );
  }

  FirstUseTipPhase firstUseTip(String id) {
    return _storage.isDismissed(id) ? FirstUseTipPhase.hidden : FirstUseTipPhase.shown;
  }

  void dismiss(String id) {
    _storage.dismiss(id);
  }

  bool isDismissed(String id) => _storage.isDismissed(id);
}

FirstUseTipStore resolveFirstUseTipStore(FirstUseTipStore? provided) {
  return provided ?? FirstUseTipStore.defaultStore;
}

String firstUseTipSentence(String tipId) {
  switch (tipId) {
    case FirstUseTipIds.games:
      return FirstUseTipCopy.games;
    case FirstUseTipIds.gamification:
      return FirstUseTipCopy.gamification;
    case FirstUseTipIds.polie:
      return FirstUseTipCopy.polie;
    case FirstUseTipIds.features:
      return FirstUseTipCopy.features;
    default:
      return '';
  }
}

class FirstUseTip extends StatelessWidget {
  const FirstUseTip({
    super.key,
    required this.store,
    required this.tipId,
    required this.sentence,
    this.onDismiss,
  });

  final FirstUseTipStore store;
  final String tipId;
  final String sentence;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    if (store.firstUseTip(tipId) == FirstUseTipPhase.hidden) {
      return const SizedBox.shrink(key: ValueKey('phase-hidden'));
    }

    return Material(
      key: const ValueKey('phase-shown'),
      color: ModernGriotColors.primary.withValues(alpha: 0.08),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: PanAfricanSpacing.md,
          vertical: PanAfricanSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                sentence,
                style: PanAfricanTypography.bodyMedium(context).copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            SizedBox(width: PanAfricanSpacing.sm),
            Semantics(
              label: 'Dismiss tip',
              button: true,
              child: SizedBox(
                width: PanAfricanSpacing.xxl,
                height: PanAfricanSpacing.xxl,
                child: TextButton(
                  onPressed: () {
                    store.dismiss(tipId);
                    onDismiss?.call();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: ModernGriotColors.primary,
                    padding: EdgeInsets.zero,
                    minimumSize: Size(PanAfricanSpacing.xxl, PanAfricanSpacing.xxl),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Dismiss'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three contextual cards for a first open. Shown once per [tipId].
class FirstUseTipCard {
  const FirstUseTipCard({required this.title, required this.body});

  final String title;
  final String body;
}

const Map<String, List<FirstUseTipCard>> firstUseTipCards = {
  FirstUseTipIds.games: [
    FirstUseTipCard(
      title: 'Play a short round',
      body: 'Open any game and finish one round. You can leave whenever you want.',
    ),
    FirstUseTipCard(
      title: 'Listen, then answer',
      body: 'Many games speak a word first. Replay the audio before you choose.',
    ),
    FirstUseTipCard(
      title: 'Come back tomorrow',
      body: 'A short daily round helps more than one long session.',
    ),
  ],
  FirstUseTipIds.polie: [
    FirstUseTipCard(
      title: 'Pick a mode',
      body: 'Tutor, translation, roleplay, and review sit on the chips at the top.',
    ),
    FirstUseTipCard(
      title: 'Ask in your own words',
      body: 'Type or speak a question. Polie answers in the language you are learning.',
    ),
    FirstUseTipCard(
      title: 'Practice out loud',
      body: 'Say the line back when Polie offers a phrase. Skip if you cannot speak now.',
    ),
  ],
  FirstUseTipIds.gamification: [
    FirstUseTipCard(
      title: 'XP marks practice',
      body: 'Finishing a lesson or game adds XP. It is a record of practice, not a rank.',
    ),
    FirstUseTipCard(
      title: 'Streaks are optional',
      body: 'A streak counts days you practised. Missing a day does not erase your lessons.',
    ),
    FirstUseTipCard(
      title: 'Badges stay on this account',
      body: 'Badges unlock from real practice. Locked badges show what still opens them.',
    ),
  ],
};

/// Shows the three-card first-use sheet once, then records the dismiss.
Future<void> showFirstUseTipSheet({
  required BuildContext context,
  required String tipId,
  FirstUseTipStore? store,
}) async {
  final resolved = resolveFirstUseTipStore(store);
  if (resolved.isDismissed(tipId)) return;
  final cards = firstUseTipCards[tipId];
  if (cards == null || cards.length != 3) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: SingleChildScrollView(
            child: Column(
              key: Key('first-use-sheet-$tipId'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final card in cards) ...[
                  Text(
                    card.title,
                    style: PanAfricanTypography.titleMedium(sheetContext),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    card.body,
                    style: PanAfricanTypography.bodyMedium(sheetContext),
                  ),
                  const SizedBox(height: 16),
                ],
                FilledButton(
                  onPressed: () {
                    resolved.dismiss(tipId);
                    Navigator.of(sheetContext).pop();
                  },
                  child: const Text('Got it'),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  if (!resolved.isDismissed(tipId)) {
    resolved.dismiss(tipId);
  }
}

/// Shows [tipId] once after the first frame.
class FirstUseTipLauncher extends StatefulWidget {
  const FirstUseTipLauncher({
    super.key,
    required this.tipId,
    required this.child,
    this.store,
  });

  final String tipId;
  final Widget child;
  final FirstUseTipStore? store;

  @override
  State<FirstUseTipLauncher> createState() => _FirstUseTipLauncherState();
}

class _FirstUseTipLauncherState extends State<FirstUseTipLauncher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      var store = widget.store;
      if (store == null) {
        final prefs = await SharedPreferences.getInstance();
        store = FirstUseTipStore(
          FirstUseTipDismissStorage.sharedPreferences(prefs),
        );
      }
      if (!mounted) return;
      await showFirstUseTipSheet(
        context: context,
        tipId: widget.tipId,
        store: store,
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
