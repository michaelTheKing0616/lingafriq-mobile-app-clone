import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/design/tokens.g.dart';
import '../../models/game/phrase_card_model.dart';
import '../../models/game/game_session_model.dart';
import '../../providers/game_provider.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';
import '../../widgets/game/game_widgets.dart';
import 'base_game_screen.dart';
import '../../games/echo_karaoke/echo_karaoke_screen.dart';

/// Pronunciation Karaoke — legacy shelf route → Echo Karaoke (P8-929 / ADR-036).

/// Pronunciation Karaoke — follow along with advancing words and hold
/// the mic button to speak each phrase in practice mode.
///
/// Words auto-advance on a 1.5-second timer. The active word is enlarged
/// and highlighted; completed words dim and upcoming words fade.
class PronunciationKaraokeGame extends BaseGameScreen {
  const PronunciationKaraokeGame({
    super.key,
    required super.language,
    super.level,
    super.onBack,
  });

  @override
  GameType getGameType() => GameType.pronunciationKaraoke;

  @override
  ConsumerState<PronunciationKaraokeGame> createState() =>
      _PronunciationKaraokeGameState();
}

class _PronunciationKaraokeGameState
    extends BaseGameScreenState<PronunciationKaraokeGame> {
  @override
  Widget build(BuildContext context) {
    return EchoKaraokeScreen(
      language: widget.language,
      level: widget.level,
      sessionResolver: waitForGameSession,
      onBack: widget.onBack ?? () => Navigator.of(context).pop(),
    );
  }

  final List<PhraseCard> _cards = [];
  int _currentPhraseIndex = 0;
  List<String> _words = [];
  int _currentWordIndex = -1;
  bool _isRecording = false;
  bool _karaokeStarted = false;
  bool _practiceComplete = false;
  int _waveformTick = 0;
  Timer? _wordTimer;
  Timer? _waveformTimer;
  List<double> _waveformAmplitudes = List.filled(24, 0.08);
  final ScrollController _lyricScroll = ScrollController();

  @override
  int getCardCount() => 3;

  @override
  Future<void> onGameInitialized() async {
    final gameProv = ref.read(gameProvider.notifier);
    _cards.addAll(gameProv.availableCards);
    if (_cards.isEmpty) {
      setError('No phrases available for Pronunciation Karaoke.');
      return;
    }
    _loadPhrase();
  }

  void _loadPhrase() {
    if (_currentPhraseIndex >= _cards.length) {
      setState(() => _practiceComplete = true);
      return;
    }

    final card = _cards[_currentPhraseIndex];
    final words = card.text
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();

    setState(() {
      _words = words;
      _currentWordIndex = -1;
      _karaokeStarted = false;
    });
  }

  void _startKaraoke() {
    if (_karaokeStarted) return;
    HapticFeedback.mediumImpact();

    setState(() {
      _karaokeStarted = true;
      _currentWordIndex = 0;
    });

    _wordTimer = Timer.periodic(const Duration(milliseconds: 1500), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }

      setState(() {
        _currentWordIndex++;
      });

      _scrollToCurrentWord();

      if (_currentWordIndex >= _words.length) {
        t.cancel();
        _onPhraseComplete();
      }
    });
  }

  void _scrollToCurrentWord() {
    if (!_lyricScroll.hasClients) return;
    final target = _currentWordIndex * 90.0;
    _lyricScroll.animateTo(
      target.clamp(0.0, _lyricScroll.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> _onPhraseComplete() async {
    _wordTimer?.cancel();
    _stopWaveform();
    setState(() => _isRecording = false);

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    _currentPhraseIndex++;
    _loadPhrase();
  }

  void _startRecording() {
    HapticFeedback.lightImpact();
    setState(() => _isRecording = true);
    _waveformTimer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      if (!mounted || !_isRecording) return;
      setState(() {
        _waveformTick++;
        _waveformAmplitudes = List.generate(24, (i) {
          final phase = ((_waveformTick + i) % 12) / 12.0;
          return 0.2 + phase * 0.6;
        });
      });
    });

    if (!_karaokeStarted) _startKaraoke();
  }

  void _stopRecording() {
    setState(() => _isRecording = false);
    _stopWaveform();
  }

  void _stopWaveform() {
    _waveformTimer?.cancel();
    _waveformTimer = null;
    if (mounted) {
      setState(() => _waveformAmplitudes = List.filled(24, 0.08));
    }
  }

  @override
  void dispose() {
    _wordTimer?.cancel();
    _waveformTimer?.cancel();
    _lyricScroll.dispose();
    super.dispose();
  }

  @override
  String? get appBarTitle => _cards.isEmpty
      ? null
      : 'Karaoke (${_currentPhraseIndex + 1}/${_cards.length})';

  @override
  Widget buildGameContent(BuildContext context) {
    if (_practiceComplete) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: const Center(child: _PronPracticeBanner()),
      );
    }
    if (_cards.isEmpty || _currentPhraseIndex >= _cards.length) {
      return const Center(child: CircularProgressIndicator());
    }

    final cs = Theme.of(context).colorScheme;
    final phraseProgress = _cards.isEmpty
        ? 0.0
        : (_currentPhraseIndex + (_karaokeStarted ? 1 : 0)) / _cards.length;

    return Column(
      children: [
        GameTopBar(
          onClose: () => (widget.onBack ?? () => Navigator.pop(context))(),
          progress: phraseProgress.clamp(0.0, 1.0),
        ),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: const _PronPracticeBanner(),
        ),

        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
                  if (!_karaokeStarted) ...[
                    Text(
                      'Hold the mic to start',
                      style: ModernGriotTypography.bodyLarge(
                        context: context,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: 12.h),
                  ],

                  if (_karaokeStarted && _currentWordIndex < _words.length)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Text(
                          _words[_currentWordIndex],
                          key: ValueKey('word_$_currentWordIndex'),
                          style: ModernGriotTypography.displayMedium(
                            context: context,
                            color: cs.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                  SizedBox(height: 16.h),

                  SizedBox(
                    height: 48.h,
                    child: ListView.builder(
                      controller: _lyricScroll,
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      itemCount: _words.length,
                      itemBuilder: (context, i) {
                        final isActive = i == _currentWordIndex;
                        final isDone = i < _currentWordIndex;
                        final isUpcoming = i > _currentWordIndex;

                        Color textColor = cs.onSurface;
                        double fontSize = 16.sp;
                        FontWeight weight = FontWeight.w500;

                        if (isActive) {
                          textColor = cs.primary;
                          fontSize = 20.sp;
                          weight = FontWeight.w800;
                        } else if (isDone) {
                          textColor = cs.onSurfaceVariant.withAlpha(100);
                        } else if (isUpcoming) {
                          textColor = cs.onSurfaceVariant.withAlpha(150);
                        }

                        return Padding(
                          padding: EdgeInsets.only(right: 16.w),
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: TextStyle(
                                fontSize: fontSize,
                                fontWeight: weight,
                                color: textColor,
                              ),
                              child: Text(_words[i]),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  SizedBox(height: 12.h),

                  if (_currentPhraseIndex + 1 < _cards.length)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: GriotGlassPanel(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 10.h,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.queue_music_rounded,
                              size: 16.sp,
                              color: cs.onSurfaceVariant,
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                'Next: ${_cards[_currentPhraseIndex + 1].text}',
                                style: ModernGriotTypography.bodySmall(
                                  context: context,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ],
          ),
        ),

        Container(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
          child: Column(
            children: [
              GriotWaveformVisualizer(
                amplitudes: _waveformAmplitudes,
                animate: _isRecording,
                height: 40,
                barWidth: 3,
                gap: 2,
              ),
              SizedBox(height: 16.h),
              GestureDetector(
                onTapDown: (_) => _startRecording(),
                onTapUp: (_) => _stopRecording(),
                onTapCancel: _stopRecording,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: _isRecording ? 88.r : 76.r,
                  height: _isRecording ? 88.r : 76.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: _isRecording
                        ? const LinearGradient(
                            colors: [LingAfriqTokens.hexFFE53935, LingAfriqTokens.hexFFFF7043],
                          )
                        : ModernGriotGradients.signatureGradient,
                    boxShadow: _isRecording
                        ? ModernGriotShadows.glow(LingAfriqTokens.hexFFE53935)
                        : ModernGriotShadows.fab,
                  ),
                  child: Icon(
                    _isRecording ? Icons.mic_rounded : Icons.mic_none_rounded,
                    color: Colors.white,
                    size: 36.sp,
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                _isRecording ? 'Recording...' : 'Hold to record',
                style: ModernGriotTypography.labelMedium(
                  context: context,
                  color: _isRecording
                      ? ModernGriotColors.error
                      : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PronPracticeBanner extends StatelessWidget {
  const _PronPracticeBanner();

  static const _copy = <String, String>{
    'pron.practice_mode': 'Practice mode',
    'pron.scoring_soon': 'No score is shown for this practice.',
  };

  @override
  Widget build(BuildContext context) {
    final practiceMode = _copy['pron.practice_mode']!;
    final scoringSoon = _copy['pron.scoring_soon']!;
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      excludeSemantics: true,
      label: '$practiceMode. $scoringSoon',
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: cs.secondaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              practiceMode,
              style: ModernGriotTypography.labelLarge(
                context: context,
                color: cs.onSecondaryContainer,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            Text(
              scoringSoon,
              style: ModernGriotTypography.bodySmall(
                context: context,
                color: cs.onSecondaryContainer,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
