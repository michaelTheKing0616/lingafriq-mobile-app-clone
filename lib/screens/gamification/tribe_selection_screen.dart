import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/utils/transport_error_policy.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import '../../utils/error_handler.dart';
import '../../providers/age_policy_provider.dart';
import '../../providers/gamification_provider.dart';
import '../../providers/gamification_services_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/gamification/tribes_service.dart';
import '../../widgets/lingafriq_ui_helpers.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/responsive_safe_area.dart';
import '../../screens/loading/dynamic_loading_screen.dart';
import '../../screens/chat/tribe_chat_screen_material3.dart';
import '../../screens/classroom/class_code_join_sheet.dart';
import '../../screens/classroom/live_classroom_screen.dart';
import '../../screens/gamification/leaderboard_screen.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Loads live tribe selection rows from an injected payload or the tribes API.
typedef TribeSelectionLoader = Future<List<Map<String, dynamic>>?> Function();

int? tribeSelectionMembersCount(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

/// Tribe Selection Screen
class TribeSelectionScreen extends ConsumerStatefulWidget {
  const TribeSelectionScreen({super.key, this.tribesLoader});

  /// When set, skips the tribes API and uses this loader. Tests inject this.
  final TribeSelectionLoader? tribesLoader;

  @override
  ConsumerState<TribeSelectionScreen> createState() => _TribeSelectionScreenState();
}

class _TribeSelectionScreenState extends ConsumerState<TribeSelectionScreen> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _availableTribes = [];
  String? _currentTribeId;
  String? _loadError;
  String? _joinDenied;

  @override
  void initState() {
    super.initState();
    _loadTribes();
  }

  Future<void> _loadTribes() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      List<Map<String, dynamic>> tribes;
      if (widget.tribesLoader != null) {
        final loaded = await widget.tribesLoader!();
        if (loaded == null) {
          _loadError = 'missing';
          _availableTribes = [];
          return;
        }
        tribes = loaded;
      } else {
        final tribesService = ref.read(tribesServiceProvider);
        final user = ref.read(userProvider);

        // Fetch tribes from API
        tribes = await tribesService.getAllTribes();

        // Get user's current tribe if exists
        if (user != null) {
          final userTribes = await tribesService.getUserTribes(user.id.toString());
          if (userTribes.isNotEmpty) {
            _currentTribeId = userTribes.first['tribe_id'] as String?;
          }
        }
      }

      _availableTribes = tribes
          .where((tribe) =>
              (tribe['name']?.toString().trim().isNotEmpty ?? false) &&
              (tribe['id']?.toString().trim().isNotEmpty ?? false))
          .map((tribe) => {
                'name': tribe['name'].toString(),
                'id': tribe['id'].toString(),
                'slug': tribe['slug'] as String?,
                'members_count': tribeSelectionMembersCount(
                  tribe['members_count'] ??
                      tribe['membersCount'] ??
                      tribe['member_count'],
                ),
                'language_tag': tribe['language_tag'] as String?,
                'is_classroom': tribeIsClassroom(tribe),
              })
          .toList();
    } catch (e) {
      _loadError = e is DioException ? TransportErrorPolicy.toUserMessage(e) : e.toString();
      if (mounted && widget.tribesLoader == null) {
        ErrorHandler.showError(context, e);
      }
      _availableTribes = [];
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<String?> _registrationAgeBand() async {
    final AsyncValue<AgePolicyState> policy = ref.read(agePolicyProvider);
    if (policy.isLoading) {
      try {
        final AgePolicyState loaded = await ref.read(agePolicyProvider.future);
        return loaded.ageBand;
      } catch (_) {
        return null;
      }
    }
    return policy.asData?.value.ageBand;
  }

  Future<void> _onTribeTap(Map<String, dynamic> tribe) async {
    final String id = tribe['id']?.toString() ?? '';
    final String name = tribe['name']?.toString() ?? '';
    if (id.isEmpty) return;
    if (tribe['is_classroom'] == true) {
      await _joinClassroomTribe();
      return;
    }
    await _joinTribe(id, name);
  }

  Future<void> _joinClassroomTribe() async {
    setState(() {
      _isLoading = true;
      _joinDenied = null;
    });
    try {
      final String? ageBand = await _registrationAgeBand();
      if (!mounted) return;
      switch (classroomTribeJoinGate(ageBand)) {
        case TribeClassroomJoinGate.guardianConsent:
          setState(() => _isLoading = false);
          await Navigator.push<void>(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const ClassroomGuardianConsentPage(),
            ),
          );
          return;
        case TribeClassroomJoinGate.denied:
          setState(() {
            _joinDenied = ClassroomJoinDenied.forAgeBand(ageBand).message;
          });
          return;
        case TribeClassroomJoinGate.allowCodePath:
          setState(() => _isLoading = false);
          await ClassCodeJoinSheet.show(context);
          return;
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _joinDenied = e is ClassroomJoinDenied
              ? e.message
              : (e is DioException
                  ? TransportErrorPolicy.toUserMessage(e)
                  : 'Could not check classroom join. Try again.');
        });
        ErrorHandler.showError(context, e, customMessage: _tribeJoinErrorMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _joinTribe(String tribeId, String tribeName) async {
    final id = tribeId.toString();
    if (id.isEmpty) return;
    setState(() {
      _isLoading = true;
      _joinDenied = null;
    });
    try {
      final String? ageBand = await _registrationAgeBand();
      final tribesService = ref.read(tribesServiceProvider);
      await tribesService.joinTribe(id, ageBand: ageBand);

      final gamification = ref.read(gamificationProvider.notifier);
      await gamification.selectTribe(tribeName);

      setState(() => _currentTribeId = id);

      if (mounted) {
        showLingAfriqSuccess(context, 'Joined $tribeName tribe!');
      }
    } catch (e) {
      if (mounted) {
        if (e is ClassroomJoinDenied) {
          setState(() => _joinDenied = e.message);
        }
        ErrorHandler.showError(context, e, customMessage: _tribeJoinErrorMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String? _tribeJoinErrorMessage(dynamic e) {
    if (e is ClassroomJoinDenied) {
      return e.message;
    }
    if (e is DioException) {
      return TransportErrorPolicy.toUserMessage(e);
    }
    return null;
  }

  Widget _buildMyTribeCard(
    BuildContext context,
    String tribeName,
    bool isDark,
    ColorScheme colorScheme,
  ) {
    final matchingTribe = _availableTribes.cast<Map<String, dynamic>?>().firstWhere(
      (t) => t?['name'] == tribeName,
      orElse: () => null,
    );
    final memberCount = tribeSelectionMembersCount(matchingTribe?['members_count']);
    final tribeId = matchingTribe?['id']?.toString() ?? '';

    return Container(
      decoration: BoxDecoration(
        color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        borderRadius: PanAfricanRadius.lgBR,
        border: Border.all(color: ModernGriotColors.primary, width: 2),
        boxShadow: PanAfricanShadows.md,
      ),
      padding: EdgeInsets.all(PanAfricanSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shield_rounded, color: ModernGriotColors.primary, size: 28.sp),
              SizedBox(width: PanAfricanSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('My Tribe', style: PanAfricanTypography.labelSmall(context)),
                    Text(tribeName, style: PanAfricanTypography.titleMedium(context)),
                  ],
                ),
              ),
              if (memberCount != null)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: PanAfricanSpacing.sm,
                    vertical: PanAfricanSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: ModernGriotColors.primaryContainer,
                    borderRadius: PanAfricanRadius.roundBR,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.people_rounded, size: 14.sp, color: ModernGriotColors.onPrimaryContainer),
                      SizedBox(width: PanAfricanSpacing.xxs),
                      Text(
                        '$memberCount',
                        style: PanAfricanTypography.labelSmall(context, color: ModernGriotColors.onPrimaryContainer),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          SizedBox(height: PanAfricanSpacing.md),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  label: 'Tribe Chat',
                  button: true,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TribeChatScreenMaterial3(
                            tribeId: tribeId,
                            tribeName: tribeName,
                          ),
                        ),
                      );
                    },
                    icon: Icon(Icons.chat_bubble_outline_rounded, size: 18.sp),
                    label: const Text('Tribe Chat'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ModernGriotColors.primary,
                      side: const BorderSide(color: ModernGriotColors.primary),
                      shape: RoundedRectangleBorder(borderRadius: PanAfricanRadius.mdBR),
                    ),
                  ),
                ),
              ),
              SizedBox(width: PanAfricanSpacing.sm),
              Expanded(
                child: Semantics(
                  label: 'Tribe Leaderboard',
                  button: true,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
                      );
                    },
                    icon: Icon(Icons.leaderboard_rounded, size: 18.sp),
                    label: const Text('Leaderboard'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.panSecondary,
                      side: BorderSide(color: context.panSecondary),
                      shape: RoundedRectangleBorder(borderRadius: PanAfricanRadius.mdBR),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gamification = ref.watch(gamificationProvider.notifier);
    final currentTribe = gamification.gamification.tribe;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    
    if (_isLoading && _availableTribes.isEmpty && _loadError == null) {
      if (widget.tribesLoader != null) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }
      return const Scaffold(
        body: DynamicLoadingScreen(),
      );
    }

    if (_loadError != null && _availableTribes.isEmpty) {
      final l10n = AppLocalizations.of(context);
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'Choose Your Tribe',
            style: PanAfricanTypography.headlineMedium(context),
          ),
          leading: Semantics(
            label: 'Back',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, semanticLabel: 'Back'),
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.pop(context);
              },
            ),
          ),
        ),
        body: ResponsiveSafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(PanAfricanSpacing.lg),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 64.sp,
                    color: context.panError,
                  ),
                  SizedBox(height: PanAfricanSpacing.md),
                  Text(
                    l10n?.commonStateUnavailable ?? '',
                    textAlign: TextAlign.center,
                    style: PanAfricanTypography.bodyLarge(context),
                  ),
                  SizedBox(height: PanAfricanSpacing.sm),
                  Text(
                    l10n?.content_not_available_yet ??
                        l10n?.liarLiar089UnderReview ??
                        '',
                    textAlign: TextAlign.center,
                    style: PanAfricanTypography.bodyMedium(context),
                  ),
                  SizedBox(height: PanAfricanSpacing.lg),
                  Semantics(
                    label: l10n?.lessonRetry ?? l10n?.liarLiar089Retry ?? '',
                    button: true,
                    child: PrimaryButton(
                      text: l10n?.lessonRetry ?? l10n?.liarLiar089Retry ?? '',
                      onTap: () {
                        HapticFeedback.lightImpact();
                        _loadTribes();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    
    final tribes = _availableTribes;

    // Map tribe names to emojis
    final Map<String, String> tribeEmojis = {
      'Zulu': '🇿🇦',
      'Yoruba': '🇳🇬',
      'Igbo': '🇳🇬',
      'Hausa': '🇳🇬',
      'Swahili': '🇰🇪',
      'Amhara': '🇪🇹',
      'Xhosa': '🇿🇦',
      'Shona': '🇿🇼',
      'Twi': '🇬🇭',
      'Wolof': '🇸🇳',
      'Somali': '🇸🇴',
      'Luo': '🇰🇪',
      'Kikuyu': '🇰🇪',
      'Oromo': '🇪🇹',
      'Mandinka': '🇬🇲',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Choose Your Tribe',
          style: PanAfricanTypography.headlineMedium(context),
        ),
        leading: Semantics(
          label: 'Back',
          button: true,
          child: IconButton(
            icon: const Icon(Icons.arrow_back, semanticLabel: 'Back'),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(PanAfricanSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card with gradient
            Container(
              decoration: BoxDecoration(
                gradient: PanAfricanGradients.forest,
                borderRadius: PanAfricanRadius.lgBR,
                boxShadow: PanAfricanShadows.md,
              ),
              padding: EdgeInsets.all(PanAfricanSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.groups_rounded,
                        color: colorScheme.onPrimary,
                        size: 32.sp,
                      ),
                      SizedBox(width: PanAfricanSpacing.sm),
                      Expanded(
                        child: Text(
                          'Join a Tribe',
                          style: PanAfricanTypography.titleLarge(context, color: colorScheme.onPrimary),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: PanAfricanSpacing.sm),
                  Text(
                    'Tribes compete in leaderboards and events. '
                    'Choose the tribe that represents your heritage or interests!',
                    style: PanAfricanTypography.bodyMedium(context, color: colorScheme.onPrimary.withValues(alpha: 0.9)),
                  ),
                ],
              ),
            ),
            SizedBox(height: PanAfricanSpacing.lg),
            // My Tribe section — shown when user already belongs to a tribe
            if (currentTribe != null && currentTribe.isNotEmpty)
              _buildMyTribeCard(context, currentTribe, isDark, colorScheme),
            if (currentTribe != null && currentTribe.isNotEmpty)
              SizedBox(height: PanAfricanSpacing.lg),
            Text(
              currentTribe != null && currentTribe.isNotEmpty
                  ? 'Switch Tribe'
                  : 'Available Tribes',
              style: PanAfricanTypography.titleMedium(context),
            ),
            SizedBox(height: PanAfricanSpacing.sm),
            if (_joinDenied != null) ...[
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(PanAfricanSpacing.md),
                decoration: BoxDecoration(
                  color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
                  borderRadius: PanAfricanRadius.lgBR,
                  border: Border.all(color: context.panError),
                ),
                child: Text(
                  _joinDenied!,
                  style: PanAfricanTypography.bodyMedium(context),
                ),
              ),
              SizedBox(height: PanAfricanSpacing.sm),
            ],
            if (tribes.isEmpty)
              Container(
                padding: EdgeInsets.all(PanAfricanSpacing.lg),
                decoration: BoxDecoration(
                  color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
                  borderRadius: PanAfricanRadius.lgBR,
                  border: Border.all(
                    color: isDark
                        ? PanAfricanColors.borderDark
                        : PanAfricanColors.borderLight,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.groups_outlined,
                      color: PanAfricanColors.neutralMedium,
                      size: 28.sp,
                    ),
                    SizedBox(height: PanAfricanSpacing.sm),
                    Text(
                      'No tribes available yet',
                      style: PanAfricanTypography.titleSmall(context),
                    ),
                    SizedBox(height: PanAfricanSpacing.xxs),
                    Text(
                      'Please refresh once the server is reachable.',
                      textAlign: TextAlign.center,
                      style: PanAfricanTypography.bodySmall(context),
                    ),
                  ],
                ),
              ),
            ...tribes.map((tribe) {
              final isSelected = currentTribe == tribe['name'] || _currentTribeId == tribe['id'];
              final bool isClassroom = tribe['is_classroom'] == true;
              return Semantics(
                label: isClassroom
                    ? '${tribe['name']} classroom. Join with a class code'
                    : '${tribe['name']} tribe. ${isSelected ? 'Joined' : 'Tap to join'}',
                button: !_isLoading,
                child: GestureDetector(
                onTap: _isLoading
                    ? null
                    : () {
                        HapticFeedback.lightImpact();
                        _onTribeTap(tribe);
                      },
                child: Container(
                  margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
                  decoration: BoxDecoration(
                    color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
                    borderRadius: PanAfricanRadius.lgBR,
                    border: Border.all(
                      color: isSelected
                          ? context.panSuccess
                          : (isDark ? PanAfricanColors.borderDark : PanAfricanColors.borderLight),
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: isSelected ? PanAfricanShadows.md : PanAfricanShadows.sm,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(PanAfricanSpacing.md),
                    child: Row(
                      children: [
                        Container(
                          width: 48.w,
                          height: 48.w,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? context.panSuccess.withValues(alpha: 0.15)
                                : ModernGriotColors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              tribeEmojis[tribe['name']] ?? '🏛️',
                              style: TextStyle(fontSize: 24.sp),
                            ),
                          ),
                        ),
                        SizedBox(width: PanAfricanSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tribe['name'],
                                style: PanAfricanTypography.titleSmall(
                                  context,
                                  color: isSelected ? context.panSuccess : null,
                                ),
                              ),
                              SizedBox(height: PanAfricanSpacing.xxxs),
                              Text(
                                isClassroom
                                    ? 'Join with a class code'
                                    : 'Join the ${tribe['name']} tribe',
                                style: PanAfricanTypography.bodySmall(context),
                              ),
                              if (tribeSelectionMembersCount(
                                    tribe['members_count'],
                                  ) !=
                                  null) ...[
                                SizedBox(height: PanAfricanSpacing.xxxs),
                                Text(
                                  '${tribeSelectionMembersCount(tribe['members_count'])}',
                                  style: PanAfricanTypography.bodySmall(context),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (isSelected)
                          Container(
                            padding: EdgeInsets.all(PanAfricanSpacing.xxs),
                            decoration: BoxDecoration(
                              color: context.panSuccess.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_circle_rounded,
                              color: context.panSuccess,
                              size: 24.sp,
                            ),
                          )
                        else if (_isLoading)
                          SizedBox(
                            width: 24.w,
                            height: 24.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: ModernGriotColors.primary,
                            ),
                          )
                        else
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16.sp,
                            color: PanAfricanColors.neutralMedium,
                            semanticLabel: 'Join',
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

