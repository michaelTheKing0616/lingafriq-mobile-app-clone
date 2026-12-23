import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/age_policy_provider.dart';
import 'package:lingafriq/providers/chat_socket_provider.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/services/chat/dm_safety_policy.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/widgets/error_boundary.dart';
import 'package:lingafriq/widgets/animations/smooth_transitions.dart';
import 'package:lingafriq/utils/error_handler.dart' hide ErrorBoundary;
import 'package:lingafriq/utils/performance_utils.dart';
import 'package:lingafriq/screens/chat/private_chat_list_screen.dart';
import 'package:lingafriq/screens/chat/private_chat_screen.dart';
import 'package:lingafriq/models/private_chat_contact.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/widgets/error_state_widget.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

class UserConnectionsScreen extends ConsumerStatefulWidget {
  const UserConnectionsScreen({super.key});

  @override
  ConsumerState<UserConnectionsScreen> createState() => _UserConnectionsScreenState();
}

class _UserConnectionsScreenState extends ConsumerState<UserConnectionsScreen> {
  String _searchQuery = '';
  late final Debouncer _searchDebouncer;
  bool _isLoading = true;
  bool _loadFailed = false;
  List<Map<String, dynamic>> _connections = const [];

  @override
  void initState() {
    super.initState();
    _searchDebouncer = Debouncer(delay: const Duration(milliseconds: 500));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeSocket();
      _loadConnections();
    });
  }

  @override
  void dispose() {
    _searchDebouncer.dispose();
    super.dispose();
  }

  void _initializeSocket() {
    try {
      final user = ref.read(userProvider);
      if (user != null) {
        ref.read(socketProvider.notifier).connect(
          user.id.toString(),
          user.username,
        );
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showError(context, e);
      }
    }
  }

  Future<void> _loadConnections() async {
    setState(() {
      _isLoading = true;
      _loadFailed = false;
    });
    try {
      final response = await ApiService.get(
        ApiContract.url(ApiContract.social.connections),
      );
      if (response.statusCode == null ||
          response.statusCode! < 200 ||
          response.statusCode! >= 300 ||
          response.data == null) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _loadFailed = true;
          _connections = const [];
        });
        return;
      }
      final parsed = _parseStoredConnections(response.data);
      if (parsed == null) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _loadFailed = true;
          _connections = const [];
        });
        return;
      }
      if (!mounted) return;
      setState(() {
        _connections = parsed;
        _isLoading = false;
        _loadFailed = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadFailed = true;
        _connections = const [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ErrorBoundary(
      errorMessage: 'Unable to load user connections. Please check your connection and try again.',
      onRetry: () {
        setState(() {});
        _initializeSocket();
        _loadConnections();
      },
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final isConnected = ref.watch(socketProvider.notifier).isConnected;
    final currentUser = ref.watch(userProvider);
    final isDark = context.isDarkMode;

    // Ensure socket is initialized if user is available
    if (currentUser != null && !isConnected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _initializeSocket();
      });
    }

    final filteredUsers = _connections.where((user) {
      final label = _storedPersonLabel(user);
      if (label == null) return false;
      if (_searchQuery.isEmpty) return true;
      final userId = (user['id'] ?? user['userId'] ?? '').toString().toLowerCase();
      final query = _searchQuery.toLowerCase();
      return label.toLowerCase().contains(query) || userId.contains(query);
    }).toList();
    final storedOnlineCount =
        filteredUsers.where((user) => _storedOnlineFlag(user) == true).length;

    return Scaffold(
      backgroundColor: isDark ? PanAfricanColors.backgroundDark : PanAfricanColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Connect with Learners'),
        backgroundColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
        foregroundColor: isDark ? PanAfricanColors.textPrimaryDark : PanAfricanColors.textPrimary,
        elevation: 0,
        leading: Semantics(
          label: 'Back',
          button: true,
          child: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? PanAfricanColors.textPrimaryDark : PanAfricanColors.textPrimary, semanticLabel: 'Back'),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
        ),
        ),
        actions: [
          Semantics(
            label: 'Open private chats list',
            button: true,
            child: IconButton(
            icon: const Icon(Icons.lock_outline, semanticLabel: 'Private chats'),
            tooltip: 'Private chats',
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                SmoothPageRoute(
                  child: const PrivateChatListScreen(),
                ),
              );
            },
          ),
          )
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            color: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
            child: Semantics(
              label: 'Search users',
              hint: 'Search by username or name',
              textField: true,
              child: TextField(
              onChanged: (value) {
                _searchDebouncer.run(() {
                  setState(() {
                    _searchQuery = value;
                  });
                });
              },
              decoration: InputDecoration(
                hintText: 'Search users...',
                prefixIcon: const Icon(Icons.search, color: PanAfricanColors.textSecondary),
                border: OutlineInputBorder(
                  borderRadius: PanAfricanRadius.lgBR,
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
                contentPadding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.md, vertical: PanAfricanSpacing.sm),
              ),
              style: PanAfricanTypography.bodyMedium(context),
            ),
            ),
          ),
          
          // Connection Status
          Container(
            padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.md, vertical: PanAfricanSpacing.sm),
            color: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
            child: Row(
              children: [
                Container(
                  width: 8.w,
                  height: 8.w,
                  decoration: BoxDecoration(
                    color: isConnected ? context.panSuccess : context.panError,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: PanAfricanSpacing.sm),
                Text(
                  !isConnected
                      ? 'Connecting...'
                      : storedOnlineCount > 0
                          ? '$storedOnlineCount users online'
                          : 'Connected',
                  style: PanAfricanTypography.labelLarge(context).copyWith(
                    color: PanAfricanColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          // Users List
          Expanded(
            child: currentUser == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person_off,
                          size: 56.w,
                          color: PanAfricanColors.textSecondary,
                        ),
                        SizedBox(height: PanAfricanSpacing.md),
                        Text(
                          'Please log in to connect with users',
                          style: PanAfricanTypography.bodyMedium(context).copyWith(
                            color: PanAfricanColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                : _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _loadFailed
                    ? AppErrorState(onRetry: _loadConnections)
                    : filteredUsers.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.people_outline,
                                  size: 56.w,
                                  color: PanAfricanColors.textSecondary,
                                ),
                                SizedBox(height: PanAfricanSpacing.md),
                                Text(
                                  _searchQuery.isEmpty
                                      ? 'No connections yet'
                                      : 'No users found',
                                  style: PanAfricanTypography.bodyMedium(context).copyWith(
                                    color: PanAfricanColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : OptimizedListView(
                            padding: EdgeInsets.all(PanAfricanSpacing.md),
                            itemCount: filteredUsers.length,
                            itemExtent: 80.h,
                            itemBuilder: (context, index) {
                              final user = filteredUsers[index];
                              final isCurrentUser = user['userId'] == currentUser.id.toString();
                              if (isCurrentUser) return const SizedBox.shrink();
                              return _buildUserCard(context, user, isDark);
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(BuildContext context, Map<String, dynamic> userData, bool isDark) {
    final username = _storedPersonLabel(userData);
    if (username == null) {
      return const SizedBox.shrink();
    }
    final isOnline = _storedOnlineFlag(userData);
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
      decoration: BoxDecoration(
        color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        borderRadius: PanAfricanRadius.lgBR,
        boxShadow: PanAfricanShadows.sm,
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(
          horizontal: PanAfricanSpacing.md,
          vertical: PanAfricanSpacing.xs,
        ),
        leading: Stack(
          children: [
            CircleAvatar(
              radius: 24.w,
              backgroundColor: ModernGriotColors.primary,
              child: Text(
                username[0].toUpperCase(),
                style: TextStyle(
                  color: colorScheme.onPrimary,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (isOnline == true)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: context.panSuccess,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
        title: Text(
          username,
          style: PanAfricanTypography.titleMedium(context).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: isOnline == null
            ? null
            : Text(
                isOnline ? 'Online' : 'Offline',
                style: PanAfricanTypography.labelLarge(context).copyWith(
                  color: isOnline ? context.panSuccess : PanAfricanColors.textSecondary,
                ),
              ),
        trailing: Semantics(
          label: 'Start private chat with $username',
          button: true,
          child: IconButton(
          icon: const Icon(Icons.chat_bubble_outline_rounded, color: ModernGriotColors.primary, semanticLabel: 'Message'),
          onPressed: () {
            HapticFeedback.lightImpact();
            final contactMap = Map<String, dynamic>.from(userData);
            contactMap['username'] = username;
            final contact = PrivateChatContact.fromOnlineMap(contactMap);
            if (contact.id < 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('This user is not ready for private chats yet.'),
                ),
              );
              return;
            }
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
        ),
      ),
    );
  }
}

String? _storedNonEmpty(Object? raw) {
  final value = raw?.toString().trim() ?? '';
  if (value.isEmpty || value == 'null') return null;
  return value;
}

bool? _storedOnlineFlag(Map<String, dynamic> data) {
  final camel = data['isOnline'];
  if (camel is bool) return camel;
  final snake = data['is_online'];
  if (snake is bool) return snake;
  return null;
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
  final nested = data['user'] ?? data['friend'] ?? data['connectedUser'];
  if (nested is Map) {
    return _storedPersonLabel(Map<String, dynamic>.from(nested));
  }
  return null;
}

Map<String, dynamic> _flattenConnection(Map<String, dynamic> row) {
  final nested = row['user'] ?? row['friend'] ?? row['connectedUser'];
  if (nested is Map) {
    return <String, dynamic>{
      ...Map<String, dynamic>.from(nested),
      ...row,
    };
  }
  return row;
}

List<Map<String, dynamic>>? _parseStoredConnections(Object? raw) {
  Object? list = raw;
  if (raw is Map) {
    if (raw['connections'] is List) {
      list = raw['connections'];
    } else if (raw['data'] is List) {
      list = raw['data'];
    } else if (raw['users'] is List) {
      list = raw['users'];
    } else {
      return null;
    }
  }
  if (list is! List) return null;
  return list
      .whereType<Map>()
      .map((entry) => _flattenConnection(Map<String, dynamic>.from(entry)))
      .toList();
}


