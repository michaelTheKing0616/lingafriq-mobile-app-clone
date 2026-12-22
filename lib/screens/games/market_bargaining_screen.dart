import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../design/states/empty_state.dart';
import '../../games/market_haggle/market_haggle_game.dart';
import '../../games/market_haggle/market_haggle_screen.dart';
import '../../l10n/l10n_of.dart';
import '../../utils/pan_african_design_system.dart';

/// Market Bargaining shelf entry (F-068 / P-138).
///
/// Live play uses Market Haggle only after expert-reviewed register phrases
/// load for the mapped language. Fallback market scenarios and unreviewed
/// bundled MarketBargaining content are not shown.
class MarketBargainingGame extends StatefulWidget {
  const MarketBargainingGame({
    super.key,
    required this.language,
    this.level,
    this.onBack,
  });

  static const Key emptyKey = ValueKey<String>('market-bargaining-empty');
  static const Key retryKey = ValueKey<String>('market-bargaining-retry');
  static const Key loadingKey = ValueKey<String>('market-bargaining-loading');

  final String language;
  final String? level;
  final VoidCallback? onBack;

  @override
  State<MarketBargainingGame> createState() => _MarketBargainingGameState();
}

enum _BargainingLoad { loading, ready, unavailable }

class _MarketBargainingGameState extends State<MarketBargainingGame> {
  int _retryEpoch = 0;
  _BargainingLoad _load = _BargainingLoad.loading;
  String? _registerCode;

  @override
  void initState() {
    super.initState();
    _resolvePhrases();
  }

  @override
  void didUpdateWidget(covariant MarketBargainingGame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.language != widget.language) {
      _resolvePhrases();
    }
  }

  Future<void> _resolvePhrases() async {
    final epoch = _retryEpoch;
    setState(() {
      _load = _BargainingLoad.loading;
      _registerCode = null;
    });

    final mapped = marketHaggleRegisterFileCode(widget.language);
    if (mapped == null) {
      if (!mounted || epoch != _retryEpoch) return;
      setState(() => _load = _BargainingLoad.unavailable);
      return;
    }

    final phrases = await loadHagglePhrasesForLanguage(mapped);
    if (!mounted || epoch != _retryEpoch) return;
    setState(() {
      if (phrases.length < 2) {
        _load = _BargainingLoad.unavailable;
        _registerCode = null;
      } else {
        _load = _BargainingLoad.ready;
        _registerCode = mapped;
      }
    });
  }

  void _retry() {
    setState(() => _retryEpoch++);
    _resolvePhrases();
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
          tooltip: l10n.marketBargaining068Back,
        ),
        title: Text(
          l10n.marketBargaining068Title,
          style: PanAfricanTypography.titleMedium(context),
        ),
      ),
      body: SafeArea(child: _body()),
    );
  }

  Widget _body() {
    switch (_load) {
      case _BargainingLoad.loading:
        return const Center(
          key: MarketBargainingGame.loadingKey,
          child: CircularProgressIndicator(),
        );
      case _BargainingLoad.ready:
        final code = _registerCode;
        if (code == null) {
          return _UnavailableBody(
            key: MarketBargainingGame.emptyKey,
            onRetry: _retry,
          );
        }
        return MarketHaggleScreen(
          key: ValueKey<String>(
            'market-bargaining-haggle-$code-$_retryEpoch',
          ),
          language: code,
          onBack: _handleBack,
        );
      case _BargainingLoad.unavailable:
        return _UnavailableBody(
          key: MarketBargainingGame.emptyKey,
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
          title: l10n.marketBargaining068EmptyTitle,
          whatHappened: l10n.marketBargaining068EmptyWhat,
          why: l10n.marketBargaining068EmptyWhy,
          whatToDo: l10n.marketBargaining068EmptyNext,
          actionLabel: l10n.marketBargaining068Retry,
          unavailableLabel: l10n.commonStateUnavailable,
          onAction: onRetry,
        ),
      ),
    );
  }
}
