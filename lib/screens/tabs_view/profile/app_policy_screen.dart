import 'package:flutter/material.dart';
import 'package:lingafriq/design/components/ling_button.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/design/states/offline_state.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';

/// What a Policy load returned. [ready] is the only status that carries text.
enum PolicyPageStatus { loading, ready, empty, error, offline }

class PolicyView {
  const PolicyView._(this.status, this.body);

  const PolicyView.ready(String body) : this._(PolicyPageStatus.ready, body);

  const PolicyView.empty() : this._(PolicyPageStatus.empty, null);

  const PolicyView.error() : this._(PolicyPageStatus.error, null);

  const PolicyView.offline() : this._(PolicyPageStatus.offline, null);

  final PolicyPageStatus status;
  final String? body;
}

/// In-app App Policy.
///
/// There is no stored or API policy document in the app. With no loader and no
/// stored text, the page is unavailable. A failed load with nothing stored
/// shows Retry. Stored policy text still shows when a later load fails.
class AppPolicyScreen extends StatefulWidget {
  const AppPolicyScreen({super.key, this.load, this.stored});

  /// Named route `policy`.
  static const String routeKey = 'policy';

  static const Key emptyKey = ValueKey<String>('app-policy-empty');

  static const Key errorKey = ValueKey<String>('app-policy-error');

  static const Key offlineKey = ValueKey<String>('app-policy-offline');

  static const Key bodyKey = ValueKey<String>('app-policy-body');

  /// Loads the policy. Null means there is no remote policy to fetch.
  final Future<PolicyView> Function()? load;

  /// Previously saved policy text. Shown when a load fails or no loader is passed.
  final String? stored;

  @override
  State<AppPolicyScreen> createState() => _AppPolicyScreenState();
}

class _AppPolicyScreenState extends State<AppPolicyScreen> {
  PolicyPageStatus _status = PolicyPageStatus.loading;
  String? _body;

  String? get _storedBody {
    final String text = (widget.stored ?? '').trim();
    if (text.isEmpty) return null;
    return text;
  }

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(AppPolicyScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.load, widget.load) ||
        oldWidget.stored != widget.stored) {
      _start();
    }
  }

  void _start() {
    final String? stored = _storedBody;
    if (widget.load == null) {
      _body = stored;
      _status = stored == null
          ? PolicyPageStatus.empty
          : PolicyPageStatus.ready;
      return;
    }
    _body = stored;
    _status = stored == null
        ? PolicyPageStatus.loading
        : PolicyPageStatus.ready;
    _run();
  }

  Future<void> _run() async {
    final Future<PolicyView> Function()? load = widget.load;
    if (load == null) {
      if (!mounted) return;
      final String? stored = _storedBody;
      setState(() {
        _body = stored;
        _status = stored == null
            ? PolicyPageStatus.empty
            : PolicyPageStatus.ready;
      });
      return;
    }
    try {
      final PolicyView view = await load();
      if (!mounted) return;
      final String body = (view.body ?? '').trim();
      final String? stored = _storedBody;
      setState(() {
        if (view.status == PolicyPageStatus.ready && body.isNotEmpty) {
          _status = PolicyPageStatus.ready;
          _body = body;
          return;
        }
        if (stored != null) {
          _status = PolicyPageStatus.ready;
          _body = stored;
          return;
        }
        _body = null;
        if (view.status == PolicyPageStatus.offline) {
          _status = PolicyPageStatus.offline;
        } else if (view.status == PolicyPageStatus.error ||
            view.status == PolicyPageStatus.loading) {
          _status = PolicyPageStatus.error;
        } else {
          _status = PolicyPageStatus.empty;
        }
      });
    } catch (_) {
      if (!mounted) return;
      final String? stored = _storedBody;
      setState(() {
        if (stored != null) {
          _status = PolicyPageStatus.ready;
          _body = stored;
          return;
        }
        _status = PolicyPageStatus.error;
        _body = null;
      });
    }
  }

  void _retry() {
    final String? stored = _storedBody;
    setState(() {
      _body = stored;
      _status = stored == null
          ? PolicyPageStatus.loading
          : PolicyPageStatus.ready;
    });
    _run();
  }

  void _back() {
    final NavigatorState? navigator = Navigator.maybeOf(context);
    if (navigator != null && navigator.canPop()) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = l10nOf(context);
    final LingPalette palette = LingPalette.of(Theme.of(context).brightness);
    return Scaffold(
      backgroundColor: palette.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(LingAfriqTokens.spacing16),
          children: <Widget>[
            Text(
              l10n.shellAppPolicy,
              style: lingBody(palette.onSurface),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
            const SizedBox(height: LingAfriqTokens.spacing16),
            _content(l10n, palette),
            const SizedBox(height: LingAfriqTokens.spacing16),
            LingButton(
              label: l10n.shellBack,
              unavailableLabel: l10n.commonStateUnavailable,
              onPressed: _back,
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(AppLocalizations l10n, LingPalette palette) {
    switch (_status) {
      case PolicyPageStatus.loading:
        return Text(
          l10n.loading,
          style: lingBody(palette.onSurface),
          softWrap: true,
          overflow: TextOverflow.visible,
        );
      case PolicyPageStatus.empty:
        return Text(
          l10n.commonStateUnavailable,
          key: AppPolicyScreen.emptyKey,
          style: lingBody(palette.onSurface),
          softWrap: true,
          overflow: TextOverflow.visible,
        );
      case PolicyPageStatus.error:
        return LingErrorState(
          key: AppPolicyScreen.errorKey,
          whatHappened: l10n.commonStateUnavailable,
          why: l10n.commonStateUnavailable,
          whatToDo: l10n.shellRetry,
          actionLabel: l10n.shellRetry,
          unavailableLabel: l10n.commonStateUnavailable,
          onAction: _retry,
        );
      case PolicyPageStatus.offline:
        return LingOfflineState(
          key: AppPolicyScreen.offlineKey,
          whatHappened: l10n.shellOfflineWhat,
          why: l10n.commonStateUnavailable,
          whatToDo: l10n.shellOfflineNext,
          queuedActions: 0,
          actionLabel: l10n.shellRetry,
          unavailableLabel: l10n.commonStateUnavailable,
          onAction: _retry,
        );
      case PolicyPageStatus.ready:
        return Text(
          _body ?? '',
          key: AppPolicyScreen.bodyKey,
          style: lingBody(palette.onSurface),
          softWrap: true,
          overflow: TextOverflow.visible,
        );
    }
  }
}
