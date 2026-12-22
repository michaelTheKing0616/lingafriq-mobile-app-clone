import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:lingafriq/design/components/ling_button.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/design/states/offline_state.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/services/learning/code_switch_session_service.dart';
import 'package:lingafriq/services/learning/register_coach_service.dart';
import 'package:lingafriq/utils/transport_error_policy.dart';

/// Two Speak coaches that used to sit behind one lab label.
class SpeakEngineLabScreen extends StatefulWidget {
  const SpeakEngineLabScreen({
    super.key,
    this.startCodeSwitch,
    this.evaluateRegister,
  });

  static const String routePath = '/speak/code-switch';

  static const Key loadingKey = ValueKey<String>('speak-coaches-loading');
  static const Key emptyKey = ValueKey<String>('speak-coaches-empty');
  static const Key errorKey = ValueKey<String>('speak-coaches-error');
  static const Key offlineKey = ValueKey<String>('speak-coaches-offline');
  static const Key codeSwitchKey = ValueKey<String>('speak-code-switch-coach');
  static const Key respectKey = ValueKey<String>('speak-respect-coach');

  final Future<Map<String, dynamic>> Function()? startCodeSwitch;
  final Future<Map<String, dynamic>> Function()? evaluateRegister;

  @override
  State<SpeakEngineLabScreen> createState() => _SpeakEngineLabScreenState();
}

enum _CoachStatus { idle, loading, empty, error, offline, ready }

class _SpeakEngineLabScreenState extends State<SpeakEngineLabScreen> {
  final CodeSwitchSessionService _codeSwitch = CodeSwitchSessionService();
  final RegisterCoachService _registerCoach = RegisterCoachService();

  final TextEditingController _langCtrl = TextEditingController(text: 'yoruba');
  final TextEditingController _topicCtrl = TextEditingController(
    text: 'market_bargain',
  );
  final TextEditingController _utteranceCtrl = TextEditingController();
  final TextEditingController _coachLangCtrl = TextEditingController(
    text: 'yoruba',
  );
  String _registerContext = 'elder';

  _CoachStatus _codeStatus = _CoachStatus.idle;
  _CoachStatus _respectStatus = _CoachStatus.idle;
  Map<String, dynamic>? _codeResult;
  Map<String, dynamic>? _respectResult;

  @override
  void dispose() {
    _langCtrl.dispose();
    _topicCtrl.dispose();
    _utteranceCtrl.dispose();
    _coachLangCtrl.dispose();
    super.dispose();
  }

  Future<void> _runCodeSwitch() async {
    setState(() {
      _codeStatus = _CoachStatus.loading;
      _codeResult = null;
    });
    try {
      final Map<String, dynamic> data = widget.startCodeSwitch != null
          ? await widget.startCodeSwitch!()
          : await _codeSwitch.startSession(
              language: _langCtrl.text,
              topic: _topicCtrl.text.isEmpty
                  ? 'market_bargain'
                  : _topicCtrl.text,
            );
      if (!mounted) return;
      setState(() {
        _codeResult = data;
        _codeStatus = _coachHasBody(data)
            ? _CoachStatus.ready
            : _CoachStatus.empty;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      setState(() {
        _codeStatus = TransportErrorPolicy.isNetworkIssue(error)
            ? _CoachStatus.offline
            : _CoachStatus.error;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _codeStatus = _CoachStatus.error);
    }
  }

  Future<void> _runRegisterCoach() async {
    setState(() {
      _respectStatus = _CoachStatus.loading;
      _respectResult = null;
    });
    try {
      final Map<String, dynamic> data = widget.evaluateRegister != null
          ? await widget.evaluateRegister!()
          : await _registerCoach.evaluate(
              utterance: _utteranceCtrl.text,
              language: _coachLangCtrl.text,
              context: _registerContext,
            );
      if (!mounted) return;
      setState(() {
        _respectResult = data;
        _respectStatus = _coachHasBody(data)
            ? _CoachStatus.ready
            : _CoachStatus.empty;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      setState(() {
        _respectStatus = TransportErrorPolicy.isNetworkIssue(error)
            ? _CoachStatus.offline
            : _CoachStatus.error;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _respectStatus = _CoachStatus.error);
    }
  }

  bool _coachHasBody(Map<String, dynamic> data) {
    for (final Object? value in data.values) {
      if (value == null) continue;
      if (value is String && value.trim().isEmpty) continue;
      if (value is Iterable && value.isEmpty) continue;
      if (value is Map && value.isEmpty) continue;
      if (value == false) continue;
      return true;
    }
    return false;
  }

  String? _shownScore(Map<String, dynamic> data) {
    final Object? source = data['score_source'] ?? data['source'];
    if (source?.toString() != 'real_scorer') return null;
    final Object? raw = data['naturalness'] ?? data['score'];
    if (raw is! num) return null;
    final double value = raw.toDouble();
    if (!value.isFinite || value < 0) return null;
    if (value <= 1) return '${(value * 100).round()}';
    if (value <= 100) return '${value.round()}';
    return null;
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
              l10n.hubHSpeakCodeSwitch,
              style: lingBody(palette.onSurface),
            ),
            const SizedBox(height: LingAfriqTokens.spacing16),
            Text(
              'Approved curriculum content is not available for these coaches.',
              style: lingBody(palette.onSurface),
            ),
            const SizedBox(height: LingAfriqTokens.spacing16),
            _codeSwitchSection(l10n, palette),
            const SizedBox(height: LingAfriqTokens.spacing16),
            _respectSection(l10n, palette),
            const SizedBox(height: LingAfriqTokens.spacing16),
            LingButton(
              label: l10n.hubHSpeakBack,
              unavailableLabel: l10n.commonStateUnavailable,
              onPressed: () {
                final NavigatorState nav = Navigator.of(context);
                if (nav.canPop()) nav.pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _codeSwitchSection(AppLocalizations l10n, LingPalette palette) {
    return Column(
      key: SpeakEngineLabScreen.codeSwitchKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Code-Switch Coach', style: lingBody(palette.onSurface)),
        const SizedBox(height: LingAfriqTokens.spacing8),
        TextField(
          controller: _langCtrl,
          decoration: const InputDecoration(labelText: 'Language'),
        ),
        TextField(
          controller: _topicCtrl,
          decoration: const InputDecoration(labelText: 'Topic'),
        ),
        const SizedBox(height: LingAfriqTokens.spacing8),
        LingButton(
          label: 'Start Code-Switch Coach',
          unavailableLabel: l10n.commonStateUnavailable,
          onPressed: _codeStatus == _CoachStatus.loading ? null : _runCodeSwitch,
        ),
        const SizedBox(height: LingAfriqTokens.spacing8),
        _coachBody(
          l10n: l10n,
          palette: palette,
          status: _codeStatus,
          result: _codeResult,
          onRetry: _runCodeSwitch,
        ),
      ],
    );
  }

  Widget _respectSection(AppLocalizations l10n, LingPalette palette) {
    return Column(
      key: SpeakEngineLabScreen.respectKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Respect Coach', style: lingBody(palette.onSurface)),
        const SizedBox(height: LingAfriqTokens.spacing8),
        TextField(
          controller: _utteranceCtrl,
          decoration: const InputDecoration(labelText: 'Sentence'),
        ),
        TextField(
          controller: _coachLangCtrl,
          decoration: const InputDecoration(labelText: 'Language'),
        ),
        DropdownButtonFormField<String>(
          initialValue: _registerContext,
          decoration: const InputDecoration(labelText: 'Who you are speaking to'),
          items: const <DropdownMenuItem<String>>[
            DropdownMenuItem<String>(value: 'elder', child: Text('Elder')),
            DropdownMenuItem<String>(value: 'peer', child: Text('Peer')),
            DropdownMenuItem<String>(value: 'child', child: Text('Child')),
          ],
          onChanged: (String? value) {
            setState(() => _registerContext = value ?? 'peer');
          },
        ),
        const SizedBox(height: LingAfriqTokens.spacing8),
        LingButton(
          label: 'Ask Respect Coach',
          unavailableLabel: l10n.commonStateUnavailable,
          onPressed: _respectStatus == _CoachStatus.loading
              ? null
              : _runRegisterCoach,
        ),
        const SizedBox(height: LingAfriqTokens.spacing8),
        _coachBody(
          l10n: l10n,
          palette: palette,
          status: _respectStatus,
          result: _respectResult,
          onRetry: _runRegisterCoach,
        ),
      ],
    );
  }

  Widget _coachBody({
    required AppLocalizations l10n,
    required LingPalette palette,
    required _CoachStatus status,
    required Map<String, dynamic>? result,
    required VoidCallback onRetry,
  }) {
    switch (status) {
      case _CoachStatus.idle:
        return const SizedBox.shrink();
      case _CoachStatus.loading:
        return Text(
          l10n.loading,
          key: SpeakEngineLabScreen.loadingKey,
          style: lingBody(palette.onSurface),
        );
      case _CoachStatus.empty:
        return LingEmptyState(
          key: SpeakEngineLabScreen.emptyKey,
          title: l10n.hubHSpeakCodeSwitch,
          whatHappened: 'The coach returned no rewrite.',
          why: 'The server reply had no usable lines.',
          whatToDo: l10n.commonActionTryAgain,
          actionLabel: l10n.commonActionTryAgain,
          unavailableLabel: l10n.commonStateUnavailable,
          onAction: onRetry,
        );
      case _CoachStatus.error:
        return LingErrorState(
          key: SpeakEngineLabScreen.errorKey,
          whatHappened: 'The coach did not answer.',
          why: 'The request failed.',
          whatToDo: l10n.commonActionTryAgain,
          actionLabel: l10n.commonActionTryAgain,
          unavailableLabel: l10n.commonStateUnavailable,
          onAction: onRetry,
        );
      case _CoachStatus.offline:
        return LingOfflineState(
          key: SpeakEngineLabScreen.offlineKey,
          whatHappened: l10n.shellOfflineWhat,
          why: 'The coach needs a network connection.',
          whatToDo: l10n.shellOfflineNext,
          queuedActions: 0,
          actionLabel: l10n.commonActionTryAgain,
          unavailableLabel: l10n.commonStateUnavailable,
          onAction: onRetry,
        );
      case _CoachStatus.ready:
        final Map<String, dynamic> data = result ?? const <String, dynamic>{};
        final String? score = _shownScore(data);
        final List<Widget> lines = <Widget>[
          if (score == null)
            Text(
              'We could not score this clearly. No score is shown.',
              style: lingBody(palette.onSurface),
            )
          else
            Text(score, style: lingBody(palette.onSurface)),
        ];
        data.forEach((String key, Object? value) {
          if (value == null) return;
          if (key == 'success' ||
              key == 'score' ||
              key == 'naturalness' ||
              key == 'score_source' ||
              key == 'source') {
            return;
          }
          final String text = value.toString().trim();
          if (text.isEmpty) return;
          lines.add(Text(text, style: lingBody(palette.onSurface)));
        });
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: lines,
        );
    }
  }
}
