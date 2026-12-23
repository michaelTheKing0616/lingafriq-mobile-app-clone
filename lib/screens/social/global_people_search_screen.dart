import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/models/private_chat_contact.dart';
import 'package:lingafriq/providers/age_policy_provider.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/screens/chat/private_chat_screen.dart';
import 'package:lingafriq/services/chat/dm_safety_policy.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/widgets/empty_state_widget.dart';
import 'package:lingafriq/widgets/error_state_widget.dart';
import 'package:lingafriq/widgets/skeleton_loader.dart';
import 'package:lingafriq/utils/performance_utils.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/widgets/animations/smooth_transitions.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

class GlobalPeopleSearchScreen extends ConsumerStatefulWidget {
  const GlobalPeopleSearchScreen({super.key});

  @override
  ConsumerState<GlobalPeopleSearchScreen> createState() =>
      _GlobalPeopleSearchScreenState();
}

class _GlobalPeopleSearchScreenState
    extends ConsumerState<GlobalPeopleSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _searchDebouncer = Debouncer(delay: const Duration(milliseconds: 300));
  bool _isLoading = false;
  String? _error;
  List<PrivateChatContact> _results = const [];

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebouncer.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _results = const [];
        _error = null;
      });
      return;
    }

    // We support both "@handle" and raw handle searches.
    final handle = trimmed.startsWith('@') ? trimmed.substring(1) : trimmed;
    if (handle.length < 2) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ApiService.get(
        ApiContract.url(ApiContract.accounts.usersSearch),
        queryParameters: {
          'handle': handle,
          'q': handle,
        },
      );
      if (response.statusCode == null ||
          response.statusCode! < 200 ||
          response.statusCode! >= 300) {
        setState(() {
          _isLoading = false;
          _results = const [];
          _error = 'Something went wrong. Please try again.';
        });
        return;
      }
      final parsed = _parseSearchHits(response.data);
      if (parsed == null) {
        setState(() {
          _isLoading = false;
          _results = const [];
          _error = 'Something went wrong. Please try again.';
        });
        return;
      }
      setState(() {
        _results = parsed
            .where((m) {
              if (_storedPersonLabel(m) == null) return false;
              // Adult discovery only: missing or non-adult stored age stays hidden.
              return dmAgeBandFromMap(m) == DmAgeBand.adult;
            })
            .map<PrivateChatContact>((m) => PrivateChatContact(
                  id: (m['id'] as num?)?.toInt() ??
                      int.tryParse(m['id']?.toString() ?? '') ??
                      -1,
                  username: _storedPersonLabel(m)!,
                  email: _storedNonEmpty(m['email']),
                  avatarUrl: _storedNonEmpty(m['avatar'] ?? m['avater']),
                  language: _storedNonEmpty(
                    m['learningLanguage'] ??
                        m['learning_language'] ??
                        m['language'],
                  ),
                  ageBand: dmAgeBandFromMap(m),
                ))
            .toList();
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _results = const [];
        _error = 'Something went wrong. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? PanAfricanColors.backgroundDark : PanAfricanColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Find People'),
        backgroundColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
        foregroundColor: isDark ? PanAfricanColors.textPrimaryDark : PanAfricanColors.textPrimary,
        elevation: 0,
        leading: Semantics(
          label: 'Back',
          button: true,
          child: IconButton(
          icon: const Icon(Icons.arrow_back, semanticLabel: 'Back'),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
        ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
                borderRadius: PanAfricanRadius.lgBR,
                boxShadow: PanAfricanShadows.sm,
              ),
              child: Semantics(
                label: 'Search people by handle',
                hint: 'Type @username to find users',
                textField: true,
                child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  _searchDebouncer.run(() => _runSearch(value));
                },
                decoration: InputDecoration(
                  hintText: 'Search by @handle...',
                  hintStyle: PanAfricanTypography.bodyMedium(context).copyWith(
                    color: PanAfricanColors.textSecondary,
                  ),
                  prefixIcon: const Icon(Icons.alternate_email_rounded, color: ModernGriotColors.primary),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: PanAfricanSpacing.md,
                    vertical: PanAfricanSpacing.sm,
                  ),
                ),
                style: PanAfricanTypography.bodyMedium(context),
              ),
              ),
            ),
          ),
          Expanded(
            child: _error != null
                ? AppErrorState(
                    message: _error!,
                    onRetry: () => _runSearch(_searchController.text.trim()),
                  )
                : _isLoading
                    ? ListView.builder(
                        padding: EdgeInsets.symmetric(
                          horizontal: PanAfricanSpacing.md,
                          vertical: PanAfricanSpacing.sm,
                        ),
                        itemCount: 5,
                        itemBuilder: (_, __) => const SkeletonListCard(),
                      )
                    : _results.isEmpty
                        ? const AppEmptyState(
                            icon: Icons.people_outline_rounded,
                            title: 'No contacts found',
                            subtitle:
                                'Search for friends, classmates, or teachers by @handle.',
                          )
                        : OptimizedListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: PanAfricanSpacing.md,
                      vertical: PanAfricanSpacing.sm,
                    ),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final contact = _results[index];
                      return _buildResultTile(context, contact, isDark);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultTile(
    BuildContext context,
    PrivateChatContact contact,
    bool isDark,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
      decoration: BoxDecoration(
        color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        borderRadius: PanAfricanRadius.lgBR,
        boxShadow: PanAfricanShadows.sm,
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(PanAfricanSpacing.md),
        leading: CircleAvatar(
          radius: 24.w,
          backgroundColor: ModernGriotColors.primary,
          child: Text(
            contact.username.isNotEmpty
                ? contact.username[0].toUpperCase()
                : '',
            style: TextStyle(
              color: colorScheme.onPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
            ),
          ),
        ),
        title: Text(
          contact.username,
          style: PanAfricanTypography.titleMedium(context).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          [
            if (contact.email != null) contact.email!,
            if (contact.language != null) contact.language!,
          ].join(' • '),
          style: PanAfricanTypography.bodyMedium(context).copyWith(
            color: PanAfricanColors.textSecondary,
          ),
        ),
        trailing: const Icon(
          Icons.chat_bubble_outline_rounded,
          color: ModernGriotColors.primary,
        ),
        onTap: () {
          HapticFeedback.lightImpact();
          final String? viewerBand =
              ref.read(agePolicyProvider).value?.ageBand ??
              ref.read(onboardingProvider.notifier).registrationAgeBand ??
              ref.read(onboardingProvider).ageCategory;
          if (!mayOfferDirectMessage(
            viewer: dmAgeBandFromRaw(viewerBand),
            peer: contact.ageBand,
          )) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Direct messages are only available with people confirmed as adults.',
                ),
              ),
            );
            return;
          }
          Navigator.push(
            context,
            SmoothPageRoute(
              child: PrivateChatScreen(contact: contact),
            ),
          );
        },
      ),
    );
  }
}

String? _storedNonEmpty(Object? raw) {
  final value = raw?.toString().trim() ?? '';
  if (value.isEmpty || value == 'null') return null;
  return value;
}

String? _storedPersonLabel(Map<String, dynamic> data) {
  for (final key in <String>[
    'username',
    'displayName',
    'display_name',
    'global_id',
    'globalId',
  ]) {
    final value = _storedNonEmpty(data[key]);
    if (value != null) return value;
  }
  return null;
}

List<Map<String, dynamic>>? _parseSearchHits(Object? raw) {
  Object? list = raw;
  if (raw is Map) {
    if (raw['data'] is List) {
      list = raw['data'];
    } else if (raw['result'] is List) {
      list = raw['result'];
    } else if (raw['users'] is List) {
      list = raw['users'];
    } else {
      return null;
    }
  }
  if (list is! List) return null;
  return list
      .whereType<Map>()
      .map((entry) => Map<String, dynamic>.from(entry))
      .toList();
}


