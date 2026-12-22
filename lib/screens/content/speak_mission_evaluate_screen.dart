import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/services/learning/dialect_preference_service.dart';
import 'package:lingafriq/services/learning/speak_mission_service.dart';
import 'package:lingafriq/services/voice/audio_recording_service.dart';
import 'package:lingafriq/utils/connectivity_helper.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';

class SpeakMissionEvaluateScreen extends ConsumerStatefulWidget {
  final String languageCode;
  final String scenarioId;
  final String scenarioTitle;
  final List<String> referenceKeywords;
  final String registerContext;

  const SpeakMissionEvaluateScreen({
    super.key,
    required this.languageCode,
    required this.scenarioId,
    required this.scenarioTitle,
    required this.referenceKeywords,
    required this.registerContext,
  });

  @override
  ConsumerState<SpeakMissionEvaluateScreen> createState() =>
      _SpeakMissionEvaluateScreenState();
}

class _SpeakMissionEvaluateScreenState
    extends ConsumerState<SpeakMissionEvaluateScreen> {
  final _rec = AudioRecordingService();
  final _svc = SpeakMissionService();
  final _dialectSvc = DialectPreferenceService();

  bool _busy = false;
  bool _offline = false;
  String? _recordingPath;
  String _transcript = '';
  SpeakMissionEvaluationResult? _result;
  String? _error;
  String? _dialectTag;
  Uint8List? _lastBytes;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final pref = await _dialectSvc.get(umbrellaLanguage: widget.languageCode);
        final tag = pref?['preferredDialectTag']?.toString();
        if (tag != null && tag.trim().isNotEmpty && mounted) {
          setState(() => _dialectTag = tag.trim());
        }
      } catch (_) {
        // Dialect is optional; evaluation still runs without a tag.
      }
      await _refreshOffline();
    });
  }

  Future<void> _refreshOffline() async {
    final online = await ConnectivityHelper.hasConnection();
    if (!mounted) return;
    setState(() => _offline = !online);
  }

  Future<void> _start() async {
    await _refreshOffline();
    if (_offline) {
      setState(() => _error = l10nOf(context).homeOfflineTitle);
      return;
    }
    setState(() {
      _error = null;
      _result = null;
      _transcript = '';
      _lastBytes = null;
    });
    final path = await _rec.startRecording();
    if (path == null) {
      setState(() => _error = 'Microphone permission denied or recorder unavailable.');
      return;
    }
    setState(() => _recordingPath = path);
  }

  Future<String> _transcribeViaGateway(Uint8List bytes) async {
    final errorCopy = l10nOf(context).errorOccurred;
    final dio = ref.read(client);
    final response = await dio.post(
      ApiContract.url(ApiContract.voice.sttTranscribe),
      data: FormData.fromMap({
        'audio': MultipartFile.fromBytes(bytes, filename: 'audio.wav'),
        'file': MultipartFile.fromBytes(bytes, filename: 'audio.wav'),
        'language': widget.languageCode,
        'task': 'transcribe',
      }),
    );
    final data = response.data;
    if (data is! Map) {
      throw Exception(errorCopy);
    }
    final text = (data['text'] ?? data['transcription'] ?? '').toString().trim();
    if (text.isEmpty) {
      throw Exception(errorCopy);
    }
    return text;
  }

  Future<void> _evaluateBytes(Uint8List bytes) async {
    final l10n = l10nOf(context);
    await _refreshOffline();
    if (_offline) {
      throw Exception(l10n.homeOfflineTitle);
    }
    final transcript = _transcript.isNotEmpty
        ? _transcript
        : await _transcribeViaGateway(bytes);
    if (!mounted) return;
    setState(() => _transcript = transcript);

    final result = await _svc.evaluate(
      language: widget.languageCode,
      dialectTag: _dialectTag,
      scenarioId: widget.scenarioId,
      transcript: transcript,
      referenceKeywords: widget.referenceKeywords,
      registerContext: widget.registerContext,
    );
    if (!result.isRubricGrounded) {
      throw const SpeakMissionEvaluationUnavailable();
    }
    if (!mounted) return;
    setState(() => _result = result);
  }

  Future<void> _stopAndEvaluate() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final path = await _rec.stopRecording();
      final p = path ?? _recordingPath;
      if (p == null) throw Exception('No recording found');
      final bytes = await _rec.getRecordingBytes(p);
      if (bytes == null || bytes.isEmpty) {
        throw Exception('Could not read recording');
      }
      _lastBytes = bytes;
      await _evaluateBytes(bytes);
    } on SpeakMissionEvaluationUnavailable {
      if (mounted) {
        setState(() {
          _result = null;
          _error = l10nOf(context).pron_unavailable;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _result = null;
          _error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
      final rp = _recordingPath;
      if (rp != null) {
        try {
          final f = File(rp);
          if (await f.exists()) {
            await f.delete();
          }
        } catch (_) {}
      }
      _recordingPath = null;
    }
  }

  Future<void> _retry() async {
    final bytes = _lastBytes;
    if (bytes == null || bytes.isEmpty) {
      await _start();
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
    });
    try {
      await _evaluateBytes(bytes);
    } on SpeakMissionEvaluationUnavailable {
      if (mounted) {
        setState(() {
          _result = null;
          _error = l10nOf(context).pron_unavailable;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _result = null;
          _error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final isRecording = _rec.isRecording;
    return Scaffold(
      backgroundColor: PolieColors.obsidian,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: PolieColors.textPrimary,
        title: Text('Speak Mission: ${widget.scenarioTitle}'),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(PolieSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Record a short response (10–30s). We’ll grade comprehensibility, intent, register, and repair strategy.',
                style: PolieTypography.body(context)
                    .copyWith(color: PolieColors.textSecondary),
              ),
              SizedBox(height: PolieSpacing.lg),
              if (_offline)
                Padding(
                  padding: EdgeInsets.only(bottom: PolieSpacing.md),
                  child: Text(
                    l10n.homeOfflineTitle,
                    style: PolieTypography.bodySmall(context)
                        .copyWith(color: PolieColors.textPrimary),
                  ),
                ),
              if (_busy)
                Padding(
                  padding: EdgeInsets.only(bottom: PolieSpacing.md),
                  child: Text(
                    l10n.loading,
                    style: PolieTypography.bodySmall(context)
                        .copyWith(color: PolieColors.textSecondary),
                  ),
                ),
              if (_error != null)
                Container(
                  padding: EdgeInsets.all(PolieSpacing.md),
                  decoration: BoxDecoration(
                    color: PolieColors.error.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(PolieRadius.md),
                    border: Border.all(
                      color: PolieColors.error.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _error!,
                        style: PolieTypography.bodySmall(context)
                            .copyWith(color: PolieColors.textPrimary),
                      ),
                      TextButton(
                        onPressed: _busy ? null : _retry,
                        child: Text(l10n.tryAgain),
                      ),
                    ],
                  ),
                ),
              if (_transcript.isNotEmpty) ...[
                SizedBox(height: PolieSpacing.md),
                Text(
                  'Transcript',
                  style: PolieTypography.h3(context)
                      .copyWith(color: PolieColors.textPrimary),
                ),
                SizedBox(height: PolieSpacing.sm),
                Text(
                  _transcript,
                  style: PolieTypography.body(context)
                      .copyWith(color: PolieColors.textPrimary),
                ),
              ],
              if (_result != null && _result!.isRubricGrounded) ...[
                SizedBox(height: PolieSpacing.lg),
                Text(
                  'Scores',
                  style: PolieTypography.h3(context)
                      .copyWith(color: PolieColors.textPrimary),
                ),
                SizedBox(height: PolieSpacing.sm),
                _ScoreRow(
                  label: 'Comprehensibility',
                  value: _result!.scores['comprehensibility'],
                ),
                _ScoreRow(
                  label: 'Intent',
                  value: _result!.scores['intent'],
                ),
                _ScoreRow(
                  label: 'Register',
                  value: _result!.scores['register'],
                ),
                _ScoreRow(
                  label: 'Repair',
                  value: _result!.scores['repair'],
                ),
              ] else if (_transcript.isNotEmpty &&
                  _result == null &&
                  _error == null &&
                  !_busy) ...[
                SizedBox(height: PolieSpacing.lg),
                Text(
                  l10n.pron_unavailable,
                  style: PolieTypography.body(context)
                      .copyWith(color: PolieColors.textPrimary),
                ),
              ],
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _busy
                          ? null
                          : isRecording
                              ? _stopAndEvaluate
                              : _start,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isRecording
                            ? PolieColors.goldEmber
                            : PolieColors.electricTeal,
                        foregroundColor: PolieColors.obsidian,
                        padding:
                            EdgeInsets.symmetric(vertical: PolieSpacing.md),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(PolieRadius.md),
                        ),
                      ),
                      child: _busy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              isRecording ? 'Stop & Evaluate' : 'Start Recording',
                            ),
                    ),
                  ),
                  SizedBox(width: PolieSpacing.md),
                  IconButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.close_rounded),
                    color: PolieColors.textPrimary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final String label;
  final dynamic value;
  const _ScoreRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    if (value is! num) {
      return const SizedBox.shrink();
    }
    final n = (value as num).toInt();
    return Padding(
      padding: EdgeInsets.only(bottom: PolieSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: PolieTypography.body(context)
                  .copyWith(color: PolieColors.textSecondary),
            ),
          ),
          Text(
            '$n',
            style: PolieTypography.body(context)
                .copyWith(color: PolieColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
