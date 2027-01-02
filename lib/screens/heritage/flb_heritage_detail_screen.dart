import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/culture_content_model.dart';
import 'package:lingafriq/navigation/village_navigation.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';

/// Route arguments for [FlbHeritageDetailScreen].
class FlbHeritageDetailArgs {
  FlbHeritageDetailArgs(this.content);
  final CultureContent content;
}

/// Full-text view for a single heritage entry.
class FlbHeritageDetailScreen extends ConsumerWidget {
  const FlbHeritageDetailScreen({super.key, required this.content});

  final CultureContent content;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = l10nOf(context);
    final img = content.imageUrl;
    final hidden = content.consent == CultureConsent.withdrawn ||
        content.consent == CultureConsent.refused;

    return Scaffold(
      backgroundColor:
          isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
      appBar: AppBar(
        title: Text(
          l10n.flbHeritageDetailTitle,
          style: PanAfricanTypography.titleLarge(context),
        ),
        backgroundColor:
            isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        foregroundColor: isDark
            ? PanAfricanColors.textPrimaryDark
            : PanAfricanColors.textPrimaryLight,
        elevation: 0,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(PanAfricanIcons.back),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
        ),
        actions: [
          IconButton(
            tooltip: l10n.tooltipTribes,
            icon: const Icon(Icons.groups_rounded),
            onPressed: () {
              HapticFeedback.selectionClick();
              VillageNavigation.pushTribeHub(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!hidden && img != null && img.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: CachedNetworkImage(
                  imageUrl: img,
                  width: double.infinity,
                  height: 200.h,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    height: 200.h,
                    color: Colors.black12,
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(),
                  ),
                  errorWidget: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            if (!hidden && img != null && img.isNotEmpty) SizedBox(height: 16.h),
            Text(
              content.title,
              style: PanAfricanTypography.headlineSmall(context),
            ),
            SizedBox(height: 8.h),
            if (hidden)
              Text(
                l10n.learnF028Hidden,
                style: PanAfricanTypography.bodyLarge(context),
              )
            else ...[
            Text(
              content.description,
              style: PanAfricanTypography.bodyLarge(context),
            ),
            SizedBox(height: 12.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                if (content.country != null)
                  Chip(label: Text(content.country!)),
                if (content.language.trim().isNotEmpty)
                  Chip(label: Text(content.language)),
                ...content.tags.map((t) => Chip(label: Text(t))),
              ],
            ),
            SizedBox(height: 20.h),
            SelectableText(
              content.content,
              style: PanAfricanTypography.bodyMedium(context).copyWith(
                height: 1.45,
              ),
            ),
            ],
            SizedBox(height: 20.h),
            _ProvenancePanel(content: content),
          ],
        ),
      ),
    );
  }
}

/// Parses [ModalRoute] arguments for [FlbHeritageDetailScreen].
CultureContent? heritageDetailFromArguments(Object? arguments) {
  if (arguments is FlbHeritageDetailArgs) {
    return arguments.content;
  }
  if (arguments is CultureContent) {
    return arguments;
  }
  if (arguments is Map) {
    final c = arguments['content'];
    if (c is CultureContent) return c;
    if (c is Map) {
      return CultureContent.fromMap(Map<String, dynamic>.from(c));
    }
  }
  return null;
}

class _ProvenancePanel extends StatelessWidget {
  const _ProvenancePanel({required this.content});

  final CultureContent content;

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final palette = LingPalette.of(Theme.of(context).brightness);
    final licence = content.license?.trim() ?? '';
    final (IconData consentIcon, String consent) = switch (content.consent) {
      CultureConsent.given => (
          Icons.verified_user_outlined,
          l10n.learnF028ConsentGiven,
        ),
      CultureConsent.pending => (
          Icons.hourglass_empty,
          l10n.learnF028ConsentPending,
        ),
      CultureConsent.withdrawn => (
          Icons.block,
          l10n.learnF028ConsentWithdrawn,
        ),
      CultureConsent.refused => (Icons.block, l10n.learnF028ConsentRefused),
      CultureConsent.notRecorded => (
          Icons.help_outline,
          l10n.learnF028NoConsent,
        ),
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(LingAfriqTokens.spacing16),
      decoration: BoxDecoration(
        color: palette.surfaceContainer,
        borderRadius: const BorderRadius.all(
          Radius.circular(LingAfriqTokens.radiusmd),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.learnF028About,
              style: lingBody(palette.onSurface)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          _ProvenanceRow(
            icon: Icons.person_outline,
            label: l10n.learnF028Contributor,
            value: content.creditHidden
                ? l10n.learnF028Anonymous
                : content.contributor ?? l10n.learnF028NoContributor,
          ),
          _ProvenanceRow(
            icon: Icons.description_outlined,
            label: l10n.learnF028Licence,
            value: licence.isEmpty ? l10n.learnF028NoLicence : licence,
          ),
          _ProvenanceRow(
            icon: consentIcon,
            label: l10n.learnF028Consent,
            value: consent,
          ),
        ],
      ),
    );
  }
}

class _ProvenanceRow extends StatelessWidget {
  const _ProvenanceRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = LingPalette.of(Theme.of(context).brightness);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: LingAfriqTokens.spacing12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: palette.onSurfaceVariant),
            const SizedBox(width: LingAfriqTokens.spacing12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: lingBody(palette.onSurfaceVariant)),
                  Text(value, style: lingBody(palette.onSurface)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
