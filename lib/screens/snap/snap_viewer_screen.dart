import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/snap_provider.dart';
import 'package:lingafriq/screens/snap/ui/snap_theme.dart';

class SnapViewerScreen extends ConsumerStatefulWidget {
  const SnapViewerScreen({super.key, this.snapId, this.storyId});

  final String? snapId;
  final String? storyId;

  @override
  ConsumerState<SnapViewerScreen> createState() => _SnapViewerScreenState();
}

class _SnapViewerScreenState extends ConsumerState<SnapViewerScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress;
  final TextEditingController _reply = TextEditingController();
  bool _sendingReply = false;
  bool _liking = false;
  String? _actionMessage;
  String? _pendingReplyText;
  bool _actionFailed = false;
  String? _failedAction;
  bool? _liked;
  int? _likeCount;

  bool get _isStory =>
      widget.storyId != null && widget.storyId!.trim().isNotEmpty;

  String? get _snapId {
    final String? id = widget.snapId?.trim();
    if (id == null || id.isEmpty) return null;
    return id;
  }

  String? get _storyId {
    final String? id = widget.storyId?.trim();
    if (id == null || id.isEmpty) return null;
    return id;
  }

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recordOpen();
    });
  }

  @override
  void dispose() {
    _progress.dispose();
    _reply.dispose();
    super.dispose();
  }

  Future<void> _recordOpen() async {
    final String? storyId = _storyId;
    if (storyId != null) {
      await ref.read(snapProvider.notifier).viewStory(storyId);
      return;
    }
    final String? snapId = _snapId;
    if (snapId != null) {
      await ref.read(snapProvider.notifier).openMessage(snapId);
    }
  }

  Future<void> _toggleLike() async {
    if (_liking) return;
    final SnapNotifier notifier = ref.read(snapProvider.notifier);
    setState(() {
      _liking = true;
      if (_failedAction != 'reply') {
        _actionFailed = false;
        _failedAction = null;
        _actionMessage = null;
      }
    });

    SnapLikeResult? result;
    if (_isStory && _storyId != null) {
      result = await notifier.likeStory(_storyId!);
    } else if (_snapId != null) {
      result = await notifier.likeMessage(_snapId!);
    }
    if (!mounted) return;
    setState(() {
      _liking = false;
      if (result != null) {
        _liked = result.liked;
        _likeCount = result.likeCount;
        if (_failedAction != 'reply') {
          _actionFailed = false;
          _failedAction = null;
          _actionMessage = null;
        }
      } else {
        _actionFailed = true;
        _failedAction = 'like';
        _actionMessage = 'Could not update this like.';
      }
    });
  }

  Future<void> _sendReply({String? retryText}) async {
    final String text = (retryText ?? _reply.text).trim();
    if (text.isEmpty || _sendingReply) return;

    setState(() {
      _sendingReply = true;
      _pendingReplyText = text;
      _actionFailed = false;
      _failedAction = null;
      _actionMessage = null;
    });

    final SnapNotifier notifier = ref.read(snapProvider.notifier);
    bool ok = false;
    if (_isStory && _storyId != null) {
      ok = await notifier.replyToStory(
        storyId: _storyId!,
        text: text,
      );
    } else if (_snapId != null) {
      ok = await notifier.replyToMessage(
        messageId: _snapId!,
        text: text,
      );
    }
    if (!mounted) return;
    setState(() {
      _sendingReply = false;
      if (ok) {
        _reply.clear();
        _pendingReplyText = null;
        _actionMessage = 'Reply sent.';
        _actionFailed = false;
        _failedAction = null;
      } else {
        _actionFailed = true;
        _failedAction = 'reply';
        _actionMessage = _isStory
            ? 'Could not send story reply.'
            : 'Could not send snap reply.';
      }
    });
  }

  Future<void> _retryFailedAction() async {
    if (_failedAction == 'like') {
      await _toggleLike();
      return;
    }
    final String? pending = _pendingReplyText;
    if (pending == null || pending.isEmpty) {
      setState(() {
        _actionFailed = false;
        _failedAction = null;
        _actionMessage = null;
      });
      return;
    }
    await _sendReply(retryText: pending);
  }

  Future<void> _runMoreAction(String action) async {
    final SnapNotifier notifier = ref.read(snapProvider.notifier);
    if (action == 'close') {
      if (mounted) Navigator.pop(context);
      return;
    }
    if (action == 'replay') {
      final String? snapId = _snapId;
      if (snapId == null) return;
      final bool ok = await notifier.replayMessage(snapId);
      if (!mounted) return;
      setState(() {
        _actionMessage = ok ? 'Snap replay requested.' : 'Could not replay this snap.';
      });
      return;
    }
    if (action == 'delete') {
      bool ok = false;
      if (_isStory) {
        ok = await notifier.deleteStory(_storyId!);
      } else if (_snapId != null) {
        ok = await notifier.deleteMessage(_snapId!);
      }
      if (!mounted) return;
      if (ok) {
        Navigator.pop(context);
        return;
      }
      setState(() {
        _actionMessage = _isStory
            ? 'Could not delete this story.'
            : 'Could not delete this snap.';
      });
    }
  }

  void _openMoreSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!_isStory && _snapId != null)
                ListTile(
                  title: const Text('Replay snap'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _runMoreAction('replay');
                  },
                ),
              ListTile(
                title: Text(_isStory ? 'Delete story' : 'Delete snap'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _runMoreAction('delete');
                },
              ),
              ListTile(
                title: const Text('Close snap'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _runMoreAction('close');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.snapId ?? widget.storyId ?? 'unknown';
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black,
                      SnapUi.accent().withValues(alpha: 0.35),
                      Colors.black,
                    ],
                  ),
                ),
                child: Center(
                  child: Text(
                    target,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              right: 8,
              child: AnimatedBuilder(
                animation: _progress,
                builder: (_, __) => LinearProgressIndicator(
                  value: _progress.value,
                  backgroundColor: Colors.white24,
                  color: Colors.white,
                  minHeight: 3,
                ),
              ),
            ),
            Positioned(
              top: 16,
              left: 8,
              right: 8,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'More',
                    onPressed: _openMoreSheet,
                    icon: const Icon(Icons.more_horiz, color: Colors.white),
                  ),
                ],
              ),
            ),
            if (_actionMessage != null)
              Positioned(
                left: 12,
                right: 12,
                bottom: 88,
                child: Material(
                  color: Colors.black.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _actionMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                        if (_actionFailed)
                          TextButton(
                            onPressed: (_sendingReply || _liking)
                                ? null
                                : _retryFailedAction,
                            child: const Text('Retry'),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                color: Colors.black.withValues(alpha: 0.35),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _reply,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Reply...',
                          hintStyle: const TextStyle(color: Colors.white60),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: const BorderSide(color: Colors.white38),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: const BorderSide(color: Colors.white38),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                    if (_likeCount != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Text(
                          '${_likeCount!}',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    IconButton(
                      tooltip: 'Like',
                      onPressed: _liking ? null : _toggleLike,
                      icon: Icon(
                        _liked == true
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Send reply',
                      onPressed: _sendingReply ? null : () => _sendReply(),
                      icon: const Icon(Icons.send_rounded, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
