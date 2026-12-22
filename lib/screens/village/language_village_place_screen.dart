import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
import 'package:lingafriq/screens/ai_chat/polie_workspace_screen.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';
import 'package:lingafriq/widgets/griot/griot_widgets.dart';

/// Village "places" (Griot Stage, Market, etc.) implemented as focused Polie modes.
///
/// This avoids routing users back to the Polie mode selection screen and ensures
/// each village node has a distinct learning experience.
class LanguageVillagePlaceScreen extends ConsumerStatefulWidget {
  const LanguageVillagePlaceScreen({super.key});

  @override
  ConsumerState<LanguageVillagePlaceScreen> createState() =>
      _LanguageVillagePlaceScreenState();
}

class _LanguageVillagePlaceScreenState
    extends ConsumerState<LanguageVillagePlaceScreen> {
  bool _loading = true;
  String? _placeName;
  String? _languageDisplayName;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPlace());
  }

  void _loadPlace() {
    if (!mounted) return;
    final args = ModalRoute.of(context)?.settings.arguments;
    final map = args is Map ? args : const <String, dynamic>{};

    final placeName = (map['placeName'] ?? '').toString().trim();
    final languageDisplayName = _nonEmpty(
      map['languageDisplayName'] ?? map['language'] ?? map['languageName'],
    );
    final languageCode = _nonEmpty(map['languageCode'] ?? map['code']);
    final resolvedLanguage = languageDisplayName ?? languageCode;

    setState(() {
      _loading = false;
      _placeName = placeName.isEmpty ? null : placeName;
      _languageDisplayName = resolvedLanguage;
    });
  }

  String? _nonEmpty(dynamic value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return null;
    return text;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) {
      return const GriotScaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final language = _languageDisplayName;
    if (language == null || language.isEmpty) {
      return GriotScaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              children: [
                SizedBox(height: 8.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: () => Navigator.maybePop(context),
                    child: Icon(Icons.arrow_back_rounded, size: 24.sp),
                  ),
                ),
                const Spacer(),
                Icon(Icons.holiday_village_outlined,
                    size: 48.sp, color: ModernGriotColors.onSurfaceVariant),
                SizedBox(height: 16.h),
                Text(
                  l10n?.commonStateUnavailable ?? '',
                  style: ModernGriotTypography.titleMedium(),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  l10n?.content_not_available_yet ?? '',
                  style: ModernGriotTypography.bodySmall(
                    color: ModernGriotColors.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20.h),
                FilledButton.icon(
                  onPressed: _loadPlace,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n?.lessonRetry ?? ''),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      );
    }

    final resolved = _resolvePlace(_placeName ?? '');
    return PolieWorkspaceScreen(
      sourceLanguage: 'English',
      targetLanguage: language,
      initialMode: resolved.mode,
      initialRoleplayScene: resolved.scene,
    );
  }

  _VillagePlaceConfig _resolvePlace(String placeName) {
    switch (placeName) {
      case 'Griot Stage':
        return const _VillagePlaceConfig(
          mode: PolieMode.roleplay,
          scene: 'Griot Stage',
        );
      case 'The Market':
        return const _VillagePlaceConfig(
          mode: PolieMode.roleplay,
          scene: 'Market',
        );
      case 'Sun Café':
        return const _VillagePlaceConfig(
          mode: PolieMode.conversation,
          scene: null,
        );
      case "Elder's Hut":
        return const _VillagePlaceConfig(
          mode: PolieMode.roleplay,
          scene: 'Meeting Elder',
        );
      case 'The School':
        return const _VillagePlaceConfig(
          mode: PolieMode.tutor,
          scene: null,
        );
      default:
        return const _VillagePlaceConfig(
          mode: PolieMode.conversation,
          scene: null,
        );
    }
  }
}

class _VillagePlaceConfig {
  final PolieMode mode;
  final String? scene;
  const _VillagePlaceConfig({required this.mode, required this.scene});
}
