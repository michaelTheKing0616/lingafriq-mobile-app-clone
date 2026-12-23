import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../l10n/l10n_of.dart';
import '../../providers/dio_provider.dart';
import '../../utils/error_handler.dart';
import '../../utils/pan_african_design_system.dart';
import '../../config/api_contract.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

class CreateFriendQuestScreen extends HookConsumerWidget {
  const CreateFriendQuestScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dio = ref.read(client);

    final selectedQuestType = useState<String?>('complete_lessons');
    final targetController = useTextEditingController(text: '10');
    final selectedFriends = useState<Set<String>>({});
    final selectedDuration = useState<int>(7);
    final friends = useState<List<Map<String, dynamic>>>([]);
    final isLoadingFriends = useState<bool>(true);
    final friendsLoadFailed = useState<bool>(false);
    final isCreating = useState<bool>(false);

    Future<void> loadFriends() async {
      isLoadingFriends.value = true;
      friendsLoadFailed.value = false;
      try {
        final response = await dio.get(
          ApiContract.url(ApiContract.social.connections),
          queryParameters: {'status': 'accepted'},
        );

        final parsed = _parseStoredCreateFriends(response.statusCode, response.data);
        if (parsed == null) {
          friends.value = [];
          friendsLoadFailed.value = true;
        } else {
          friends.value = parsed;
          friendsLoadFailed.value = false;
        }
      } catch (_) {
        friends.value = [];
        friendsLoadFailed.value = true;
      } finally {
        isLoadingFriends.value = false;
      }
    }

    useEffect(() {
      loadFriends();
      return null;
    }, []);

    Future<void> createQuest() async {
      if (selectedQuestType.value == null) {
        ErrorHandler.showError(context, 'Please select a quest type');
        return;
      }

      final target = int.tryParse(targetController.text);
      if (target == null || target <= 0) {
        ErrorHandler.showError(context, 'Please enter a valid target number');
        return;
      }

      if (selectedFriends.value.isEmpty) {
        ErrorHandler.showError(context, 'Please select at least one friend');
        return;
      }

      try {
        isCreating.value = true;
        final response = await dio.post(
          ApiContract.url(ApiContract.social.friendQuests),
          data: {
            'questType': selectedQuestType.value,
            'target': target,
            'friendIds': selectedFriends.value.toList(),
            'durationDays': selectedDuration.value,
          },
        );

        final payload = _asStringKeyedMap(response.data);
        if (response.statusCode == 201 && payload != null && payload['success'] == true) {
          HapticFeedback.mediumImpact();
          if (context.mounted) {
            Navigator.of(context).pop(true);
          }
        } else if (context.mounted) {
          final errorText = payload == null ? null : _storedText(payload['error']);
          ErrorHandler.showError(context, errorText ?? 'Failed to create quest');
        }
      } catch (e) {
        if (context.mounted) {
          ErrorHandler.showError(context, e);
        }
      } finally {
        isCreating.value = false;
      }
    }

    return Scaffold(
      backgroundColor: isDark ? PanAfricanColors.backgroundDark : PanAfricanColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Create Friend Quest'),
        backgroundColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
        foregroundColor: isDark ? PanAfricanColors.textPrimaryDark : PanAfricanColors.textPrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(PanAfricanSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildQuestTypeSelector(
              context,
              selectedQuestType,
              isDark,
            ),
            SizedBox(height: PanAfricanSpacing.lg),
            _buildTargetInput(
              context,
              targetController,
              selectedQuestType.value ?? '',
              isDark,
            ),
            SizedBox(height: PanAfricanSpacing.lg),
            _buildDurationSelector(
              context,
              selectedDuration,
              isDark,
            ),
            SizedBox(height: PanAfricanSpacing.lg),
            _buildFriendsSelector(
              context,
              selectedFriends,
              friends.value,
              isLoadingFriends.value,
              friendsLoadFailed.value,
              isDark,
              loadFriends,
            ),
            SizedBox(height: PanAfricanSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isCreating.value ? null : createQuest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ModernGriotColors.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  padding: EdgeInsets.symmetric(vertical: PanAfricanSpacing.md),
                  shape: RoundedRectangleBorder(
                    borderRadius: PanAfricanRadius.lgBR,
                  ),
                ),
                child: isCreating.value
                    ? SizedBox(
                        height: 20.h,
                        width: 20.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.onPrimary),
                        ),
                      )
                    : Text(
                        'Create Quest',
                        style: PanAfricanTypography.titleMedium(context).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestTypeSelector(
    BuildContext context,
    ValueNotifier<String?> selectedType,
    bool isDark,
  ) {
    final questTypes = [
      {
        'type': 'complete_lessons',
        'label': 'Complete Lessons Together',
        'icon': Icons.school,
        'description': 'Complete a certain number of lessons together',
      },
      {
        'type': 'earn_xp',
        'label': 'Earn XP Together',
        'icon': Icons.stars,
        'description': 'Earn a certain amount of XP together',
      },
      {
        'type': 'practice_days',
        'label': 'Practice Daily Together',
        'icon': Icons.calendar_today,
        'description': 'Practice for a certain number of days together',
      },
      {
        'type': 'vocabulary_review',
        'label': 'Review Vocabulary Together',
        'icon': Icons.book,
        'description': 'Review a certain number of vocabulary words together',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quest Type',
          style: PanAfricanTypography.titleLarge(context).copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: PanAfricanSpacing.md),
        ...questTypes.map((type) => Container(
              margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
              decoration: BoxDecoration(
                color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
                borderRadius: PanAfricanRadius.lgBR,
                border: Border.all(
                  color: selectedType.value == type['type']
                      ? ModernGriotColors.primary
                      : Colors.transparent,
                  width: 2,
                ),
                boxShadow: PanAfricanShadows.sm,
              ),
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  selectedType.value = type['type'] as String;
                },
                borderRadius: PanAfricanRadius.lgBR,
                child: Padding(
                  padding: EdgeInsets.all(PanAfricanSpacing.md),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(PanAfricanSpacing.sm),
                        decoration: BoxDecoration(
                          color: ModernGriotColors.primary.withValues(alpha: 0.1),
                          borderRadius: PanAfricanRadius.mdBR,
                        ),
                        child: Icon(
                          type['icon'] as IconData,
                          color: ModernGriotColors.primary,
                          size: 24.sp,
                        ),
                      ),
                      SizedBox(width: PanAfricanSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              type['label'] as String,
                              style: PanAfricanTypography.titleMedium(context).copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: PanAfricanSpacing.xs),
                            Text(
                              type['description'] as String,
                              style: PanAfricanTypography.bodySmall(context).copyWith(
                                color: PanAfricanColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (selectedType.value == type['type'])
                        Icon(
                          Icons.check_circle,
                          color: ModernGriotColors.primary,
                          size: 24.sp,
                        ),
                    ],
                  ),
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildTargetInput(
    BuildContext context,
    TextEditingController controller,
    String questType,
    bool isDark,
  ) {
    String hintText;
    switch (questType) {
      case 'complete_lessons':
        hintText = 'Number of lessons';
        break;
      case 'earn_xp':
        hintText = 'Amount of XP';
        break;
      case 'practice_days':
        hintText = 'Number of days';
        break;
      case 'vocabulary_review':
        hintText = 'Number of words';
        break;
      default:
        hintText = 'Target amount';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Target',
          style: PanAfricanTypography.titleLarge(context).copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: PanAfricanSpacing.md),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: hintText,
            filled: true,
            fillColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
            border: OutlineInputBorder(
              borderRadius: PanAfricanRadius.lgBR,
              borderSide: BorderSide.none,
            ),
            contentPadding: EdgeInsets.all(PanAfricanSpacing.md),
          ),
          style: PanAfricanTypography.bodyLarge(context),
        ),
      ],
    );
  }

  Widget _buildDurationSelector(
    BuildContext context,
    ValueNotifier<int> selectedDuration,
    bool isDark,
  ) {
    final durations = [
      {'days': 3, 'label': '3 days'},
      {'days': 7, 'label': '1 week'},
      {'days': 14, 'label': '2 weeks'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Duration',
          style: PanAfricanTypography.titleLarge(context).copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: PanAfricanSpacing.md),
        Row(
          children: durations.map((duration) {
            final days = duration['days'] as int;
            final isSelected = selectedDuration.value == days;
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(
                  right: duration == durations.last ? 0 : PanAfricanSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? ModernGriotColors.primary
                      : (isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight),
                  borderRadius: PanAfricanRadius.lgBR,
                  border: Border.all(
                    color: isSelected ? ModernGriotColors.primary : Colors.transparent,
                    width: 2,
                  ),
                  boxShadow: PanAfricanShadows.sm,
                ),
                child: InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    selectedDuration.value = days;
                  },
                  borderRadius: PanAfricanRadius.lgBR,
                  child: Padding(
                    padding: EdgeInsets.all(PanAfricanSpacing.md),
                    child: Text(
                      duration['label'] as String,
                      textAlign: TextAlign.center,
                      style: PanAfricanTypography.bodyMedium(context).copyWith(
                        color: isSelected ? Colors.white : null,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFriendsSelector(
    BuildContext context,
    ValueNotifier<Set<String>> selectedFriends,
    List<Map<String, dynamic>> friends,
    bool isLoading,
    bool loadFailed,
    bool isDark,
    VoidCallback onRefresh,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Invite Friends',
              style: PanAfricanTypography.titleLarge(context).copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (selectedFriends.value.isNotEmpty)
              Text(
                '${selectedFriends.value.length} selected',
                style: PanAfricanTypography.bodySmall(context).copyWith(
                  color: ModernGriotColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        SizedBox(height: PanAfricanSpacing.md),
        if (isLoading)
          Center(
            child: Padding(
              padding: EdgeInsets.all(PanAfricanSpacing.xl),
              child: const CircularProgressIndicator(color: ModernGriotColors.primary),
            ),
          )
        else if (loadFailed)
          _buildFriendsLoadError(context, onRefresh)
        else if (friends.isEmpty)
          Container(
            padding: EdgeInsets.all(PanAfricanSpacing.lg),
            decoration: BoxDecoration(
              color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
              borderRadius: PanAfricanRadius.lgBR,
            ),
            child: Column(
              children: [
                Icon(
                  Icons.people_outline,
                  size: 48.sp,
                  color: PanAfricanColors.textSecondary,
                ),
                SizedBox(height: PanAfricanSpacing.md),
                Text(
                  'No friends yet',
                  style: PanAfricanTypography.bodyMedium(context).copyWith(
                    color: PanAfricanColors.textSecondary,
                  ),
                ),
                SizedBox(height: PanAfricanSpacing.sm),
                Text(
                  'Add friends to invite them to quests',
                  textAlign: TextAlign.center,
                  style: PanAfricanTypography.bodySmall(context).copyWith(
                    color: PanAfricanColors.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          ...friends.map((friend) {
            final display = _storedPersonDisplay(friend);
            final friendId = _storedText(friend['id']);
            if (display == null || friendId == null) {
              return const SizedBox.shrink();
            }
            final username = _storedText(friend['username']);
            final isSelected = selectedFriends.value.contains(friendId);
            return Container(
              margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
              decoration: BoxDecoration(
                color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
                borderRadius: PanAfricanRadius.lgBR,
                border: Border.all(
                  color: isSelected ? ModernGriotColors.primary : Colors.transparent,
                  width: 2,
                ),
                boxShadow: PanAfricanShadows.sm,
              ),
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  final newSet = Set<String>.from(selectedFriends.value);
                  if (isSelected) {
                    newSet.remove(friendId);
                  } else {
                    newSet.add(friendId);
                  }
                  selectedFriends.value = newSet;
                },
                borderRadius: PanAfricanRadius.lgBR,
                child: Padding(
                  padding: EdgeInsets.all(PanAfricanSpacing.md),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24.w,
                        backgroundColor: ModernGriotColors.primary,
                        child: Text(
                          display[0].toUpperCase(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(width: PanAfricanSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              display,
                              style: PanAfricanTypography.titleMedium(context).copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (username != null)
                              Text(
                                '@$username',
                                style: PanAfricanTypography.bodySmall(context).copyWith(
                                  color: PanAfricanColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          Icons.check_circle,
                          color: ModernGriotColors.primary,
                          size: 24.sp,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildFriendsLoadError(BuildContext context, VoidCallback onRetry) {
    final l10n = l10nOf(context);
    return Container(
      padding: EdgeInsets.all(PanAfricanSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? PanAfricanColors.cardDark
            : PanAfricanColors.cardLight,
        borderRadius: PanAfricanRadius.lgBR,
      ),
      child: Column(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 48.sp,
            color: context.panError,
          ),
          SizedBox(height: PanAfricanSpacing.md),
          Text(
            l10n.errorOccurred,
            textAlign: TextAlign.center,
            style: PanAfricanTypography.bodyMedium(context).copyWith(
              color: PanAfricanColors.textSecondary,
            ),
          ),
          SizedBox(height: PanAfricanSpacing.sm),
          OutlinedButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              onRetry();
            },
            child: Text(l10n.tryAgain),
          ),
        ],
      ),
    );
  }
}

String? _storedText(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  if (text.isEmpty) return null;
  return text;
}

Map<String, dynamic>? _asStringKeyedMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, val) => MapEntry(key.toString(), val));
  }
  return null;
}

String? _storedPersonDisplay(Map<dynamic, dynamic> person) {
  final name = _storedText(person['name']);
  if (name != null) return name;

  final first = _storedText(person['first_name'] ?? person['firstName']);
  final last = _storedText(person['last_name'] ?? person['lastName']);
  if (first != null || last != null) {
    return <String>[
      if (first != null) first,
      if (last != null) last,
    ].join(' ');
  }

  final username = _storedText(person['username']);
  if (username != null) return username;
  return _storedText(person['id'] ?? person['_id']);
}

List<Map<String, dynamic>>? _parseStoredCreateFriends(int? statusCode, dynamic data) {
  if (statusCode != 200) return null;
  final payload = _asStringKeyedMap(data);
  if (payload == null) return null;
  if (payload['success'] != true) return null;
  final raw = payload['data'];
  if (raw is! List) return null;

  final friends = <Map<String, dynamic>>[];
  for (final item in raw) {
    final conn = _asStringKeyedMap(item);
    if (conn == null) continue;
    final connectedUser = _asStringKeyedMap(conn['connected_user_id']) ?? conn;
    final id = _storedText(connectedUser['_id'] ?? connectedUser['id'] ?? conn['id']);
    final mapped = <String, dynamic>{
      'id': id,
      'username': _storedText(connectedUser['username']),
      'name': _storedText(connectedUser['name']) ??
          _joinedName(connectedUser['first_name'], connectedUser['last_name']),
      'first_name': connectedUser['first_name'],
      'last_name': connectedUser['last_name'],
      'avatar': connectedUser['avater'] ?? connectedUser['avatar'],
    };
    if (_storedPersonDisplay(mapped) == null || id == null) continue;
    friends.add(mapped);
  }
  return friends;
}

String? _joinedName(dynamic firstName, dynamic lastName) {
  final first = _storedText(firstName);
  final last = _storedText(lastName);
  if (first == null && last == null) return null;
  return <String>[
    if (first != null) first,
    if (last != null) last,
  ].join(' ');
}
