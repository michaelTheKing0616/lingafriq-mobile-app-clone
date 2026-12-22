import 'package:flutter/material.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/services/learning/dialect_preference_service.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';

/// Full-screen dialect preference. Saves and reads [DialectPreferenceService].
///
/// Optional route arguments: `{ 'umbrellaLanguage': 'yo' }` (defaults to `yo`).
class DialectPreferenceScreen extends StatefulWidget {
  const DialectPreferenceScreen({super.key});

  static String umbrellaLanguageFromArgs(Object? arguments) {
    if (arguments is Map) {
      final u = arguments['umbrellaLanguage']?.toString().trim();
      if (u != null && u.isNotEmpty) return u.toLowerCase();
    }
    return 'yo';
  }

  @override
  State<DialectPreferenceScreen> createState() => _DialectPreferenceScreenState();
}

class _DialectPreferenceScreenState extends State<DialectPreferenceScreen> {
  final _svc = DialectPreferenceService();
  late final TextEditingController _tagController;
  bool _loading = true;
  bool _saving = false;
  String? _error;
  String? _savedTag;
  String _mode = 'common';
  String _umbrella = 'yo';

  @override
  void initState() {
    super.initState();
    _tagController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _umbrella = DialectPreferenceScreen.umbrellaLanguageFromArgs(
        ModalRoute.of(context)?.settings.arguments,
      );
      _load();
    });
  }

  @override
  void dispose() {
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final pref = await _svc.get(umbrellaLanguage: _umbrella);
      final cached = await _svc.readCachedPreferredTag(_umbrella);
      if (!mounted) return;
      final tag = (pref?['preferredDialectTag'] ?? cached)?.toString().trim() ?? '';
      setState(() {
        _savedTag = tag.isEmpty ? null : tag;
        _tagController.text = tag == 'standard' ? '' : tag;
        _mode = (tag.isEmpty || tag == 'standard') ? 'common' : 'local';
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    final tag = _mode == 'local' ? _tagController.text.trim() : 'standard';
    if (_mode == 'local' && tag.isEmpty) {
      setState(() => _error = l10nOf(context).errorOccurred);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _svc.put(
        umbrellaLanguage: _umbrella,
        preferredDialectTag: tag,
        confidence: _mode == 'local' ? 0.6 : 0.5,
      );
      final readBack = await _svc.readCachedPreferredTag(_umbrella);
      if (!mounted) return;
      setState(() {
        _savedTag = readBack;
        _saving = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor:
          isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
      appBar: AppBar(title: Text(l10n.onboardingLocalDialectHeritage)),
      body: SafeArea(
        child: _loading
            ? Center(child: Text(l10n.loading))
            : _error != null && _savedTag == null && _tagController.text.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l10n.errorOccurred, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: _load,
                            child: Text(l10n.tryAgain),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        l10n.commonStateUnavailable,
                        style: PanAfricanTypography.bodyMedium(context),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.shellNativeContentReview,
                        style: PanAfricanTypography.bodySmall(context),
                      ),
                      if (_savedTag != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _savedTag!,
                          style: PanAfricanTypography.titleMedium(context),
                        ),
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          l10n.errorOccurred,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        TextButton(
                          onPressed: _load,
                          child: Text(l10n.tryAgain),
                        ),
                      ],
                      ListTile(
                        leading: Icon(
                          _mode == 'common'
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                        ),
                        title: Text(l10n.language),
                        onTap: _saving
                            ? null
                            : () => setState(() => _mode = 'common'),
                      ),
                      ListTile(
                        leading: Icon(
                          _mode == 'local'
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                        ),
                        title: Text(l10n.onboardingLocalDialectHeritage),
                        onTap: _saving
                            ? null
                            : () => setState(() => _mode = 'local'),
                      ),
                      if (_mode == 'local')
                        TextField(
                          controller: _tagController,
                          decoration: InputDecoration(
                            labelText: l10n.onboardingLocalDialectHeritage,
                          ),
                        ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _saving ? null : _save,
                        child: Text(_saving ? l10n.loading : l10n.shellSubmit),
                      ),
                    ],
                  ),
      ),
    );
  }
}
