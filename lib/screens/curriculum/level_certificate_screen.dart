import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Device progress note. This screen does not issue a verified credential.
class LevelCertificateScreen extends StatefulWidget {
  const LevelCertificateScreen({
    super.key,
    required this.language,
    required this.level,
    required this.lessonsCompleted,
  });

  final String language;
  final String level;
  final int lessonsCompleted;

  static const Key emptyKey = ValueKey<String>('level-certificate-empty');
  static const Key contentKey = ValueKey<String>('level-certificate-content');
  static const Key errorKey = ValueKey<String>('level-certificate-error');

  @override
  State<LevelCertificateScreen> createState() => _LevelCertificateScreenState();
}

class _LevelCertificateScreenState extends State<LevelCertificateScreen> {
  bool _sharing = false;
  String? _shareError;

  String get _body =>
      '''
LingAfriq progress note

Language: ${widget.language}
Level: ${widget.level}
Lessons marked complete on this device: ${widget.lessonsCompleted}

This note records local lesson completion only. It is not a verified can-do credential, and it does not prove native-speaker review.
''';

  Future<void> _share() async {
    setState(() {
      _sharing = true;
      _shareError = null;
    });
    try {
      await Share.share(_body, subject: 'LingAfriq ${widget.level} progress note');
      if (!mounted) return;
      setState(() => _sharing = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sharing = false;
        _shareError = 'The progress note could not be shared. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final int completed = widget.lessonsCompleted;
    return Scaffold(
      appBar: AppBar(title: const Text('Level progress')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: completed <= 0
            ? _empty(context)
            : _shareError != null
                ? _error(context)
                : _content(context),
      ),
    );
  }

  Widget _empty(BuildContext context) {
    return Column(
      key: LevelCertificateScreen.emptyKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.workspace_premium_outlined, size: 72),
        const SizedBox(height: 16),
        Text(
          'No progress note yet',
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        const Text(
          'This device has no completed lessons for this level. A note appears only after a lesson is marked complete.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _error(BuildContext context) {
    return Column(
      key: LevelCertificateScreen.errorKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _shareError!,
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const Spacer(),
        FilledButton(
          onPressed: _sharing ? null : _share,
          child: const Text('Try again'),
        ),
      ],
    );
  }

  Widget _content(BuildContext context) {
    return Column(
      key: LevelCertificateScreen.contentKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.workspace_premium,
          size: 72,
          color: ModernGriotColors.primary,
        ),
        const SizedBox(height: 16),
        Text(
          '${widget.language} — ${widget.level}',
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(_body, style: Theme.of(context).textTheme.bodyMedium),
        const Spacer(),
        FilledButton.icon(
          onPressed: _sharing ? null : _share,
          icon: const Icon(Icons.share_outlined),
          label: Text(_sharing ? 'Sharing…' : 'Share progress note'),
        ),
      ],
    );
  }
}
