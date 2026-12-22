import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/curriculum_provider.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/services/community/micro_mentor_service.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/animations/smooth_transitions.dart';

import 'micro_mentor_session_detail_screen.dart';

String? _nonEmpty(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}

/// Stored mentor display name only. Missing names are not replaced with Mentor.
String? microMentorStoredDisplayName(Map<String, dynamic> row) {
  return _nonEmpty(row['displayName'] ?? row['display_name']);
}

/// True only when the API row stores a verified flag that is true.
bool microMentorStoredVerified(Map<String, dynamic> row) {
  return row['verified'] == true ||
      row['isVerified'] == true ||
      row['is_verified'] == true;
}

/// Stored numeric rating, or null when the API row has none.
num? microMentorStoredRating(Map<String, dynamic> row) {
  final raw = row['rating'] ?? row['averageRating'] ?? row['average_rating'];
  if (raw is num) return raw;
  if (raw is String) return num.tryParse(raw.trim());
  return null;
}

class MicroMentorHubScreen extends ConsumerStatefulWidget {
  const MicroMentorHubScreen({super.key});

  @override
  ConsumerState<MicroMentorHubScreen> createState() =>
      _MicroMentorHubScreenState();
}

class _MicroMentorHubScreenState extends ConsumerState<MicroMentorHubScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _langCtrl = TextEditingController();
  bool _languageResolved = false;
  String? _language;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolveLanguage());
  }

  @override
  void dispose() {
    _tabs.dispose();
    _langCtrl.dispose();
    super.dispose();
  }

  /// Real learner language already stored in app state. Never invents Yoruba.
  String? _storedSelectedLanguage() {
    try {
      final curriculum =
          _nonEmpty(ref.read(curriculumProvider.notifier).selectedLanguage);
      if (curriculum != null) return curriculum;
    } catch (_) {}
    try {
      ref.read(sharedPreferencesProvider);
      final onboarding = _nonEmpty(ref.read(onboardingProvider).selectedLanguage);
      if (onboarding != null) return onboarding;
    } catch (_) {}
    try {
      final learning = _nonEmpty(ref.read(userProvider)?.learningLanguage);
      if (learning != null) return learning;
    } catch (_) {}
    return null;
  }

  String? _routeLanguage() {
    final route = ModalRoute.of(context)?.settings.arguments;
    if (route is String) return _nonEmpty(route);
    if (route is! Map) return null;
    final args = Map<String, dynamic>.from(route);
    return _nonEmpty(
      args['language'] ??
          args['languageDisplayName'] ??
          args['languageName'] ??
          args['selectedLanguage'] ??
          args['languageCode'] ??
          args['lang'],
    );
  }

  void _resolveLanguage() {
    if (!mounted) return;
    final language = _routeLanguage() ?? _storedSelectedLanguage();
    setState(() {
      _languageResolved = true;
      _language = language;
      _langCtrl.text = language ?? '';
    });
  }

  Future<void> _requestSession({
    required String mentorUserId,
    required String language,
  }) async {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now().add(const Duration(minutes: 10));
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (pickedDate == null) return;
    if (!mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (pickedTime == null) return;

    final start = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    try {
      final id = await ref.read(microMentorServiceProvider).requestSession(
            mentorUserId: mentorUserId,
            language: language,
            scheduledStartTime: start,
            durationMinutes: 10,
          );
      if (!mounted) return;
      final queued = id == 'queued';
      final storedId = _nonEmpty(id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            queued
                ? (l10n?.microMentor124Queued ??
                    'Request queued. This is not a confirmed booking.')
                : storedId == null
                    ? (l10n?.microMentor124LoadFailed ??
                        'Mentors could not be loaded.')
                    : (l10n?.microMentor124Requested(storedId) ??
                        'Requested session: $storedId'),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.microMentor124LoadFailed ?? 'Mentors could not be loaded.',
          ),
        ),
      );
    }
  }

  Future<void> _openBecomeMentorSheet() async {
    final l10n = AppLocalizations.of(context);
    final nameCtrl = TextEditingController();
    final bioCtrl = TextEditingController();
    final langsCtrl = TextEditingController(text: _language ?? '');
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 8,
            bottom: 16 + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n?.microMentor124BecomeMentor ?? 'Become a mentor',
                style: PanAfricanTypography.titleMedium(ctx),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: l10n?.microMentor124DisplayName ?? 'Display name',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bioCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l10n?.microMentor124Bio ?? 'Bio',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: langsCtrl,
                decoration: InputDecoration(
                  labelText: l10n?.microMentor124Languages ??
                      'Languages (comma-separated)',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  final langs = langsCtrl.text
                      .split(',')
                      .map((s) => s.trim().toLowerCase())
                      .where((s) => s.isNotEmpty)
                      .toList();
                  try {
                    await ref.read(microMentorServiceProvider).upsertMyProfile({
                      'displayName': nameCtrl.text.trim(),
                      'bio': bioCtrl.text.trim(),
                      'languages': langs,
                      'isActive': true,
                    });
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n?.microMentor124ProfileSaved ??
                                'Mentor profile saved',
                          ),
                        ),
                      );
                    }
                  } catch (_) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n?.microMentor124LoadFailed ??
                                'Mentors could not be loaded.',
                          ),
                        ),
                      );
                    }
                  }
                },
                child: Text(l10n?.microMentor124Save ?? 'Save'),
              ),
            ],
          ),
        );
      },
    );
    nameCtrl.dispose();
    bioCtrl.dispose();
    langsCtrl.dispose();
  }

  Widget _unavailableBody(AppLocalizations? l10n) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(PanAfricanSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n?.microMentor124Unavailable ?? 'Unavailable',
              style: PanAfricanTypography.titleMedium(context),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: PanAfricanSpacing.sm),
            Text(
              l10n?.microMentor124UnavailableWhy ??
                  'No stored learner language is available, so mentors are not searched.',
              style: PanAfricanTypography.bodyMedium(context),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: PanAfricanSpacing.md),
            FilledButton(
              onPressed: _resolveLanguage,
              child: Text(l10n?.microMentor124Retry ?? 'Retry'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(curriculumProvider, (_, __) {
      if (_languageResolved && _language == null) {
        _resolveLanguage();
      }
    });
    try {
      ref.read(sharedPreferencesProvider);
      ref.listen(onboardingProvider, (_, __) {
        if (_languageResolved && _language == null) {
          _resolveLanguage();
        }
      });
    } catch (_) {}
    ref.listen(userProvider, (_, __) {
      if (_languageResolved && _language == null) {
        _resolveLanguage();
      }
    });

    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark
          ? PanAfricanColors.surfaceDark
          : PanAfricanColors.surfaceLight,
      appBar: AppBar(
        title: Text(l10n?.microMentor124Title ?? 'Micro-Mentors'),
        bottom: _language == null
            ? null
            : TabBar(
                controller: _tabs,
                tabs: [
                  Tab(text: l10n?.microMentor124FindMentors ?? 'Find mentors'),
                  Tab(text: l10n?.microMentor124MySessions ?? 'My sessions'),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openBecomeMentorSheet,
        icon: const Icon(Icons.volunteer_activism_rounded),
        label: Text(l10n?.microMentor124BecomeMentor ?? 'Become a mentor'),
      ),
      body: !_languageResolved
          ? const Center(child: CircularProgressIndicator())
          : _language == null
              ? _unavailableBody(l10n)
              : TabBarView(
                  controller: _tabs,
                  children: [
                    _BrowseTab(langCtrl: _langCtrl, onRequest: _requestSession),
                    const _SessionsTab(),
                  ],
                ),
    );
  }
}

class _BrowseTab extends ConsumerStatefulWidget {
  final TextEditingController langCtrl;
  final Future<void> Function({
    required String mentorUserId,
    required String language,
  }) onRequest;

  const _BrowseTab({required this.langCtrl, required this.onRequest});

  @override
  ConsumerState<_BrowseTab> createState() => _BrowseTabState();
}

class _BrowseTabState extends ConsumerState<_BrowseTab> {
  bool _loading = false;
  bool _failed = false;
  List<Map<String, dynamic>> _mentors = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final language = widget.langCtrl.text.trim();
    if (language.isEmpty) {
      setState(() {
        _loading = false;
        _failed = false;
        _mentors = const [];
      });
      return;
    }
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final rows = await ref
          .read(microMentorServiceProvider)
          .listMentors(language: language);
      if (!mounted) return;
      setState(() {
        _mentors = rows
            .where((row) => microMentorStoredDisplayName(row) != null)
            .toList(growable: false);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _mentors = const [];
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_failed) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(PanAfricanSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n?.microMentor124LoadFailed ?? 'Mentors could not be loaded.',
                style: PanAfricanTypography.bodyMedium(context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: PanAfricanSpacing.md),
              FilledButton(
                onPressed: _load,
                child: Text(l10n?.microMentor124Retry ?? 'Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(PanAfricanSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n?.microMentor124Intro ??
                'Short, structured 1:1 practice with a community mentor. Sessions are scheduled and can include optional consented recordings.',
            style: PanAfricanTypography.bodyMedium(context),
          ),
          SizedBox(height: PanAfricanSpacing.md),
          Text(
            l10n?.microMentor124FilterLanguage ?? 'Filter language',
            style: PanAfricanTypography.titleSmall(context),
          ),
          SizedBox(height: PanAfricanSpacing.xxs),
          TextField(
            controller: widget.langCtrl,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              hintText: l10n?.microMentor124LanguageHint ?? 'Language',
            ),
            onSubmitted: (_) => _load(),
          ),
          SizedBox(height: PanAfricanSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: _loading ? null : _load,
              icon: const Icon(Icons.search_rounded),
              label: Text(l10n?.microMentor124Search ?? 'Search'),
            ),
          ),
          SizedBox(height: PanAfricanSpacing.md),
          if (_loading) const LinearProgressIndicator(minHeight: 3),
          if (!_loading && _mentors.isEmpty)
            Text(
              l10n?.microMentor124NoMentors ?? 'No mentors found',
              style: PanAfricanTypography.bodyMedium(context),
            ),
          for (final m in _mentors) _mentorCard(context, l10n, m),
        ],
      ),
    );
  }

  Widget _mentorCard(
    BuildContext context,
    AppLocalizations? l10n,
    Map<String, dynamic> mentor,
  ) {
    final name = microMentorStoredDisplayName(mentor)!;
    final langs =
        (mentor['languages'] as List?)?.map((e) => e.toString()).join(', ') ??
            '';
    final userId = mentor['userId']?.toString() ?? '';
    final verified = microMentorStoredVerified(mentor);
    final rating = microMentorStoredRating(mentor);
    return Card(
      child: ListTile(
        title: Text(
          name,
          style: PanAfricanTypography.titleSmall(context),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (langs.isNotEmpty)
              Text(
                langs,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            if (verified) Text(l10n?.microMentor124Verified ?? 'Verified'),
            if (rating != null)
              Text(
                l10n?.microMentor124Rating(rating.toString()) ??
                    'Rating $rating',
              ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: userId.isEmpty
            ? null
            : () async {
                HapticFeedback.lightImpact();
                await widget.onRequest(
                  mentorUserId: userId,
                  language: widget.langCtrl.text.trim(),
                );
              },
      ),
    );
  }
}

class _SessionsTab extends ConsumerStatefulWidget {
  const _SessionsTab();

  @override
  ConsumerState<_SessionsTab> createState() => _SessionsTabState();
}

class _SessionsTabState extends ConsumerState<_SessionsTab> {
  bool _loading = true;
  bool _failed = false;
  List<Map<String, dynamic>> _rows = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final rows =
          await ref.read(microMentorServiceProvider).listSessions(role: 'any');
      if (!mounted) return;
      setState(() => _rows = rows);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _rows = const [];
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_failed) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(PanAfricanSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n?.microMentor124SessionsLoadFailed ??
                    'Sessions could not be loaded.',
                style: PanAfricanTypography.bodyMedium(context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: PanAfricanSpacing.md),
              FilledButton(
                onPressed: _load,
                child: Text(l10n?.microMentor124Retry ?? 'Retry'),
              ),
            ],
          ),
        ),
      );
    }
    if (_rows.isEmpty) {
      return Center(
        child: Text(
          l10n?.microMentor124NoSessions ?? 'No sessions yet',
          style: PanAfricanTypography.bodyLarge(context),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: EdgeInsets.all(PanAfricanSpacing.lg),
        itemCount: _rows.length,
        separatorBuilder: (_, __) => SizedBox(height: PanAfricanSpacing.sm),
        itemBuilder: (context, i) {
          final s = _rows[i];
          final id = s['_id']?.toString() ?? '';
          final status = s['status']?.toString() ?? '';
          final lang = s['language']?.toString() ?? '';
          final when = s['scheduledStartTime']?.toString() ?? '';
          return ListTile(
            tileColor: Theme.of(context).colorScheme.surface,
            shape: RoundedRectangleBorder(borderRadius: PanAfricanRadius.lgBR),
            title: Text(
              '$lang • $status',
              style: PanAfricanTypography.titleSmall(context),
            ),
            subtitle: Text(when, maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: const Icon(Icons.open_in_new_rounded),
            onTap: id.isEmpty
                ? null
                : () {
                    HapticFeedback.lightImpact();
                    Navigator.of(context).push(
                      SmoothPageRoute.platform(
                        child: MicroMentorSessionDetailScreen(sessionId: id),
                      ),
                    );
                  },
          );
        },
      ),
    );
  }
}
