import 'dart:async';
import 'dart:io' show File;

import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/providers/dio_provider.dart' show client;
import 'package:lingafriq/screens/pronunciation/tone_overlay_view.dart'
    show ToneOverlayStatus;
import 'package:lingafriq/services/journey_platform.dart'
    show journeyStatusOptions;
import 'package:lingafriq/services/lens/lens_scoring_client.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

export 'package:lingafriq/screens/pronunciation/tone_overlay_view.dart'
    show SyllableToneOverlayRow, ToneOverlayStatus;
export 'package:lingafriq/services/lens/lens_scoring_client.dart'
    show LensScoreOutcome;

const String _logTag = 'journey_voice';

/// Plays recorded audio. Implementations never fall back to speech synthesis.
abstract class JourneyAudio {
  /// Plays a bundled asset, an http(s) URL or a local file.
  ///
  /// Completes when playback ends: true after it finished, false when it
  /// failed or was cut short by [stop] or another [play].
  Future<bool> play(String assetOrUrl, {bool slow = false});

  Future<void> stop();
}

/// [denied] also covers a permission that was never requested.
enum MicAccess { granted, denied, unavailable }

/// Records one short learner attempt to a temporary file.
abstract class JourneyRecorder {
  /// Current access, without prompting.
  Future<MicAccess> access();

  Future<MicAccess> request();

  /// False when recording could not start.
  Future<bool> start();

  /// Path of the finished recording, or null when there is none.
  Future<String?> stop();

  /// Deletes a recording. Throws when the file cannot be deleted.
  Future<void> discard(String path);

  /// Throws when system settings cannot be opened.
  Future<void> openSettings();
}

/// Scores a recording. Failures come back as an error-phase outcome.
abstract class JourneyScorer {
  Future<LensScoreOutcome> score({
    required String audioPath,
    required String expectedText,
    required String language,
  });
}

class JustAudioJourneyAudio implements JourneyAudio {
  static const double slowSpeed = 0.7;
  static const Duration loadTimeout = Duration(seconds: 10);
  static const Duration _endGrace = Duration(seconds: 5);
  static const Duration _unknownLengthLimit = Duration(minutes: 2);

  AudioPlayer? _player;
  Completer<bool>? _active;

  @override
  Future<bool> play(String assetOrUrl, {bool slow = false}) async {
    final source = assetOrUrl.trim();
    if (source.isEmpty) return false;
    final active = Completer<bool>();
    final previous = _active;
    _active = active;
    _finish(previous, false);

    StreamSubscription<PlayerState>? states;
    StreamSubscription<PlayerException>? errors;
    try {
      final player = _player ??= AudioPlayer();
      if (player.playing) await player.pause();
      final length = await _load(player, source).timeout(loadTimeout);
      if (active.isCompleted) return false;
      final speed = slow ? slowSpeed : 1.0;
      await player.setSpeed(speed);
      if (active.isCompleted) return false;

      errors = player.errorStream.listen((error) {
        logger.warn('audio playback error', tag: _logTag, error: error);
        _finish(active, false);
      });
      // play() sets `playing` before its first await, and its future can
      // stay pending when the audio session is refused, so watch state.
      unawaited(_start(player, active));
      states = player.playerStateStream.listen((_) {
        // The stream can replay an older state, so read the live values.
        if (player.processingState == ProcessingState.completed) {
          _finish(active, true);
        } else if (!player.playing) {
          _finish(active, false);
        }
      });
      final limit = length == null
          ? _unknownLengthLimit
          : length * (1 / speed) + _endGrace;
      return await active.future.timeout(limit, onTimeout: () => false);
    } catch (error) {
      logger.warn('audio unavailable', tag: _logTag, error: error);
      return false;
    } finally {
      _finish(active, false);
      await states?.cancel();
      await errors?.cancel();
      if (identical(_active, active)) {
        _active = null;
        await _halt();
      }
    }
  }

  @override
  Future<void> stop() async {
    final active = _active;
    _active = null;
    _finish(active, false);
    await _halt();
  }

  /// Releases the player.
  Future<void> dispose() async {
    await stop();
    final player = _player;
    _player = null;
    await player?.dispose();
  }

  Future<Duration?> _load(AudioPlayer player, String source) {
    final uri = Uri.tryParse(source);
    final scheme = uri?.scheme ?? '';
    if (scheme == 'http' || scheme == 'https' || scheme == 'blob') {
      return player.setUrl(source);
    }
    if (!kIsWeb && scheme == 'file') {
      return player.setFilePath(uri!.toFilePath());
    }
    if (!kIsWeb && p.isAbsolute(source)) return player.setFilePath(source);
    return player.setAsset(source);
  }

  Future<void> _start(AudioPlayer player, Completer<bool> active) async {
    try {
      await player.play();
    } catch (error) {
      logger.warn('audio play failed', tag: _logTag, error: error);
      _finish(active, false);
    }
  }

  Future<void> _halt() async {
    try {
      await _player?.stop();
    } catch (error) {
      logger.warn('audio stop failed', tag: _logTag, error: error);
      final broken = _player;
      _player = null;
      unawaited(broken?.dispose());
    }
  }

  static void _finish(Completer<bool>? active, bool done) {
    if (active != null && !active.isCompleted) active.complete(done);
  }
}

/// Recorder backed by the `record` plugin. Unavailable on web and desktop.
class DeviceJourneyRecorder implements JourneyRecorder {
  static const String _prefix = 'journey_voice_';

  /// The scorer uploads the file as WAV.
  static const RecordConfig _config = RecordConfig(
    encoder: AudioEncoder.wav,
    numChannels: 1,
  );

  AudioRecorder? _recorder;
  String? _recordingPath;
  bool _starting = false;
  bool _granted = false;

  static bool get _isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  AudioRecorder get _device => _recorder ??= AudioRecorder();

  @override
  Future<MicAccess> access() async {
    if (!_isSupported) return MicAccess.unavailable;
    try {
      // ios/Podfile leaves the permission_handler microphone macro off, so
      // on iOS only a grant seen in this session is known.
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        return _granted ? MicAccess.granted : MicAccess.denied;
      }
      final status = await Permission.microphone.status;
      if (status.isRestricted) return MicAccess.unavailable;
      return status.isGranted ? MicAccess.granted : MicAccess.denied;
    } catch (error) {
      logger.warn('mic status failed', tag: _logTag, error: error);
      return MicAccess.unavailable;
    }
  }

  @override
  Future<MicAccess> request() async {
    if (!_isSupported) return MicAccess.unavailable;
    try {
      _granted = await _device.hasPermission();
      return _granted ? MicAccess.granted : MicAccess.denied;
    } catch (error) {
      logger.warn('mic request failed', tag: _logTag, error: error);
      return MicAccess.unavailable;
    }
  }

  @override
  Future<bool> start() async {
    if (!_isSupported || _starting) return false;
    if (_recordingPath != null) return true;
    _starting = true;
    try {
      if (await request() != MicAccess.granted) return false;
      final directory = await getTemporaryDirectory();
      final path = p.join(
        directory.path,
        '$_prefix${DateTime.now().microsecondsSinceEpoch}.wav',
      );
      await _device.start(_config, path: path);
      _recordingPath = path;
      return true;
    } catch (error) {
      logger.warn('recording did not start', tag: _logTag, error: error);
      return false;
    } finally {
      _starting = false;
    }
  }

  @override
  Future<String?> stop() async {
    final path = _recordingPath;
    if (path == null) return null;
    _recordingPath = null;
    try {
      return await _device.stop() ?? path;
    } catch (error) {
      logger.warn('recording did not stop', tag: _logTag, error: error);
      return null;
    }
  }

  @override
  Future<void> discard(String path) async {
    if (kIsWeb || path.isEmpty) return;
    final file = File(path);
    // Only files this recorder creates may be deleted.
    if (!p.basename(file.path).startsWith(_prefix)) {
      throw ArgumentError.value(path, 'path');
    }
    if (await file.exists()) await file.delete();
  }

  @override
  Future<void> openSettings() async {
    if (!_isSupported || !await openAppSettings()) {
      throw StateError('settings_unavailable');
    }
  }

  /// Cancels any running recording and releases the microphone.
  Future<void> dispose() async {
    final recorder = _recorder;
    final path = _recordingPath;
    _recorder = null;
    _recordingPath = null;
    if (recorder == null) return;
    await recorder.dispose();
    if (path != null) await discard(path);
  }
}

/// Scorer over [LensScoringClient].
class LensJourneyScorer implements JourneyScorer {
  const LensJourneyScorer(
    this._post, {
    this.scoring = const LensScoringClient(),
    this.timeout = const Duration(seconds: 8),
  });

  final LensScorePost _post;
  final LensScoringClient scoring;
  final Duration timeout;

  @override
  Future<LensScoreOutcome> score({
    required String audioPath,
    required String expectedText,
    required String language,
  }) async {
    if (kIsWeb || audioPath.isEmpty || expectedText.trim().isEmpty) {
      return const LensScoreOutcome(phase: ToneOverlayStatus.error);
    }
    return scoring
        .scoreUtterance(
          post: _post,
          audioPath: audioPath,
          expectedText: expectedText,
          language: language,
        )
        .timeout(
          timeout,
          onTimeout: () => const LensScoreOutcome(
            phase: ToneOverlayStatus.error,
            retryable: true,
          ),
        );
  }
}

final journeyAudioProvider = Provider<JourneyAudio>((ref) {
  final audio = JustAudioJourneyAudio();
  ref.onDispose(audio.dispose);
  return audio;
});

final journeyRecorderProvider = Provider<JourneyRecorder>((ref) {
  final recorder = DeviceJourneyRecorder();
  ref.onDispose(recorder.dispose);
  return recorder;
});

final journeyScorerProvider = Provider<JourneyScorer>(
  (ref) => LensJourneyScorer(
    (path, data) => ref
        .read(client)
        .post<dynamic>(path, data: data, options: journeyStatusOptions()),
  ),
);
