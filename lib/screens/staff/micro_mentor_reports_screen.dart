import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/services/staff/micro_mentor_moderation_service.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';

final microMentorModerationServiceProvider = Provider<MicroMentorModerationService>(
  (ref) => MicroMentorModerationService(),
);

/// Staff/admin queue for micro-mentor safety reports.
class StaffMicroMentorReportsScreen extends ConsumerStatefulWidget {
  const StaffMicroMentorReportsScreen({super.key});

  static const forbiddenKey = Key('staff-reports-forbidden');
  static const retryKey = Key('staff-reports-retry');
  static const errorKey = Key('staff-reports-error');
  static const queueKey = Key('staff-reports-queue');

  @override
  ConsumerState<StaffMicroMentorReportsScreen> createState() => _StaffMicroMentorReportsScreenState();
}

class _StaffMicroMentorReportsScreenState extends ConsumerState<StaffMicroMentorReportsScreen> {
  static const _statusFilters = ['', 'open', 'reviewed', 'closed'];

  String _statusFilter = 'open';
  bool _loading = true;
  bool _forbidden = false;
  bool _accessConfirmed = false;
  bool _loadFailed = false;
  List<Map<String, dynamic>> _rows = [];
  int _total = 0;
  static const _pageSize = 40;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  bool _profileAllowsStaff(dynamic profile) {
    return profile != null && profile.isStaffOrAdmin == true;
  }

  void _denyAccess() {
    setState(() {
      _loading = false;
      _forbidden = true;
      _accessConfirmed = false;
      _loadFailed = false;
      _rows = [];
      _total = 0;
    });
  }

  Future<void> _bootstrap() async {
    final profile = ref.read(userProvider);
    if (profile != null && !_profileAllowsStaff(profile)) {
      if (!mounted) return;
      _denyAccess();
      return;
    }

    await ref.read(userProvider.notifier).refreshUser();
    if (!mounted) return;
    final after = ref.read(userProvider);
    if (!_profileAllowsStaff(after)) {
      _denyAccess();
      return;
    }
    setState(() {
      _forbidden = false;
      _accessConfirmed = true;
    });
    await _load(reset: true);
  }

  Future<bool> _ensureStaffAccess() async {
    await ref.read(userProvider.notifier).refreshUser();
    if (!mounted) return false;
    final after = ref.read(userProvider);
    if (!_profileAllowsStaff(after)) {
      _denyAccess();
      return false;
    }
    setState(() {
      _forbidden = false;
      _accessConfirmed = true;
    });
    return true;
  }

  Future<void> _load({required bool reset}) async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final svc = ref.read(microMentorModerationServiceProvider);
      final r = await svc.listReports(
        status: _statusFilter.isEmpty ? null : _statusFilter,
        limit: _pageSize,
        offset: reset ? 0 : _rows.length,
      );
      if (!mounted) return;
      setState(() {
        if (reset) {
          _rows = r.rows;
        } else {
          _rows = [..._rows, ...r.rows];
        }
        _total = r.total;
        _loading = false;
        _loadFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadFailed = true;
        _loading = false;
      });
    }
  }

  String? _present(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    return text;
  }

  String _reportId(Map<String, dynamic> row) {
    return _present(row['_id'] ?? row['id']) ?? '';
  }

  String? _statusOf(Map<String, dynamic> row) => _present(row['status']);

  String? _sessionIdOf(Map<String, dynamic> row, Map<String, dynamic>? sessionMap) {
    if (sessionMap != null) return _present(sessionMap['_id']);
    if (row['sessionId'] is Map) return null;
    return _present(row['sessionId']);
  }

  Widget? _labeledLine(String label, String? value, TextStyle style) {
    if (value == null) return null;
    return Text('$label: $value', style: style);
  }

  Future<void> _openDetail(Map<String, dynamic> row) async {
    final id = _reportId(row);
    if (id.isEmpty) return;
    final noteCtrl = TextEditingController(text: _present(row['reviewNote']) ?? '');
    final session = row['sessionId'];
    Map<String, dynamic>? sessionMap;
    if (session is Map) sessionMap = Map<String, dynamic>.from(session);

    final categoryLine = _labeledLine('Category', _present(row['category']), PanAfricanTypography.bodyMedium(context));
    final statusLine = _labeledLine('Status', _statusOf(row), PanAfricanTypography.bodyMedium(context));
    final reporterLine = _labeledLine('Reporter', _present(row['reporterUserId']), PanAfricanTypography.bodySmall(context));
    final sessionLine = _labeledLine('Session', _sessionIdOf(row, sessionMap), PanAfricanTypography.bodySmall(context));
    final sessionLanguageLine = sessionMap == null
        ? null
        : _labeledLine('Session language', _present(sessionMap['language']), PanAfricanTypography.bodySmall(context));
    final sessionStatusLine = sessionMap == null
        ? null
        : _labeledLine('Session status', _present(sessionMap['status']), PanAfricanTypography.bodySmall(context));
    final details = _present(row['details']);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: PanAfricanSpacing.lg,
            right: PanAfricanSpacing.lg,
            top: PanAfricanSpacing.sm,
            bottom: MediaQuery.viewInsetsOf(ctx).bottom + PanAfricanSpacing.lg,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Report', style: PanAfricanTypography.titleLarge(context)),
                SizedBox(height: PanAfricanSpacing.sm),
                if (categoryLine != null) categoryLine,
                if (statusLine != null) statusLine,
                if (reporterLine != null) reporterLine,
                if (sessionLine != null) sessionLine,
                if (sessionLanguageLine != null) sessionLanguageLine,
                if (sessionStatusLine != null) sessionStatusLine,
                if (details != null) ...[
                  SizedBox(height: PanAfricanSpacing.sm),
                  Text('Details', style: PanAfricanTypography.titleSmall(context)),
                  Text(details, style: PanAfricanTypography.bodyMedium(context)),
                ],
                SizedBox(height: PanAfricanSpacing.md),
                TextField(
                  controller: noteCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Internal note (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: PanAfricanSpacing.md),
                Wrap(
                  spacing: PanAfricanSpacing.sm,
                  runSpacing: PanAfricanSpacing.sm,
                  children: [
                    OutlinedButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await _patch(id, 'reviewed', noteCtrl.text.trim());
                      },
                      child: const Text('Mark reviewed'),
                    ),
                    FilledButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await _patch(id, 'closed', noteCtrl.text.trim());
                      },
                      child: const Text('Close'),
                    ),
                    TextButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await _patch(id, 'open', noteCtrl.text.trim());
                      },
                      child: const Text('Reopen'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    noteCtrl.dispose();
  }

  Future<void> _patch(String reportId, String status, String reviewNote) async {
    try {
      await ref.read(microMentorModerationServiceProvider).patchReport(
            reportId: reportId,
            status: status,
            reviewNote: reviewNote.isEmpty ? null : reviewNote,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Updated to $status')));
      await _load(reset: true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _onRefresh() async {
    final allowed = await _ensureStaffAccess();
    if (!allowed) return;
    await _load(reset: true);
  }

  Widget _forbiddenBody(BuildContext context) {
    return Center(
      key: StaffMicroMentorReportsScreen.forbiddenKey,
      child: Padding(
        padding: EdgeInsets.all(PanAfricanSpacing.lg),
        child: Text(
          l10nOf(context).settingsMentorReportsSub,
          textAlign: TextAlign.center,
          style: PanAfricanTypography.bodyLarge(context),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = l10nOf(context);
    final profile = ref.watch(userProvider);
    final learnerBlocked = profile != null && !_profileAllowsStaff(profile);
    final blocked = _forbidden || learnerBlocked;
    final showQueue = _accessConfirmed && !blocked && _profileAllowsStaff(profile);

    return Scaffold(
      backgroundColor: isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
      appBar: AppBar(
        title: Text(l10n.settingsMentorReports),
        actions: [
          if (showQueue)
            IconButton(
              tooltip: l10n.flbHeritageRefresh,
              onPressed: _loading ? null : _onRefresh,
              icon: const Icon(Icons.refresh_rounded),
            ),
        ],
      ),
      body: blocked
          ? _forbiddenBody(context)
          : !showQueue
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.md, vertical: PanAfricanSpacing.sm),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final s in _statusFilters)
                              Padding(
                                padding: EdgeInsets.only(right: PanAfricanSpacing.xs),
                                child: FilterChip(
                                  label: Text(s.isEmpty ? 'All' : s),
                                  selected: _statusFilter == s,
                                  onSelected: (_) {
                                    setState(() => _statusFilter = s);
                                    _load(reset: true);
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (_loadFailed)
                      Padding(
                        key: StaffMicroMentorReportsScreen.errorKey,
                        padding: EdgeInsets.all(PanAfricanSpacing.md),
                        child: Column(
                          children: [
                            Text(
                              l10n.errorOccurred,
                              style: TextStyle(color: Theme.of(context).colorScheme.error),
                              textAlign: TextAlign.center,
                            ),
                            TextButton(
                              key: StaffMicroMentorReportsScreen.retryKey,
                              onPressed: _loading ? null : () => _load(reset: true),
                              child: Text(l10n.lessonRetry),
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: _loading && _rows.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : _loadFailed && _rows.isEmpty
                              ? const SizedBox.shrink()
                              : RefreshIndicator(
                                  onRefresh: _onRefresh,
                                  child: ListView.builder(
                                    key: StaffMicroMentorReportsScreen.queueKey,
                                    padding: EdgeInsets.all(PanAfricanSpacing.md),
                                    itemCount: _rows.length + (_rows.length < _total ? 1 : 0),
                                    itemBuilder: (context, i) {
                                      if (i == _rows.length) {
                                        return Padding(
                                          padding: EdgeInsets.symmetric(vertical: PanAfricanSpacing.md),
                                          child: Center(
                                            child: TextButton(
                                              onPressed: _loading
                                                  ? null
                                                  : () async {
                                                      setState(() => _loading = true);
                                                      try {
                                                        final svc = ref.read(microMentorModerationServiceProvider);
                                                        final r = await svc.listReports(
                                                          status: _statusFilter.isEmpty ? null : _statusFilter,
                                                          limit: _pageSize,
                                                          offset: _rows.length,
                                                        );
                                                        if (!mounted) return;
                                                        setState(() {
                                                          _rows = [..._rows, ...r.rows];
                                                          _total = r.total;
                                                          _loading = false;
                                                        });
                                                      } catch (_) {
                                                        if (!mounted) return;
                                                        setState(() {
                                                          _loadFailed = true;
                                                          _loading = false;
                                                        });
                                                      }
                                                    },
                                              child: const Text('Load more'),
                                            ),
                                          ),
                                        );
                                      }
                                      final row = _rows[i];
                                      final cat = _present(row['category']);
                                      final details = _present(row['details']);
                                      final st = _statusOf(row);
                                      return Card(
                                        margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
                                        child: ListTile(
                                          title: cat == null
                                              ? const SizedBox.shrink()
                                              : Text(cat, style: PanAfricanTypography.titleSmall(context)),
                                          subtitle: details == null
                                              ? null
                                              : Text(
                                                  details.length > 120 ? '${details.substring(0, 120)}…' : details,
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                          trailing: st == null ? null : Chip(label: Text(st)),
                                          onTap: () => _openDetail(row),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                    ),
                    if (_total > 0)
                      Padding(
                        padding: EdgeInsets.all(PanAfricanSpacing.sm),
                        child: Text(
                          'Showing ${_rows.length} of $_total',
                          textAlign: TextAlign.center,
                          style: PanAfricanTypography.bodySmall(context),
                        ),
                      ),
                  ],
                ),
    );
  }
}
