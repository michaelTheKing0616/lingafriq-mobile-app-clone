import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/features/global_chat/global_chat_policy.dart';
import 'package:intl/intl.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';

import '../../config/api_contract.dart';
import '../../utils/api_service.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../utils/pan_african_design_system.dart' show PanAfricanSpacing;
import '../../widgets/animations/smooth_transitions.dart';
import '../../widgets/griot/griot_widgets.dart';
import 'global_chat_screen_material3.dart';
import 'live_classroom_screen_material3.dart';

/// Call log: **GET /api/calls/history** with CTAs to real voice/video surfaces.
class CallHistoryScreen extends ConsumerStatefulWidget {
  const CallHistoryScreen({super.key, this.embedInTab = false});

  final bool embedInTab;

  @override
  ConsumerState<CallHistoryScreen> createState() => _CallHistoryScreenState();
}

class _CallHistoryScreenState extends ConsumerState<CallHistoryScreen> {
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.get(
        ApiContract.url(ApiContract.calls.history),
        queryParameters: {'limit': '50'},
      );
      final parsed = _parseHistoryRows(res.data);
      if (parsed == null) {
        throw StateError('Call history payload was not a list.');
      }
      setState(() {
        _rows = parsed;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _rows = [];
        _loading = false;
        _error = 'Could not load call history.';
      });
    }
  }

  /// Returns stored history rows, or null when the payload is not a list.
  static List<Map<String, dynamic>>? _parseHistoryRows(dynamic raw) {
    final List<dynamic>? source;
    if (raw is Map && raw['data'] is List) {
      source = raw['data'] as List<dynamic>;
    } else if (raw is List) {
      source = raw;
    } else {
      return null;
    }
    return source
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static String _label(Map<String, dynamic> row) {
    final t = (row['title'] ?? '').toString().trim();
    if (t.isNotEmpty) return t;
    final st = (row['session_type'] ?? row['sessionType'] ?? 'other')
        .toString();
    switch (st) {
      case 'live_classroom':
        return 'Live Classroom';
      case 'voice_chat':
        return 'Voice chat';
      case 'wa_voice':
        return 'WhatsApp-style voice';
      case 'global_chat':
        return 'Global chat';
      default:
        return 'Call';
    }
  }

  static String? _peerName(Map<String, dynamic> row) {
    final p = row['peer_user_id'] ?? row['peerUserId'];
    if (p is! Map) return null;
    final m = Map<String, dynamic>.from(p);
    final fn = (m['first_name'] ?? m['firstName'] ?? '').toString().trim();
    final ln = (m['last_name'] ?? m['lastName'] ?? '').toString().trim();
    final name = ('$fn $ln').trim();
    final u = (m['username'] ?? '').toString().trim();
    if (name.isNotEmpty) return name;
    if (u.isNotEmpty) return '@$u';
    return null;
  }

  static String _when(Map<String, dynamic> row) {
    final s = row['started_at'] ?? row['startedAt'];
    final dt = DateTime.tryParse(s?.toString() ?? '');
    if (dt == null) return '';
    return DateFormat.yMMMd().add_jm().format(dt.toLocal());
  }

  /// Positive stored number from the first matching key, otherwise null.
  static num? _storedPositiveNumber(
    Map<String, dynamic> row,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = row[key];
      if (value is num && value > 0) return value;
    }
    return null;
  }

  static String? _storedDurationLabel(Map<String, dynamic> row) {
    final dur = _storedPositiveNumber(
      row,
      const ['duration_seconds', 'durationSeconds'],
    );
    if (dur == null) return null;
    return '${dur.toInt()}s';
  }

  /// Stored learning telemetry only. Absent fields stay omitted.
  /// F-115 AC1: stored learning telemetry with labels. Absent fields stay omitted.
  static List<String> _storedLearningLabels(
    Map<String, dynamic> row, {
    AppLocalizations? l10n,
  }) {
    String minutesLabel(int n) =>
        l10n?.callHistory115TargetMinutes(n) ?? '$n target-language min';
    String wordsLabel(int n) =>
        l10n?.callHistory115WordsLearned(n) ?? '$n words learned';
    final labels = <String>[];
    final minutes = _storedPositiveNumber(
      row,
      const ['target_language_minutes', 'targetLanguageMinutes'],
    );
    if (minutes != null) {
      labels.add(minutesLabel(minutes.toInt()));
    }
    final words = _storedPositiveNumber(
      row,
      const ['words_learned', 'wordsLearned'],
    );
    if (words != null) {
      labels.add(wordsLabel(words.toInt()));
    }
    return labels;
  }

  IconData _iconFor(Map<String, dynamic> row) {
    final st = (row['session_type'] ?? '').toString();
    switch (st) {
      case 'live_classroom':
        return Icons.school_outlined;
      case 'global_chat':
        return Icons.public;
      case 'wa_voice':
        return Icons.chat_rounded;
      default:
        return Icons.call_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatVisible = ref.watch(globalChatEntryVisibleProvider);
    final cs = Theme.of(context).colorScheme;
    final body = _loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: PanAfricanSpacing.lg,
                vertical: PanAfricanSpacing.lg,
              ),
              children: [
                if (_error != null)
                  Material(
                    color: cs.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: EdgeInsets.all(12.r),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _error!,
                              style: TextStyle(color: cs.onErrorContainer),
                            ),
                          ),
                          TextButton(
                            onPressed: _load,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_error != null) SizedBox(height: PanAfricanSpacing.md),
                if (_error == null && _rows.isEmpty) ...[
                  Icon(
                    Icons.phone_in_talk_rounded,
                    size: 56.sp,
                    color: cs.onSurfaceVariant,
                  ),
                  SizedBox(height: PanAfricanSpacing.md),
                  Text(
                    'No call history yet',
                    style: ModernGriotTypography.titleMedium(context: context),
                  ),
                  SizedBox(height: PanAfricanSpacing.lg),
                ],
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _rows.length,
                  itemBuilder: (context, index) {
                    final row = _rows[index];
                    final peer = _peerName(row);
                    final durStr = _storedDurationLabel(row);
                    final learning = _storedLearningLabels(
                      row,
                      l10n: AppLocalizations.of(context),
                    );
                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: GriotCard(
                        surfaceLevel: 0,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(_iconFor(row), color: cs.primary),
                          title: Text(
                            _label(row),
                            style: ModernGriotTypography.titleSmall(
                              context: context,
                            ),
                          ),
                          subtitle: Text(
                            [
                              if (peer != null) peer,
                              _when(row),
                              if (durStr != null) durStr,
                              ...learning,
                            ].where((s) => s.isNotEmpty).join(' · '),
                            style: ModernGriotTypography.bodySmall(
                              context: context,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: PanAfricanSpacing.md),
                FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    Navigator.push(
                      context,
                      SmoothPageRoute.platform(
                        child: const LiveClassroomScreenMaterial3(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.school_outlined),
                  label: const Text('Open Live Classroom'),
                ),
                SizedBox(height: PanAfricanSpacing.sm),
                if (chatVisible) OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    Navigator.push(
                      context,
                      SmoothPageRoute.platform(
                        child: const GlobalChatScreenMaterial3(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.public),
                  label: const Text('Open Global Chat'),
                ),
              ],
            ),
          );

    if (widget.embedInTab) {
      return body;
    }

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: GriotAppBar(
        title: 'Calls',
        showBranding: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).maybePop();
          },
        ),
      ),
      body: body,
    );
  }
}
