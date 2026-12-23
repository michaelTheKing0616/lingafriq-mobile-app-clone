import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/providers/gamification_services_provider.dart';
import 'package:lingafriq/services/polie_content_generator.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/utils/error_handler.dart';
import 'package:lingafriq/screens/classroom/classroom_assignments_screen.dart';
import 'package:lingafriq/screens/classroom/classroom_privacy_screen.dart';
import 'package:lingafriq/screens/classroom/classroom_roster_screen.dart';
import 'package:lingafriq/screens/classroom/live_classroom_screen.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

String? _storedLabel(Object? value) {
  if (value == null) return null;
  final String text = value.toString().trim();
  if (text.isEmpty) return null;
  return text;
}

String? _storedCountLabel(Object? value) {
  if (value == null) return null;
  if (value is num) {
    if (value.isNaN) return null;
    return value.toString();
  }
  final String text = value.toString().trim();
  if (text.isEmpty) return null;
  final num? parsed = num.tryParse(text);
  if (parsed == null) return null;
  return parsed.toString();
}

num? _storedCount(Object? value) {
  final String? label = _storedCountLabel(value);
  if (label == null) return null;
  return num.tryParse(label);
}

Map<String, dynamic> _asStringKeyedMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

List<Map<String, dynamic>> _asMapList(Object? value) {
  if (value is! List) return <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> out = <Map<String, dynamic>>[];
  for (final Object? item in value) {
    if (item is Map<String, dynamic>) {
      out.add(item);
    } else if (item is Map) {
      out.add(Map<String, dynamic>.from(item));
    }
  }
  return out;
}

List<String> _asStoredStringList(Object? value) {
  if (value is! List) return <String>[];
  final List<String> out = <String>[];
  for (final Object? item in value) {
    final String? label = _storedLabel(item);
    if (label != null) out.add(label);
  }
  return out;
}

bool _isUsableTeacherDashboard(Map<String, dynamic> data) {
  return data['classroom'] is List;
}

String? _namedMemberUsername(Map<String, dynamic> member) {
  return _storedLabel(member['username']);
}

String? _languageChipLabel(Map<String, dynamic> lang) {
  final String? language = _storedLabel(lang['language']);
  final String? level = _storedLabel(lang['level']);
  if (language == null && level == null) return null;
  if (language != null && level != null) return '$language • $level';
  return language ?? level;
}

String? _attendanceDetailLine({
  required String? rate,
  required String? checkedIn,
  required String? size,
}) {
  if (rate == null && checkedIn == null && size == null) return null;
  if (rate != null && checkedIn != null && size != null) {
    return '$rate% ($checkedIn/$size)';
  }
  if (rate != null && checkedIn != null) return '$rate% ($checkedIn)';
  if (rate != null && size != null) return '$rate% (/$size)';
  if (checkedIn != null && size != null) return '$checkedIn/$size';
  if (rate != null) return '$rate%';
  if (checkedIn != null) return checkedIn;
  return size;
}

String? _assignmentDetailLine(Map<String, dynamic> assignment) {
  final String? title = _storedLabel(assignment['title']);
  final String? rate = _storedCountLabel(assignment['completionRate']);
  final String? submitted = _storedCountLabel(assignment['submittedCount']);
  final String? size = _storedCountLabel(assignment['classSize']);
  final String? metrics = _attendanceDetailLine(
    rate: rate,
    checkedIn: submitted,
    size: size,
  );
  if (title == null && metrics == null) return null;
  if (title != null && metrics != null) return '$title — $metrics';
  return title ?? metrics;
}

class ClassroomDashboardScreen extends ConsumerStatefulWidget {
  final String tribeId;
  final String tribeName;
  final String languageTag;
  final String? classroomCode;

  /// True only when the caller passes that this person is a teacher.
  final bool isTeacher;

  /// Replaces the class fetch when the caller supplies one. Ignored unless
  /// [isTeacher] is true.
  final Future<Map<String, dynamic>> Function()? dashboardLoad;

  const ClassroomDashboardScreen({
    super.key,
    this.tribeId = '',
    this.tribeName = '',
    this.languageTag = '',
    this.classroomCode,
    this.isTeacher = false,
    this.dashboardLoad,
  });

  /// App route `/village/school/teacher`. The map key drops the leading slash.
  static const String routePath = '/village/school/teacher';

  static const String routeKey = 'village/school/teacher';

  static const Key deniedKey = ValueKey<String>('teacher-denied');

  @override
  ConsumerState<ClassroomDashboardScreen> createState() =>
      _ClassroomDashboardScreenState();
}

class _ClassroomDashboardScreenState
    extends ConsumerState<ClassroomDashboardScreen> {
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _data;
  bool _isAskingPolie = false;
  String? _poliePrompt;

  void _showSessionAnalyticsDetails(Map<String, dynamic> s, bool isDark) {
    final colorScheme = Theme.of(context).colorScheme;
    final String? rate = _storedCountLabel(s['attendanceRate']);
    final String? checkedIn = _storedCountLabel(s['checkedInCount']);
    final String? size = _storedCountLabel(s['classSize']);
    final String? status = _storedLabel(s['status']);
    final String? agenda = _storedLabel(s['agenda']);
    final String? attendanceLine = _attendanceDetailLine(
      rate: rate,
      checkedIn: checkedIn,
      size: size,
    );
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
      builder: (_) {
        return Padding(
          padding: EdgeInsets.all(PanAfricanSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Session attendance',
                style: PanAfricanTypography.titleMedium(context),
              ),
              if (attendanceLine != null) ...[
                SizedBox(height: PanAfricanSpacing.sm),
                Text(
                  attendanceLine,
                  style: PanAfricanTypography.displaySmall(context, color: ModernGriotColors.primary),
                ),
              ],
              if (status != null) ...[
                SizedBox(height: PanAfricanSpacing.xxs),
                Text(
                  status,
                  style: PanAfricanTypography.bodySmall(context, color: colorScheme.onSurface.withValues(alpha: 0.75)),
                ),
              ],
              if (agenda != null) ...[
                SizedBox(height: PanAfricanSpacing.md),
                Text('Agenda', style: PanAfricanTypography.titleSmall(context)),
                SizedBox(height: PanAfricanSpacing.xxs),
                Text(agenda, style: PanAfricanTypography.bodyMedium(context)),
              ],
              SizedBox(height: PanAfricanSpacing.lg),
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    if (!widget.isTeacher) {
      _isLoading = false;
      _data = null;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
    });
  }

  @override
  void didUpdateWidget(ClassroomDashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isTeacher) {
      _data = null;
      _error = null;
      _isLoading = false;
      _poliePrompt = null;
      return;
    }
    if (!oldWidget.isTeacher || oldWidget.dashboardLoad != widget.dashboardLoad) {
      _data = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.isTeacher) _load();
      });
    }
  }

  Future<void> _load() async {
    if (!widget.isTeacher) {
      if (!mounted) return;
      setState(() {
        _data = null;
        _error = null;
        _isLoading = false;
        _poliePrompt = null;
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final Map<String, dynamic> res = widget.dashboardLoad != null
          ? await widget.dashboardLoad!()
          : await ref
                .read(classroomServiceProvider)
                .getTeacherDashboardV2(widget.tribeId);
      if (!mounted || !widget.isTeacher) return;
      if (!_isUsableTeacherDashboard(res)) {
        throw const FormatException('Teacher dashboard payload is incomplete.');
      }
      setState(() {
        _data = res;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted || !widget.isTeacher) return;
      ErrorHandler.showError(context, e);
      setState(() {
        _data = null;
        _error = 'Unable to load classroom progress right now.';
        _isLoading = false;
      });
    }
  }

  void _leaveDenied() {
    final NavigatorState nav = Navigator.of(context);
    nav.popUntil((Route<dynamic> route) {
      final String? name = route.settings.name;
      return name == '/village' || name == '/village/map' || route.isFirst;
    });
  }

  Widget _teacherDenied(BuildContext context) {
    final AppLocalizations l10n = l10nOf(context);
    final LingPalette palette = LingPalette.of(Theme.of(context).brightness);
    return Scaffold(
      backgroundColor: palette.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(LingAfriqTokens.spacing16),
          children: <Widget>[
            Text(
              l10n.revRvContribTeacherTitle,
              style: lingBody(palette.onSurface),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
            const SizedBox(height: LingAfriqTokens.spacing16),
            LingErrorState(
              key: ClassroomDashboardScreen.deniedKey,
              whatHappened: l10n.revRvContribTeacherDeniedWhat,
              why: l10n.revRvContribTeacherDeniedWhy,
              whatToDo: l10n.revRvContribTeacherDeniedNext,
              actionLabel: l10n.hubHVillageBack,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _leaveDenied,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isTeacher) {
      return _teacherDenied(context);
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Classroom: ${widget.tribeName}',
          style: PanAfricanTypography.headlineMedium(context),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            tooltip: 'Privacy',
            icon: const Icon(Icons.privacy_tip_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ClassroomPrivacyScreen(
                    tribeId: widget.tribeId,
                    tribeName: widget.tribeName,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Session',
            icon: const Icon(Icons.school_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ClassroomSessionScreen(
                    tribeId: widget.tribeId,
                    tribeName: widget.tribeName,
                    languageTag: widget.languageTag,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Assignments',
            icon: const Icon(Icons.assignment_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ClassroomAssignmentsScreen(
                    tribeId: widget.tribeId,
                    tribeName: widget.tribeName,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Roster',
            icon: const Icon(Icons.group_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ClassroomRosterScreen(
                    tribeId: widget.tribeId,
                    tribeName: widget.tribeName,
                  ),
                ),
              );
            },
          ),
          if (widget.classroomCode != null)
            IconButton(
              icon: const Icon(Icons.copy_rounded),
              tooltip: 'Copy class code',
              onPressed: () {
                HapticFeedback.lightImpact();
                Clipboard.setData(ClipboardData(text: widget.classroomCode!));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Class code copied',
                      style: PanAfricanTypography.bodyMedium(context, color: colorScheme.onPrimary),
                    ),
                    backgroundColor: context.panSuccess,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: PanAfricanRadius.mdBR),
                  ),
                );
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: ModernGriotColors.primary,
              ),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(PanAfricanSpacing.lg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          size: 64.sp,
                          color: context.panError,
                        ),
                        SizedBox(height: PanAfricanSpacing.md),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: PanAfricanTypography.bodyLarge(context),
                        ),
                        SizedBox(height: PanAfricanSpacing.lg),
                        FilledButton(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            _load();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : _buildContent(context, isDark),
    );
  }

  Widget _buildContent(BuildContext context, bool isDark) {
    final classroom = _asMapList(_data?['classroom'])
        .where((Map<String, dynamic> member) => _namedMemberUsername(member) != null)
        .toList();
    final aggregate = _asStringKeyedMap(_data?['aggregate']);

    return RefreshIndicator(
      color: ModernGriotColors.primary,
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(PanAfricanSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAggregateCard(aggregate, isDark)
                .animate()
                .fadeIn(duration: 300.ms)
                .slideY(begin: 0.1),
            SizedBox(height: PanAfricanSpacing.md),
            _buildPoliePromptCard(context, isDark),
            SizedBox(height: PanAfricanSpacing.md),
            Text(
              'Learners',
              style: PanAfricanTypography.titleMedium(context),
            ),
            SizedBox(height: PanAfricanSpacing.sm),
            ...classroom
                .map((m) => _buildMemberCard(context, m, isDark)
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.05))
                ,
          ],
        ),
      ),
    );
  }

  Widget _buildAggregateCard(Map<String, dynamic> aggregate, bool isDark) {
    final String? totalMinutes = _storedCountLabel(aggregate['totalMinutes']);
    final String? totalSessions = _storedCountLabel(aggregate['totalSessions']);
    final String? classSize = _storedCountLabel(aggregate['classSize']);
    final languages = _asStoredStringList(aggregate['languagesStudied']);
    final analytics = _asStringKeyedMap(_data?['analytics']);
    final recentSessions = _asMapList(analytics['recentSessions']);
    final recentAssignments = _asMapList(analytics['recentAssignments']);
    final assignmentLines = recentAssignments
        .take(2)
        .map(_assignmentDetailLine)
        .whereType<String>()
        .toList();
    final colorScheme = Theme.of(context).colorScheme;
    final bool hasOverviewStats =
        totalMinutes != null || totalSessions != null || classSize != null;

    return Container(
      padding: EdgeInsets.all(PanAfricanSpacing.lg),
      decoration: BoxDecoration(
        gradient: PanAfricanGradients.celebration,
        borderRadius: PanAfricanRadius.lgBR,
        boxShadow: PanAfricanShadows.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Class Overview',
            style: PanAfricanTypography.titleLarge(context, color: colorScheme.onPrimary),
          ),
          if (hasOverviewStats) ...[
            SizedBox(height: PanAfricanSpacing.md),
            Row(
              children: [
                if (totalMinutes != null)
                  _buildAggregateStat(
                    context,
                    'Study Minutes',
                    totalMinutes,
                  ),
                if (totalSessions != null)
                  _buildAggregateStat(
                    context,
                    'Sessions',
                    totalSessions,
                  ),
                if (classSize != null)
                  _buildAggregateStat(
                    context,
                    'Learners',
                    classSize,
                  ),
              ],
            ),
          ],
          if (languages.isNotEmpty) ...[
            SizedBox(height: PanAfricanSpacing.sm),
            Text(
              'Languages: ${languages.join(', ')}',
              style: PanAfricanTypography.bodySmall(context, color: colorScheme.onPrimary.withValues(alpha: 0.85)),
            ),
          ],
          if (recentSessions.isNotEmpty) ...[
            SizedBox(height: PanAfricanSpacing.md),
            Text(
              'Attendance (recent)',
              style: PanAfricanTypography.titleSmall(context, color: colorScheme.onPrimary),
            ),
            SizedBox(height: PanAfricanSpacing.xxs),
            SizedBox(
              height: 40.h,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: recentSessions.take(10).map((s) {
                  final num? storedRate = _storedCount(s['attendanceRate']);
                  final double? rate = storedRate?.toDouble();
                  final barHeight = rate == null
                      ? 3.0
                      : (rate.clamp(0, 100) / 100.0) * 34.0;
                  final status = _storedLabel(s['status']) ?? '';
                  final barColor = status.toLowerCase().contains('ended')
                      ? Colors.white.withValues(alpha: 0.95)
                      : Colors.white.withValues(alpha: 0.75);
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      child: InkWell(
                        borderRadius: PanAfricanRadius.smBR,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          _showSessionAnalyticsDetails(s, isDark);
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: (barHeight < 3 ? 3 : barHeight).h,
                              decoration: BoxDecoration(
                                color: barColor,
                                borderRadius: PanAfricanRadius.smBR,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: PanAfricanSpacing.xxxs),
            Text(
              'Tap a bar for details',
              style: PanAfricanTypography.labelSmall(context, color: colorScheme.onPrimary.withValues(alpha: 0.8)),
            ),
          ],
          if (assignmentLines.isNotEmpty) ...[
            SizedBox(height: PanAfricanSpacing.md),
            Text(
              'Assignments (recent)',
              style: PanAfricanTypography.titleSmall(context, color: colorScheme.onPrimary),
            ),
            SizedBox(height: PanAfricanSpacing.xxs),
            ...assignmentLines.map((line) {
              return Padding(
                padding: EdgeInsets.only(top: PanAfricanSpacing.xxxs),
                child: Text(
                  line,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: PanAfricanTypography.bodySmall(context, color: colorScheme.onPrimary.withValues(alpha: 0.9)),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildAggregateStat(BuildContext context, String label, String value) {
    final colorScheme = Theme.of(context).colorScheme;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: PanAfricanTypography.displaySmall(context, color: colorScheme.onPrimary),
          ),
          Text(
            label,
            style: PanAfricanTypography.labelSmall(context, color: colorScheme.onPrimary.withValues(alpha: 0.85)),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberCard(BuildContext context, Map<String, dynamic> member, bool isDark) {
    final String? username = _namedMemberUsername(member);
    if (username == null) return const SizedBox.shrink();
    final String? globalId = _storedLabel(member['globalId']);
    final summary = _asStringKeyedMap(member['summary']);
    final String? totalMinutes = _storedCountLabel(summary['totalMinutes']);
    final String? totalSessions = _storedCountLabel(summary['totalSessions']);
    final languages = _asMapList(member['languages']);
    final languageChips = languages
        .map(_languageChipLabel)
        .whereType<String>()
        .toList();
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
      padding: EdgeInsets.all(PanAfricanSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        borderRadius: PanAfricanRadius.lgBR,
        border: Border.all(
          color: isDark ? PanAfricanColors.borderDark : PanAfricanColors.borderLight,
        ),
        boxShadow: PanAfricanShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: const BoxDecoration(
                  color: ModernGriotColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    username[0].toUpperCase(),
                    style: PanAfricanTypography.titleMedium(context, color: colorScheme.onPrimary),
                  ),
                ),
              ),
              SizedBox(width: PanAfricanSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      username,
                      style: PanAfricanTypography.titleSmall(context),
                    ),
                    if (globalId != null)
                      Text(
                        '@$globalId',
                        style: PanAfricanTypography.labelSmall(context),
                      ),
                    if (totalMinutes != null || totalSessions != null) ...[
                      SizedBox(height: PanAfricanSpacing.xxxs),
                      Row(
                        children: [
                          if (totalMinutes != null) ...[
                            Icon(
                              Icons.timer_outlined,
                              size: 14.sp,
                              color: PanAfricanColors.neutralMedium,
                            ),
                            SizedBox(width: PanAfricanSpacing.xxxs),
                            Text(
                              '$totalMinutes min',
                              style: PanAfricanTypography.labelSmall(context),
                            ),
                          ],
                          if (totalMinutes != null && totalSessions != null)
                            SizedBox(width: PanAfricanSpacing.sm),
                          if (totalSessions != null) ...[
                            Icon(
                              Icons.play_circle_outline_rounded,
                              size: 14.sp,
                              color: PanAfricanColors.neutralMedium,
                            ),
                            SizedBox(width: PanAfricanSpacing.xxxs),
                            Text(
                              '$totalSessions sessions',
                              style: PanAfricanTypography.labelSmall(context),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (languageChips.isNotEmpty) ...[
            SizedBox(height: PanAfricanSpacing.sm),
            Wrap(
              spacing: PanAfricanSpacing.xs,
              runSpacing: PanAfricanSpacing.xs,
              children: languageChips
                  .map((label) => Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: PanAfricanSpacing.xs,
                          vertical: PanAfricanSpacing.xxxs,
                        ),
                        decoration: BoxDecoration(
                          color: ModernGriotColors.primaryContainer,
                          borderRadius: PanAfricanRadius.roundBR,
                        ),
                        child: Text(
                          label,
                          style: PanAfricanTypography.labelSmall(
                            context,
                            color: ModernGriotColors.onPrimaryContainer,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPoliePromptCard(BuildContext context, bool isDark) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(PanAfricanSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        borderRadius: PanAfricanRadius.lgBR,
        border: Border.all(
          color: PanAfricanColors.ankaraPurple.withValues(alpha: 0.3),
        ),
        boxShadow: PanAfricanShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: PanAfricanColors.ankaraPurple.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.forum_outlined,
                  color: PanAfricanColors.ankaraPurple,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: PanAfricanSpacing.sm),
              Expanded(
                child: Text(
                  'Polie: Class Activity Ideas',
                  style: PanAfricanTypography.titleSmall(context),
                ),
              ),
            ],
          ),
          SizedBox(height: PanAfricanSpacing.sm),
          Text(
            'Need an idea for today\'s session? Ask Polie to suggest a short warm-up or practice activity for ${widget.languageTag}.',
            style: PanAfricanTypography.bodySmall(context),
          ),
          if (_poliePrompt != null) ...[
            SizedBox(height: PanAfricanSpacing.sm),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(PanAfricanSpacing.sm),
              decoration: BoxDecoration(
                color: isDark
                    ? PanAfricanColors.surfaceContainerHighDark
                    : PanAfricanColors.surfaceContainerHighLight,
                borderRadius: PanAfricanRadius.mdBR,
              ),
              child: Text(
                _poliePrompt!,
                style: PanAfricanTypography.bodySmall(context),
              ),
            ),
          ],
          SizedBox(height: PanAfricanSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: PanAfricanColors.ankaraPurple,
              ),
              onPressed: _isAskingPolie
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      _askPolieForActivity();
                    },
              icon: _isAskingPolie
                  ? SizedBox(
                      width: 16.sp,
                      height: 16.sp,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colorScheme.onPrimary,
                      ),
                    )
                  : Icon(Icons.lightbulb_outline_rounded, size: 18.sp),
              label: Text(
                _isAskingPolie ? 'Asking Polie…' : 'Ask Polie',
                style: PanAfricanTypography.labelMedium(context, color: colorScheme.onPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _askPolieForActivity() async {
    setState(() {
      _isAskingPolie = true;
    });
    try {
      // Summarise classroom profile for Polie
      final classroom = _asMapList(_data?['classroom'])
          .where((Map<String, dynamic> member) => _namedMemberUsername(member) != null)
          .toList();
      final aggregate = _asStringKeyedMap(_data?['aggregate']);
      final num? storedClassSize = _storedCount(aggregate['classSize']);
      final int classSize = storedClassSize?.toInt() ?? classroom.length;
      final num? storedTotalMinutes = _storedCount(aggregate['totalMinutes']);
      final langs = _asStoredStringList(aggregate['languagesStudied']);

      // Rough per‑learner minutes (all‑time)
      final int? avgMinutes = storedTotalMinutes != null && classSize > 0
          ? (storedTotalMinutes / classSize).round()
          : null;

      // CEFR distribution across all learners
      final Map<String, int> levelCounts = {};
      for (final member in classroom) {
        final memberLangs = _asMapList(member['languages']);
        for (final lang in memberLangs) {
          final String? level = _storedLabel(lang['level']);
          if (level == null) continue;
          levelCounts[level] = (levelCounts[level] ?? 0) + 1;
        }
      }
      final levelSummary = levelCounts.entries
          .map((e) => '${e.key}: ${e.value} learner${e.value == 1 ? '' : 's'}')
          .join(', ');

      final classSummary = StringBuffer()
        ..writeln('Class name: ${widget.tribeName}')
        ..writeln('Target language: ${widget.languageTag}')
        ..writeln('Learners: $classSize')
        ..writeln(
            'Total study minutes (all time): ${storedTotalMinutes ?? 'not stored'}')
        ..writeln(
            'Average minutes per learner (all time): ${avgMinutes ?? 'not stored'}')
        ..writeln(
            'Languages studied in this class: ${langs.isEmpty ? 'unknown' : langs.join(', ')}')
        ..writeln(
            'Approximate CEFR distribution: ${levelSummary.isEmpty ? 'not yet assessed' : levelSummary}');

      final polieGenerator = ref.read(polieContentGeneratorProvider);
      final ideas = await polieGenerator.generateClassroomActivities(
        language: widget.languageTag,
        classSummary: classSummary.toString(),
      );

      setState(() {
        _poliePrompt = ideas;
      });
    } catch (e) {
      if (mounted) {
        ErrorHandler.showError(context, e);
      }
      // Fallback to a simple static hint if Polie fails
      setState(() {
        _poliePrompt =
            'Example warm‑up: In pairs, have learners greet each other in '
            '${widget.languageTag} and ask "How are you?" Then invite a few '
            'pairs to perform for the class and give gentle corrections.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isAskingPolie = false;
        });
      }
    }
  }
}


