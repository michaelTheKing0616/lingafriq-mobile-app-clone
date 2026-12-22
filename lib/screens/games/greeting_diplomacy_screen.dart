import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../design/states/empty_state.dart';
import '../../games/greeting_gauntlet/greeting_gauntlet_game.dart';
import '../../games/greeting_gauntlet/greeting_gauntlet_screen.dart';
import '../../l10n/l10n_of.dart';
import '../../utils/pan_african_design_system.dart';

/// Play hub slugs and ISO codes that already have register pack files.
const Map<String, String> kGreetingDiplomacyRegisterFileCodes = {
  'yoruba': 'yo',
  'yo': 'yo',
  'hausa': 'ha',
  'ha': 'ha',
  'igbo': 'ig',
  'ig': 'ig',
  'swahili': 'sw',
  'sw': 'sw',
  'zulu': 'zu',
  'zu': 'zu',
  'xhosa': 'xh',
  'xh': 'xh',
  'pidgin': 'pcm',
  'pcm': 'pcm',
};

/// Maps a Play language slug or ISO code to an existing register filename stem.
///
/// Returns `null` when this build has no register pack for [language].
String? greetingDiplomacyRegisterFileCode(String language) {
  final key = language.trim().toLowerCase();
  if (key.isEmpty) return null;
  return kGreetingDiplomacyRegisterFileCodes[key];
}

/// Greeting Diplomacy shelf entry (F-067 / P-137).
///
/// Live play uses Greeting Gauntlet only after expert-reviewed register rounds
/// load for the mapped language. Bundled GreetingDiplomacy scenarios, fallback
/// greetings, and invented responses are not shown.
class GreetingDiplomacyGame extends StatefulWidget {
  const GreetingDiplomacyGame({
    super.key,
    required this.language,
    this.level,
    this.onBack,
  });

  static const Key emptyKey = ValueKey<String>('greeting-diplomacy-empty');
  static const Key audioMissingKey =
      ValueKey<String>('greeting-diplomacy-audio-missing');
  static const Key retryKey = ValueKey<String>('greeting-diplomacy-retry');
  static const Key loadingKey = ValueKey<String>('greeting-diplomacy-loading');

  final String language;
  final String? level;
  final VoidCallback? onBack;

  @override
  State<GreetingDiplomacyGame> createState() => _GreetingDiplomacyGameState();
}

enum _DiplomacyLoad { loading, ready, unavailable }

class _GreetingDiplomacyGameState extends State<GreetingDiplomacyGame> {
  int _retryEpoch = 0;
  _DiplomacyLoad _load = _DiplomacyLoad.loading;
  String? _registerCode;

  @override
  void initState() {
    super.initState();
    _resolveRounds();
  }

  @override
  void didUpdateWidget(covariant GreetingDiplomacyGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.language != widget.language) {
      _resolveRounds();
    }
  }

  Future<void> _resolveRounds() async {
    final epoch = _retryEpoch;
    setState(() {
      _load = _DiplomacyLoad.loading;
      _registerCode = null;
    });

    final mapped = greetingDiplomacyRegisterFileCode(widget.language);
    if (mapped == null) {
      if (!mounted || epoch != _retryEpoch) return;
      setState(() => _load = _DiplomacyLoad.unavailable);
      return;
    }

    final rounds = await loadGauntletRoundsForLanguage(mapped);
    if (!mounted || epoch != _retryEpoch) return;
    setState(() {
      if (rounds.isEmpty) {
        _load = _DiplomacyLoad.unavailable;
        _registerCode = null;
      } else {
        _load = _DiplomacyLoad.ready;
        _registerCode = mapped;
      }
    });
  }

  void _retry() {
    setState(() => _retryEpoch++);
    _resolveRounds();
  }

  void _handleBack() {
    (widget.onBack ?? () => Navigator.of(context).maybePop())();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);

    return Scaffold(
      backgroundColor: PanAfricanColors.surface,
      appBar: AppBar(
        backgroundColor: PanAfricanColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _handleBack,
          tooltip: l10n.greetingDiplomacy067Back,
        ),
        title: Text(
          l10n.gmNameGreetingDiplomacyChallenge,
          style: PanAfricanTypography.titleMedium(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                PanAfricanSpacing.md,
                PanAfricanSpacing.sm,
                PanAfricanSpacing.md,
                PanAfricanSpacing.sm,
              ),
              child: Text(
                l10n.greetingDiplomacy067AudioMissing,
                key: GreetingDiplomacyGame.audioMissingKey,
                style: PanAfricanTypography.bodySmall(context).copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    switch (_load) {
      case _DiplomacyLoad.loading:
        return const Center(
          key: GreetingDiplomacyGame.loadingKey,
          child: CircularProgressIndicator(),
        );
      case _DiplomacyLoad.ready:
        final code = _registerCode;
        if (code == null) {
          return _UnavailableBody(
            key: GreetingDiplomacyGame.emptyKey,
            onRetry: _retry,
          );
        }
        return GreetingGauntletScreen(
          key: ValueKey<String>(
            'greeting-diplomacy-gauntlet-$code-$_retryEpoch',
          ),
          language: code,
          onBack: _handleBack,
        );
      case _DiplomacyLoad.unavailable:
        return _UnavailableBody(
          key: GreetingDiplomacyGame.emptyKey,
          onRetry: _retry,
        );
    }
  }
}

class _UnavailableBody extends StatelessWidget {
  const _UnavailableBody({
    super.key,
    required this.onRetry,
  });

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: LingEmptyState(
          title: l10n.greetingDiplomacy067EmptyTitle,
          whatHappened: l10n.greetingDiplomacy067EmptyWhat,
          why: l10n.greetingDiplomacy067EmptyWhy,
          whatToDo: l10n.greetingDiplomacy067EmptyNext,
          actionLabel: l10n.greetingDiplomacy067Retry,
          unavailableLabel: l10n.commonStateUnavailable,
          onAction: onRetry,
        ),
      ),
    );
  }
}
