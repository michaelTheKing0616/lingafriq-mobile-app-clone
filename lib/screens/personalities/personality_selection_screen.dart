// Historical Personas gallery: scenic portrait cards with era and short bio.
// White canvas, red / warm / gold. No gradients, glows or emoji.

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../services/ai/historical_personality_service.dart';
import '../../services/monitoring/sentry_service.dart';
import '../lesson/authentic_lesson_stages.dart' show lqScenicAsset;
import '../lesson/widgets/lq_kit.dart';
import '../persona_missions/persona_missions_hub_screen.dart';
import 'persona_gallery_data.dart';
import 'personality_profile_screen.dart';

class PersonalitySelectionScreen extends HookConsumerWidget {
  const PersonalitySelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personalityService = ref.read(historicalPersonalityServiceProvider);
    final personalities = useState<List<HistoricalPersonality>>([]);
    final isLoading = useState(true);
    final loadFailed = useState(false);
    final searchQuery = useState('');
    final selectedLanguage = useState<String?>(null);

    Future<void> load() async {
      isLoading.value = true;
      loadFailed.value = false;
      try {
        personalities.value = await personalityService.getPersonalities();
      } catch (e) {
        loadFailed.value = true;
        SentryService().captureException(
          e,
          context: {
            'screen': 'PersonalitySelectionScreen',
            'action': 'loadPersonalities',
          },
        );
      } finally {
        isLoading.value = false;
      }
    }

    useEffect(() {
      load();
      return null;
    }, []);

    final languages = useMemoized(() {
      final set = personalities.value
          .map((p) => p.language.trim())
          .where((l) => l.isNotEmpty)
          .toSet()
          .toList()
        ..sort();
      return set;
    }, [personalities.value]);

    final filtered = useMemoized(() {
      var list = personalities.value;
      final q = searchQuery.value.trim().toLowerCase();
      if (q.isNotEmpty) {
        list = list.where((p) {
          return p.name.toLowerCase().contains(q) ||
              p.country.toLowerCase().contains(q) ||
              p.biography.toLowerCase().contains(q) ||
              personaEraLabel(p).toLowerCase().contains(q) ||
              p.achievements.any((a) => a.toLowerCase().contains(q));
        }).toList();
      }
      if (selectedLanguage.value != null) {
        list =
            list.where((p) => p.language == selectedLanguage.value).toList();
      }
      return list;
    }, [personalities.value, searchQuery.value, selectedLanguage.value]);

    return Scaffold(
      backgroundColor: LqColors.canvas,
      appBar: AppBar(
        backgroundColor: LqColors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text('Historical Personas',
            style: lqText(20, weight: FontWeight.w800)),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const PersonaMissionsHubScreen()),
            ),
            icon: const Icon(Icons.flag_outlined, color: LqColors.accent),
            label: Text('Missions',
                style: lqText(14,
                    weight: FontWeight.w700, color: LqColors.accent)),
          ),
        ],
      ),
      body: isLoading.value
          ? const Center(
              child: CircularProgressIndicator(color: LqColors.accent))
          : RefreshIndicator(
              color: LqColors.accent,
              onRefresh: load,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Meet the people who shaped African history and practise your language with them.',
                            style: lqText(15,
                                color: LqColors.muted, height: 1.35),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            style: lqText(15),
                            decoration: InputDecoration(
                              hintText: 'Search by name, country or era',
                              hintStyle: lqText(15, color: LqColors.muted),
                              prefixIcon: const Icon(Icons.search,
                                  color: LqColors.muted),
                              filled: true,
                              fillColor: LqColors.surface,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide:
                                    const BorderSide(color: LqColors.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide:
                                    const BorderSide(color: LqColors.border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                    color: LqColors.accent, width: 1.5),
                              ),
                            ),
                            onChanged: (v) => searchQuery.value = v,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (languages.length > 1)
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 52,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          children: [
                            _LanguageChip(
                              label: 'All languages',
                              selected: selectedLanguage.value == null,
                              onTap: () => selectedLanguage.value = null,
                            ),
                            for (final l in languages)
                              _LanguageChip(
                                label: l,
                                selected: selectedLanguage.value == l,
                                onTap: () => selectedLanguage.value =
                                    selectedLanguage.value == l ? null : l,
                              ),
                          ],
                        ),
                      ),
                    ),
                  if (personalities.value.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                        child: Text(
                          filtered.length == 1
                              ? '1 persona'
                              : '${filtered.length} personas',
                          style: lqText(13,
                              weight: FontWeight.w700, color: LqColors.muted),
                        ),
                      ),
                    ),
                  if (filtered.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyState(
                        failed: loadFailed.value,
                        catalogEmpty: personalities.value.isEmpty,
                        onRetry: load,
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      sliver: SliverLayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.crossAxisExtent;
                          final columns = width >= 900
                              ? 4
                              : width >= 600
                                  ? 3
                                  : 2;
                          return SliverGrid(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 0.66,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final p = filtered[index];
                                return PersonaGalleryCard(
                                  personality: p,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PersonalityProfileScreen(
                                          personality: p),
                                    ),
                                  ),
                                );
                              },
                              childCount: filtered.length,
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: selected ? LqColors.accentTint : LqColors.canvas,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected ? LqColors.accent : LqColors.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Text(
              label,
              style: lqText(13,
                  weight: FontWeight.w700,
                  color: selected ? LqColors.accent : LqColors.ink),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.failed,
    required this.catalogEmpty,
    required this.onRetry,
  });
  final bool failed;
  final bool catalogEmpty;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final title = failed
        ? 'Could not load personas'
        : catalogEmpty
            ? 'No personas available yet'
            : 'No matching personas';
    final body = failed
        ? 'Check your connection and try again.'
        : catalogEmpty
            ? 'The persona gallery will appear here once it is available.'
            : 'Try another name, country or language.';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              failed ? Icons.cloud_off_rounded : Icons.menu_book_outlined,
              size: 44,
              color: LqColors.muted,
            ),
            const SizedBox(height: 12),
            Text(title,
                style: lqText(17, weight: FontWeight.w800),
                textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(body,
                style: lqText(14, color: LqColors.muted),
                textAlign: TextAlign.center),
            if (failed || catalogEmpty) ...[
              const SizedBox(height: 16),
              LqButton(
                label: 'Retry',
                icon: Icons.refresh_rounded,
                onPressed: () => onRetry(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Scenic portrait: language painting with an initials medallion, or the
/// backend image when one is provided.
class PersonaPortrait extends StatelessWidget {
  const PersonaPortrait({
    super.key,
    required this.personality,
    this.medallionSize = 56,
  });
  final HistoricalPersonality personality;
  final double medallionSize;

  @override
  Widget build(BuildContext context) {
    final url = personality.imageUrl?.trim() ?? '';
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          lqScenicAsset(personaScenicLanguage(personality)),
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          errorBuilder: (_, __, ___) =>
              const ColoredBox(color: LqColors.warmTint),
        ),
        Center(
          child: Container(
            width: medallionSize,
            height: medallionSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: LqColors.canvas,
              border: Border.all(color: LqColors.gold, width: 3),
            ),
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.center,
            child: url.isEmpty
                ? _Initials(
                    name: personality.name, size: medallionSize * 0.36)
                : Image.network(
                    url,
                    fit: BoxFit.cover,
                    width: medallionSize,
                    height: medallionSize,
                    errorBuilder: (_, __, ___) => _Initials(
                        name: personality.name, size: medallionSize * 0.36),
                  ),
          ),
        ),
      ],
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name, required this.size});
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      personaInitials(name),
      semanticsLabel: '',
      style: lqText(size, weight: FontWeight.w800, color: LqColors.accent),
    );
  }
}

class PersonaGalleryCard extends StatelessWidget {
  const PersonaGalleryCard({
    super.key,
    required this.personality,
    required this.onTap,
  });
  final HistoricalPersonality personality;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final era = personaEraLabel(personality);
    return Semantics(
      button: true,
      label: '${personality.name}, ${personality.country}'
          '${era.isEmpty ? '' : ', $era'}',
      child: Material(
        color: LqColors.canvas,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: LqColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: PersonaPortrait(personality: personality),
              ),
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        personality.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: lqText(15, weight: FontWeight.w800, height: 1.2),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          if (era.isNotEmpty) era,
                          if (personality.country.trim().isNotEmpty)
                            personality.country.trim(),
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: lqText(12,
                            weight: FontWeight.w700, color: LqColors.accent),
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Text(
                          personaShortBio(personality),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style:
                              lqText(12, color: LqColors.muted, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
