import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../design/brand_fill.dart';
import '../../providers/dio_provider.dart' as dp;
import '../../services/ai/polie_voice_input_service.dart';
import '../../services/realtime_voice_turn_client.dart';

enum VoiceChatPhase { idle, listening, thinking, speaking, ended }

enum VoiceChatInputMode { handsFree, pushToTalk, text }

class VoiceChatLine {
  VoiceChatLine({required this.fromLearner, required this.text, this.partial = false});
  final bool fromLearner;
  String text;
  bool partial;
}

/// Test seam: microphone input with live partial transcripts.
abstract class VoiceChatMic {
  Stream<PolieVoiceTranscript> get transcripts;
  Future<bool> initialize();
  Future<void> start({required String language});
  Future<void> stop();

  /// Records audio for server STT while listening. Optional.
  Future<void> startRecording({required String language}) => start(language: language);

  /// Returns the recorded WAV bytes, or null when nothing was recorded.
  /// Implementations must delete any temporary recording.
  Future<Uint8List?> stopRecording() async {
    await stop();
    return null;
  }
}

class _PolieMic implements VoiceChatMic {
  final PolieVoiceInputService _svc = PolieVoiceInputService();
  @override
  Stream<PolieVoiceTranscript> get transcripts => _svc.transcripts;
  @override
  Future<bool> initialize() => _svc.initialize();
  @override
  Future<void> start({required String language}) =>
      _svc.start(language: language, pauseFor: const Duration(milliseconds: 1200));
  @override
  Future<void> stop() => _svc.stop();
  bool _recording = false;

  @override
  Future<void> startRecording({required String language}) async {
    try {
      await _svc.startHold(language: language);
      _recording = true;
    } catch (_) {
      _recording = false;
      await _svc.start(language: language);
    }
  }

  @override
  Future<Uint8List?> stopRecording() async {
    if (!_recording) {
      await _svc.stop();
      return null;
    }
    _recording = false;
    try {
      return await _svc.stopHold();
    } catch (_) {
      return null;
    }
  }
}

/// Test seam: plays one synthesized sentence and completes when it ends.
abstract class VoiceChatPlayer {
  Future<void> play(List<int> bytes);
  Future<void> stop();
}

class _AudioPlayersPlayer implements VoiceChatPlayer {
  final AudioPlayer _player = AudioPlayer();
  @override
  Future<void> play(List<int> bytes) async {
    final done = _player.onPlayerComplete.first;
    await _player.play(BytesSource(Uint8List.fromList(bytes)));
    await done.timeout(const Duration(seconds: 30), onTimeout: () {});
  }

  @override
  Future<void> stop() => _player.stop();
}

const Color _ink = Color(0xFF1F1B1A);
const Color _muted = Color(0xFF5F5754);
const Color _line = Color(0xFFE6E0DC);

/// LB-6: live voice conversation with LingAI or a historical persona.
/// Open-ended: turns continue until the learner ends the chat.
class RealtimeVoiceChatScreen extends ConsumerStatefulWidget {
  const RealtimeVoiceChatScreen({
    super.key,
    required this.language,
    this.partner = 'tutor',
    this.personaName,
    this.learnerLanguage = 'English',
    this.replyLanguage = 'mix',
    this.personaId,
    this.requestContext,
    this.mic,
    this.player,
    this.turnClient,
  });

  final String language;
  final String partner;
  final String? personaName;
  final String learnerLanguage;
  final String replyLanguage;
  final String? personaId;

  /// Same learner context the persona text chat sends (target language, level, reply prefs).
  final Map<String, dynamic>? requestContext;
  final VoiceChatMic? mic;
  final VoiceChatPlayer? player;
  final RealtimeVoiceTurnClient? turnClient;

  @override
  ConsumerState<RealtimeVoiceChatScreen> createState() => _RealtimeVoiceChatScreenState();
}

class _RealtimeVoiceChatScreenState extends ConsumerState<RealtimeVoiceChatScreen> {
  late final VoiceChatMic _mic = widget.mic ?? _PolieMic();
  late final VoiceChatPlayer _player = widget.player ?? _AudioPlayersPlayer();
  RealtimeVoiceTurnClient? _client;
  StreamSubscription<PolieVoiceTranscript>? _micSub;

  final List<VoiceChatLine> _lines = [];
  final TextEditingController _text = TextEditingController();
  final ScrollController _scroll = ScrollController();

  VoiceChatPhase _phase = VoiceChatPhase.idle;
  VoiceChatInputMode _input = VoiceChatInputMode.handsFree;
  late String _replyLanguage = widget.replyLanguage;
  String _sessionId = '';
  String? _turnId;
  String _notice = '';
  String _currentReply = '';
  int _spokenChars = 0;
  int _turnSeq = 0;
  bool _pttHeld = false;
  final List<List<int>> _audioQueue = [];
  bool _playing = false;
  bool _replyDone = false;

  String get _title => widget.partner == 'persona' && widget.personaName != null
      ? 'Voice chat with ${widget.personaName}'
      : 'Voice chat with LingAI';

  @override
  void initState() {
    super.initState();
    _micSub = _mic.transcripts.listen(_onMic);
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  RealtimeVoiceTurnClient get turns =>
      _client ??= widget.turnClient ?? RealtimeVoiceTurnClient(ref.read(dp.client));

  Future<void> _boot() async {
    _sessionId = await turns.startSession(language: widget.language);
    final ok = await _mic.initialize().catchError((_) => false);
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _input = VoiceChatInputMode.text;
        _notice = 'Microphone or speech recognition is unavailable. You can type instead.';
      });
      return;
    }
    await _listen();
  }

  Future<void> _listen() async {
    if (!mounted || _phase == VoiceChatPhase.ended || _input == VoiceChatInputMode.text) return;
    setState(() => _phase = VoiceChatPhase.listening);
    try {
      await _mic.startRecording(language: widget.language);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _input = VoiceChatInputMode.text;
        _phase = VoiceChatPhase.idle;
        _notice = 'Speech recognition is unavailable. You can type instead.';
      });
    }
  }

  void _onMic(PolieVoiceTranscript t) {
    if (!mounted || t.text.isEmpty) return;
    // Barge-in: the learner starts talking while the partner is speaking.
    if (_phase == VoiceChatPhase.speaking || _phase == VoiceChatPhase.thinking) {
      unawaited(_bargeIn());
    }
    if (_phase != VoiceChatPhase.listening && _phase != VoiceChatPhase.speaking) return;
    setState(() {
      _setPartial(t.text);
    });
    if (t.isFinal && _input == VoiceChatInputMode.handsFree) {
      unawaited(_sendTurn(t.text, capture: 'vad'));
    }
  }

  void _setPartial(String text) {
    if (_lines.isNotEmpty && _lines.last.fromLearner && _lines.last.partial) {
      _lines.last.text = text;
    } else {
      _lines.add(VoiceChatLine(fromLearner: true, text: text, partial: true));
    }
  }

  Future<void> _bargeIn() async {
    final id = _turnId;
    _audioQueue.clear();
    await _player.stop();
    final spoken = _currentReply.substring(0, _spokenChars.clamp(0, _currentReply.length)).trim();
    if (id != null) unawaited(turns.cancelTurn(turnId: id, spokenChars: _spokenChars));
    if (!mounted) return;
    setState(() {
      for (final l in _lines.reversed) {
        if (!l.fromLearner) {
          l.text = spoken.isEmpty ? '(interrupted)' : spoken;
          break;
        }
      }
      _phase = VoiceChatPhase.listening;
      _notice = '';
    });
  }

  Future<void> _sendTurn(String transcript, {required String capture}) async {
    final text = transcript.trim();
    if (text.isEmpty || _phase == VoiceChatPhase.ended) return;
    Uint8List? audio;
    if (capture != 'text') {
      audio = await _mic.stopRecording();
    } else {
      await _mic.stop();
    }
    final turnId = 'turn-${++_turnSeq}-${DateTime.now().millisecondsSinceEpoch}';
    _turnId = turnId;
    _currentReply = '';
    _spokenChars = 0;
    _replyDone = false;
    _audioQueue.clear();
    setState(() {
      if (_lines.isNotEmpty && _lines.last.fromLearner && _lines.last.partial) {
        _lines.last
          ..text = text
          ..partial = false;
      } else {
        _lines.add(VoiceChatLine(fromLearner: true, text: text));
      }
      _phase = VoiceChatPhase.thinking;
    });
    final history = _lines
        .where((l) => !l.partial)
        .map((l) => {'role': l.fromLearner ? 'user' : 'assistant', 'text': l.text})
        .toList();
    if (history.isNotEmpty) history.removeLast();

    var failed = false;
    await for (final e in turns.runTurn({
      'turnId': turnId,
      'sessionId': _sessionId.isEmpty ? 'local' : _sessionId,
      'language': widget.language,
      'learnerLanguage': widget.learnerLanguage,
      'replyLanguage': _replyLanguage,
      'partner': widget.partner,
      if (widget.personaName != null) 'personaName': widget.personaName,
      'transcript': text,
      if (audio != null && audio.isNotEmpty) 'audioBase64': base64Encode(audio),
      if (widget.personaId != null) 'personaId': widget.personaId,
      if (widget.requestContext != null)
        'requestContext': {...widget.requestContext!, 'replyLanguage': _replyLanguage},
      'capture': capture,
      'history': history.length > 12 ? history.sublist(history.length - 12) : history,
    })) {
      if (!mounted || _turnId != turnId) return;
      switch (e.type) {
        case 'transcript.partial':
          break;
        case 'reply.sentence':
          final s = (e.data['text'] ?? '').toString();
          setState(() {
            if (_currentReply.isEmpty) {
              _lines.add(VoiceChatLine(fromLearner: false, text: s));
              _currentReply = s;
            } else {
              _currentReply = '$_currentReply $s';
              for (final l in _lines.reversed) {
                if (!l.fromLearner) {
                  l.text = _currentReply;
                  break;
                }
              }
            }
            _phase = VoiceChatPhase.speaking;
          });
          break;
        case 'tts.audio':
          final b64 = e.data['audioBase64'];
          if (b64 is String && b64.isNotEmpty) {
            _audioQueue.add(base64Decode(b64));
            unawaited(_drainAudio(turnId));
          }
          break;
        case 'tts.unavailable':
          setState(() => _notice = 'Audio is unavailable for this language, so replies are shown as captions.');
          break;
        case 'turn.interrupted':
          return;
        case 'turn.error':
          failed = true;
          final fb = (e.data['fallback'] ?? 'text').toString();
          setState(() {
            _notice = (e.data['message'] ??
                    (fb == 'wait'
                        ? 'Please wait for the current reply to finish.'
                        : 'Voice chat hit a problem. You can type your message instead.'))
                .toString();
            if (fb == 'text') _input = VoiceChatInputMode.text;
            _phase = VoiceChatPhase.idle;
          });
          break;
        case 'turn.complete':
          _replyDone = true;
          break;
      }
      _scrollDown();
    }
    if (!mounted || _turnId != turnId || failed) return;
    _replyDone = true;
    if (!_playing && _audioQueue.isEmpty) await _afterReply();
  }

  Future<void> _drainAudio(String turnId) async {
    if (_playing) return;
    _playing = true;
    while (_audioQueue.isNotEmpty && mounted && _turnId == turnId) {
      final bytes = _audioQueue.removeAt(0);
      try {
        await _player.play(bytes);
      } catch (_) {}
      // Track spoken progress at sentence granularity for barge-in history.
      final idx = _currentReply.indexOf(RegExp(r'[.!?]'), _spokenChars);
      _spokenChars = idx >= 0 ? idx + 1 : _currentReply.length;
      unawaited(turns.reportProgress(turnId: turnId, spokenChars: _spokenChars));
    }
    _playing = false;
    if (mounted && _turnId == turnId && _replyDone) await _afterReply();
  }

  Future<void> _afterReply() async {
    if (!mounted || _phase == VoiceChatPhase.ended) return;
    if (_input == VoiceChatInputMode.handsFree) {
      await _listen();
    } else {
      setState(() => _phase = VoiceChatPhase.idle);
    }
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<void> _end() async {
    await _mic.stop();
    await _player.stop();
    turns.abortActive();
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  void dispose() {
    _micSub?.cancel();
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String get _status {
    switch (_phase) {
      case VoiceChatPhase.listening:
        return _input == VoiceChatInputMode.pushToTalk ? 'Hold the button and speak' : 'Listening…';
      case VoiceChatPhase.thinking:
        return 'Thinking…';
      case VoiceChatPhase.speaking:
        return 'Speaking. Start talking to interrupt.';
      case VoiceChatPhase.idle:
        return 'Ready';
      case VoiceChatPhase.ended:
        return 'Chat ended';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        elevation: 0,
        title: Text(_title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        actions: [TextButton(onPressed: _end, child: const Text('End', style: TextStyle(color: LingBrandFill.fill)))],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (widget.partner == 'persona')
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Text(
                  'This is an AI recreation based on sources.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
              ),
            _replyLanguageBar(),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                itemCount: _lines.length,
                itemBuilder: (_, i) => _bubble(_lines[i]),
              ),
            ),
            if (_notice.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(children: [
                  const Icon(Icons.info_outline, size: 18, color: Color(0xFF8A5A00)),
                  const SizedBox(width: 6),
                  Expanded(child: Text(_notice, style: const TextStyle(color: Color(0xFF8A5A00)))),
                ]),
              ),
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(_status, key: const Key('voice_status'), style: const TextStyle(color: _muted)),
              ),
            ),
            _controls(),
          ],
        ),
      ),
    );
  }

  Widget _replyLanguageBar() {
    Widget chip(String value, String label) {
      final selected = _replyLanguage == value;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          showCheckmark: false,
          selectedColor: const Color(0xFFF6E3E1),
          backgroundColor: Colors.white,
          side: BorderSide(color: selected ? LingBrandFill.fill : _line),
          labelStyle: TextStyle(color: selected ? LingBrandFill.fill : _ink),
          onSelected: (_) => setState(() => _replyLanguage = value),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(children: [
        chip('native', widget.learnerLanguage == 'English' ? 'English' : 'My language'),
        chip('target', widget.language),
        chip('mix', 'Mix'),
      ]),
    );
  }

  Widget _bubble(VoiceChatLine l) {
    return Align(
      alignment: l.fromLearner ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: l.fromLearner ? const Color(0xFFF6E3E1) : const Color(0xFFF7F5F3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _line),
        ),
        child: Text(
          l.text,
          style: TextStyle(
            color: l.partial ? _muted : _ink,
            fontStyle: l.partial ? FontStyle.italic : FontStyle.normal,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _controls() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: _line))),
      child: Column(children: [
        Row(children: [
          _modeButton(VoiceChatInputMode.handsFree, Icons.graphic_eq, 'Hands-free'),
          _modeButton(VoiceChatInputMode.pushToTalk, Icons.mic_none, 'Push to talk'),
          _modeButton(VoiceChatInputMode.text, Icons.keyboard_outlined, 'Type'),
        ]),
        const SizedBox(height: 8),
        if (_input == VoiceChatInputMode.text)
          Row(children: [
            Expanded(
              child: TextField(
                key: const Key('voice_text_field'),
                controller: _text,
                decoration: const InputDecoration(hintText: 'Type your message', border: OutlineInputBorder()),
                onSubmitted: (_) => _sendTyped(),
              ),
            ),
            IconButton(
              tooltip: 'Send',
              icon: const Icon(Icons.send, color: LingBrandFill.fill),
              onPressed: _sendTyped,
            ),
          ])
        else if (_input == VoiceChatInputMode.pushToTalk)
          GestureDetector(
            key: const Key('voice_ptt'),
            onTapDown: (_) async {
              _pttHeld = true;
              if (_phase == VoiceChatPhase.speaking) await _bargeIn();
              await _listen();
            },
            onTapUp: (_) => _releasePtt(),
            onTapCancel: _releasePtt,
            child: Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _pttHeld ? LingBrandFill.fill : Colors.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: LingBrandFill.fill),
              ),
              child: Text('Hold to talk',
                  style: TextStyle(color: _pttHeld ? Colors.white : LingBrandFill.fill, fontWeight: FontWeight.w600)),
            ),
          ),
      ]),
    );
  }

  Future<void> _releasePtt() async {
    if (!_pttHeld) return;
    _pttHeld = false;
    await _mic.stop();
    final partial = _lines.isNotEmpty && _lines.last.fromLearner && _lines.last.partial ? _lines.last.text : '';
    if (partial.isNotEmpty) await _sendTurn(partial, capture: 'ptt');
  }

  void _sendTyped() {
    final t = _text.text;
    _text.clear();
    unawaited(_sendTurn(t, capture: 'text'));
  }

  Widget _modeButton(VoiceChatInputMode m, IconData icon, String label) {
    final selected = _input == m;
    return Expanded(
      child: TextButton.icon(
        onPressed: () async {
          setState(() => _input = m);
          if (m == VoiceChatInputMode.handsFree) {
            await _listen();
          } else {
            await _mic.stop();
            if (_phase == VoiceChatPhase.listening) setState(() => _phase = VoiceChatPhase.idle);
          }
        },
        icon: Icon(icon, size: 18, color: selected ? LingBrandFill.fill : _muted),
        label: Text(label, style: TextStyle(color: selected ? LingBrandFill.fill : _muted, fontSize: 13)),
      ),
    );
  }
}
