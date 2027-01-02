import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/journey/journey_glyphs.g.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/services/passport/passport_service.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';
import 'package:lingafriq/screens/passport/passport_credential_screen.dart';
import 'package:lingafriq/screens/passport/passport_gate.dart';

enum _CatPhase { active, flagged, resultUnsure, noScore, unavailable, error }

/// Opens the speaking test only for learners at A2 or above who agreed
/// to its rules. An empty [language] means the learner's stored one.
class PassportProctoredSessionScreen extends StatelessWidget {
  final String language;
  final String proctorMode;
  final String? resumeSessionId;

  const PassportProctoredSessionScreen({
    super.key,
    required this.language,
    this.proctorMode = 'device_rules',
    this.resumeSessionId,
  });

  @override
  Widget build(BuildContext context) => PassportGate(
        language: language,
        child: (resolved) => _Session(
          language: passportLanguage(resolved),
          proctorMode: proctorMode,
          resumeSessionId: resumeSessionId,
        ),
      );
}

/// Built only after the learner agreed, so consent may be sent.
class _Session extends ConsumerStatefulWidget {
  final String language;
  final String proctorMode;
  final String? resumeSessionId;

  const _Session({
    required this.language,
    required this.proctorMode,
    this.resumeSessionId,
  });

  @override
  ConsumerState<_Session> createState() => _PassportProctoredSessionScreenState();
}

class _PassportProctoredSessionScreenState extends ConsumerState<_Session>
    with WidgetsBindingObserver {
  late final PassportService _svc = ref.read(passportServiceProvider);
  late final PassportRecorder _rec = ref.read(passportRecorderProvider);

  bool _busy = true;
  String? _error;
  _CatPhase _phase = _CatPhase.error;
  PassportSessionStart? _session;
  String? _sessionToken;
  int _idx = 0;
  String? _recordingPath;
  DateTime? _recordingStartedAt;
  final List<Map<String, dynamic>> _recordings = [];
  String? _flagReason;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // _bootstrap reads the theme, which is not ready inside initState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_bootstrap());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_session == null || _sessionToken == null || _phase != _CatPhase.active) return;
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      unawaited(_reportFlag('app_backgrounded'));
    }
  }

  void _end(_CatPhase phase) {
    if (!mounted) return;
    setState(() {
      _phase = phase;
      _busy = false;
    });
  }

  Future<void> _bootstrap() async {
    if (!ref.read(passportEnabledProvider)) {
      _end(_CatPhase.unavailable);
      return;
    }
    try {
      setState(() {
        _busy = true;
        _error = null;
      });
      final PassportSessionStart s;
      if (widget.resumeSessionId != null && widget.resumeSessionId!.isNotEmpty) {
        s = await _svc.resumeSession(widget.resumeSessionId!);
        setState(() {
          _session = s;
          _sessionToken = s.sessionToken;
          _phase = _CatPhase.active;
          _busy = false;
        });
      } else {
        s = await _svc.startSession(
          language: widget.language,
          proctorMode: widget.proctorMode,
          integritySignals: {
            'platform': Theme.of(context).platform.toString(),
            'startedAt': DateTime.now().toUtc().toIso8601String(),
            'voiceConsent': true,
          },
        );
        setState(() {
          _session = s;
          _sessionToken = s.sessionToken;
          _phase = _CatPhase.active;
          _busy = false;
        });
      }
    } on PassportUnavailableException {
      _end(_CatPhase.unavailable);
    } on PassportCatException catch (e) {
      setState(() {
        _error = e.code;
        _phase = _CatPhase.error;
        _busy = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _phase = _CatPhase.error;
        _busy = false;
      });
    }
  }

  Future<void> _reportFlag(String reason) async {
    if (_session == null || _sessionToken == null) return;
    try {
      await _svc.reportIntegrityViolation(
        sessionId: _session!.sessionId,
        sessionToken: _sessionToken!,
        reason: reason,
      );
      setState(() {
        _phase = _CatPhase.flagged;
        _flagReason = reason;
      });
    } catch (_) {
      setState(() {
        _phase = _CatPhase.flagged;
        _flagReason = reason;
      });
    }
  }

  Future<void> _beginRecording() async {
    if (_session == null || _phase != _CatPhase.active) return;
    final path = await _rec.start();
    if (path == null) {
      await _reportFlag('audio_unavailable');
      return;
    }
    setState(() {
      _recordingPath = path;
      _recordingStartedAt = _rec.now();
    });
  }

  Future<void> _stopAndUpload() async {
    if (_busy || _session == null || _sessionToken == null || _phase != _CatPhase.active) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final prompt = _session!.prompts[_idx];
      await _rec.stop();
      final p = _recordingPath;
      if (p == null) throw Exception('No recording path');
      final duration = _recordingStartedAt == null
          ? 0
          : _rec.now().difference(_recordingStartedAt!).inSeconds;
      if (duration < 2) {
        await _reportFlag('audio_lost');
        return;
      }
      final up = await _svc.uploadRecording(
        sessionId: _session!.sessionId,
        promptId: prompt.promptId,
        filePath: p,
        durationSec: duration,
      );
      if (isPassportPrereqRefusal(up)) {
        _end(_CatPhase.unavailable);
        return;
      }
      if (passportUnsure(up)) {
        _end(_CatPhase.resultUnsure);
        return;
      }
      final serverScore = up['itemScore'] ?? up['score'];
      if (serverScore is! num) {
        _end(_CatPhase.noScore);
        return;
      }
      final itemScore = serverScore.toDouble();
      _recordings.removeWhere((r) => r['promptId'] == prompt.promptId);
      _recordings.add({
        'promptId': prompt.promptId,
        'storageKey': up['storageKey'],
        'durationSec': up['durationSec'] ?? duration,
        'itemScore': itemScore,
      });

      final next = await _svc.advanceCatStep(
        sessionId: _session!.sessionId,
        sessionToken: _sessionToken!,
        promptId: prompt.promptId,
        itemScore: itemScore,
      );

      if (next != null) {
        final prompts = List<PassportPrompt>.from(_session!.prompts);
        if (_idx + 1 < prompts.length) {
          prompts[_idx + 1] = next;
        } else {
          prompts.add(next);
        }
        setState(() {
          _session = PassportSessionStart(
            sessionId: _session!.sessionId,
            sessionToken: _sessionToken!,
            rules: _session!.rules,
            prompts: prompts,
          );
          _idx++;
          _recordingPath = null;
          _recordingStartedAt = null;
          _busy = false;
        });
        return;
      }

      final submitted = await _svc.submit(
        sessionId: _session!.sessionId,
        sessionToken: _sessionToken!,
        recordings: _recordings,
        rubric: {},
        integritySignals: {
          'completedAt': DateTime.now().toUtc().toIso8601String(),
          'recordingCount': _recordings.length,
          'voiceConsent': true,
        },
      );

      if (!mounted) return;
      if (isPassportPrereqRefusal(submitted) ||
          !ref.read(passportEnabledProvider)) {
        _end(_CatPhase.unavailable);
        return;
      }
      if (submitted['heldForReview'] == true) {
        setState(() {
          _phase = _CatPhase.flagged;
          _flagReason = submitted['flagReason']?.toString() ?? 'held_for_review';
          _busy = false;
        });
        return;
      }
      if (passportUnsure(submitted)) {
        _end(_CatPhase.resultUnsure);
        return;
      }
      final token = submitted['verifyToken']?.toString() ?? '';
      final level = submitted['level']?.toString() ?? '';
      final scoredByServer = submitted['score'] is num &&
          submitted['scoredBy']?.toString() != 'local' &&
          submitted['localOnly'] != true;
      final score = scoredByServer ? (submitted['score'] as num).round() : 0;
      if (token.isNotEmpty && scoredByServer && level.isNotEmpty) {
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => PassportCredentialGate(
              child: PassportCredentialScreen(
                verifyToken: token,
                level: level,
                score: score,
              ),
            ),
          ),
        );
      } else {
        _end(_CatPhase.noScore);
      }
    } on PassportUnavailableException {
      _end(_CatPhase.unavailable);
    } catch (e) {
      setState(() {
        _error = e.toString();
        _phase = _CatPhase.error;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    switch (_phase) {
      case _CatPhase.unavailable:
        return PassportStop.unavailable(
          context,
          key: const Key('passport-unavailable'),
        );
      case _CatPhase.noScore:
        return PassportStop(
          key: const Key('passport-no-score'),
          glyph: JourneyGlyph.info,
          title: l.f033NoScoreTitle,
          body: l.f033NoScoreBody,
        );
      case _CatPhase.resultUnsure:
        return PassportStop(
          key: const Key('passport-unsure'),
          glyph: JourneyGlyph.waveform,
          title: l.f033UnsureTitle,
          body: l.f033UnsureBody,
        );
      case _CatPhase.active || _CatPhase.flagged || _CatPhase.error:
        break;
    }
    return PopScope(
      canPop: _phase != _CatPhase.active || !_rec.isRecording,
      onPopInvokedWithResult: (didPop, result) async {
        if (!_rec.isRecording) return;
        HapticFeedback.heavyImpact();
      },
      child: Scaffold(
        backgroundColor: PolieColors.obsidian,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: PolieColors.textPrimary,
          title: const Text('Passport speaking check'),
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(PolieSpacing.lg),
            child: _busy && _session == null
                ? const Center(child: CircularProgressIndicator())
                : _buildBody(context),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_phase == _CatPhase.flagged) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Session held for review',
            style: PolieTypography.h3(context).copyWith(color: PolieColors.goldEmber),
          ),
          SizedBox(height: PolieSpacing.md),
          Text(
            'We noticed something that breaks the proctoring rules (${_flagReason ?? 'integrity'}). A reviewer will look at this session before any level is issued.',
            style: PolieTypography.body(context).copyWith(color: PolieColors.textPrimary),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: PolieColors.textPrimary,
              ),
              child: const Text('Back'),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_error != null) ...[
          Container(
            padding: EdgeInsets.all(PolieSpacing.md),
            decoration: BoxDecoration(
              color: PolieColors.error.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(PolieRadius.md),
              border: Border.all(color: PolieColors.error.withValues(alpha: 0.4)),
            ),
            child: Text(
              _error!,
              style: PolieTypography.bodySmall(context).copyWith(color: PolieColors.textPrimary),
            ),
          ),
          TextButton(
            onPressed: _busy ? null : _bootstrap,
            child: Text(l10nOf(context).tryAgain),
          ),
        ],
        if (_session != null && _phase == _CatPhase.active) ...[
          Text(
            'Prompt ${_idx + 1}/${_session!.prompts.length}',
            style: PolieTypography.h3(context).copyWith(color: PolieColors.textPrimary),
          ),
          SizedBox(height: PolieSpacing.sm),
          Semantics(
            label: 'Speaking prompt',
            child: Text(
              _session!.prompts[_idx].text,
              style: PolieTypography.body(context).copyWith(color: PolieColors.textPrimary),
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _busy ? null : (_rec.isRecording ? _stopAndUpload : _beginRecording),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _rec.isRecording ? PolieColors.goldEmber : PolieColors.electricTeal,
                    foregroundColor: PolieColors.obsidian,
                    padding: EdgeInsets.symmetric(vertical: PolieSpacing.md),
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PolieRadius.md)),
                  ),
                  child: Text(_rec.isRecording ? 'Stop & continue' : 'Start recording'),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
