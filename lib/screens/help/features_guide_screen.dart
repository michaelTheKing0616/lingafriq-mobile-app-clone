import 'package:flutter/material.dart';
import 'package:lingafriq/screens/games/game_onboarding_overlay.dart';

/// Tour-only help surfaces linked from settings (screens are not removed).
const tourScreens = <String>[
  '/features_guide',
  'FeaturesGuideScreen',
  'GameOnboardingOverlay',
];

class SettingsHelpLink {
  const SettingsHelpLink({
    required this.label,
    required this.screenOrRoute,
  });

  final String label;
  final String screenOrRoute;
}

/// Settings entry point: deep links to feature tours without editing the settings screen.
List<SettingsHelpLink> settingsHelpLinks() {
  return const [
    SettingsHelpLink(
      label: 'Features Guide',
      screenOrRoute: 'FeaturesGuideScreen',
    ),
    SettingsHelpLink(
      label: 'Game onboarding overlay',
      screenOrRoute: 'GameOnboardingOverlay',
    ),
  ];
}

void openSettingsHelpLink(BuildContext context, SettingsHelpLink link) {
  switch (link.screenOrRoute) {
    case 'FeaturesGuideScreen':
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const FeaturesGuideScreen(),
        ),
      );
      break;
    case 'GameOnboardingOverlay':
      showDialog<void>(
        context: context,
        builder: (dialogContext) => GameOnboardingOverlay(
          gameType: 'settings_help_tour',
          title: 'How game onboarding works',
          rules: const [
            'When you open a game for the first time, a short rules overlay can appear.',
            'Use Got it! to continue playing; you can reopen this tour from Settings anytime.',
          ],
          onDismiss: () => Navigator.of(dialogContext).pop(),
        ),
      );
      break;
  }
}

/// Embeddable Help rows for Settings (labels from [settingsHelpLinks]).
class SettingsHelpLinks extends StatelessWidget {
  const SettingsHelpLinks({
    super.key,
    required this.tileBuilder,
  });

  final Widget Function(
    BuildContext context,
    SettingsHelpLink link,
    VoidCallback onTap,
  ) tileBuilder;

  @override
  Widget build(BuildContext context) {
    final links = settingsHelpLinks();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < links.length; i++) ...[
          tileBuilder(
            context,
            links[i],
            () => openSettingsHelpLink(context, links[i]),
          ),
        ],
      ],
    );
  }
}


/// One row in the All features directory.
class FeatureDirectoryEntry {
  const FeatureDirectoryEntry({
    required this.name,
    required this.hub,
    required this.icon,
    required this.preview,
    this.unlockStage,
  });

  final String name;
  final String hub;
  final IconData icon;
  final String preview;
  final String? unlockStage;

  bool get locked => unlockStage != null;
}

/// Searchable A–Z directory grouped by hub. Locked rows stay honest.
const featureDirectory = <FeatureDirectoryEntry>[
  FeatureDirectoryEntry(
    name: 'AI Chat with Polie',
    hub: 'Learn',
    icon: Icons.smart_toy_rounded,
    preview: 'Ask Polie in the language you are learning.',
  ),
  FeatureDirectoryEntry(
    name: 'Classroom',
    hub: 'Community',
    icon: Icons.school_rounded,
    preview: 'Join a live class with your teacher.',
    unlockStage: 'Unlocks when a teacher invites you',
  ),
  FeatureDirectoryEntry(
    name: 'Daily goals',
    hub: 'Me',
    icon: Icons.flag_rounded,
    preview: 'See the minutes you planned for today.',
  ),
  FeatureDirectoryEntry(
    name: 'Features Guide',
    hub: 'Me',
    icon: Icons.menu_book_rounded,
    preview: 'Search every feature from this directory.',
  ),
  FeatureDirectoryEntry(
    name: 'Games',
    hub: 'Play',
    icon: Icons.sports_esports_rounded,
    preview: 'Short rounds that practise words and tones.',
  ),
  FeatureDirectoryEntry(
    name: 'Guardian link',
    hub: 'Me',
    icon: Icons.family_restroom_rounded,
    preview: 'A parent can follow a child account after consent.',
    unlockStage: 'Unlocks after a guardian accepts the invite',
  ),
  FeatureDirectoryEntry(
    name: 'Lessons',
    hub: 'Learn',
    icon: Icons.auto_stories_rounded,
    preview: 'The path of lessons for your language.',
  ),
  FeatureDirectoryEntry(
    name: 'Passport',
    hub: 'Me',
    icon: Icons.badge_rounded,
    preview: 'A record of assessed speaking, when a session is offered.',
    unlockStage: 'Unlocks when a proctored session is available',
  ),
  FeatureDirectoryEntry(
    name: 'Placement',
    hub: 'Learn',
    icon: Icons.timeline_rounded,
    preview: 'A short check that suggests a starting level.',
  ),
  FeatureDirectoryEntry(
    name: 'Private messages',
    hub: 'Community',
    icon: Icons.chat_bubble_outline_rounded,
    preview: 'Messages stay closed between adults and teens.',
    unlockStage: 'Unlocks for accounts that messaging rules allow',
  ),
  FeatureDirectoryEntry(
    name: 'Progress',
    hub: 'Me',
    icon: Icons.insights_rounded,
    preview: 'XP, streak, and lesson history for this account.',
  ),
  FeatureDirectoryEntry(
    name: 'Settings',
    hub: 'Me',
    icon: Icons.settings_rounded,
    preview: 'Account, language, and notification choices.',
  ),
];

List<FeatureDirectoryEntry> searchFeatureDirectory(String query) {
  final needle = query.trim().toLowerCase();
  final rows = [...featureDirectory]..sort((a, b) => a.name.compareTo(b.name));
  if (needle.isEmpty) return rows;
  return rows
      .where(
        (row) =>
            row.name.toLowerCase().contains(needle) ||
            row.hub.toLowerCase().contains(needle) ||
            row.preview.toLowerCase().contains(needle),
      )
      .toList();
}

/// All features directory. Replaces the long tabbed explanation list.
class FeaturesGuideScreen extends StatefulWidget {
  const FeaturesGuideScreen({super.key, this.initialTab = 0});

  /// Kept so older callers still compile. The directory is a single list.
  final int initialTab;

  @override
  State<FeaturesGuideScreen> createState() => _FeaturesGuideScreenState();
}

class _FeaturesGuideScreenState extends State<FeaturesGuideScreen> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rows = searchFeatureDirectory(_query.text);
    final hubs = <String, List<FeatureDirectoryEntry>>{};
    for (final row in rows) {
      hubs.putIfAbsent(row.hub, () => []).add(row);
    }
    final hubNames = hubs.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('All features')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              key: const Key('features-search'),
              controller: _query,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Search features',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: rows.isEmpty
                ? const Center(
                    key: Key('features-empty'),
                    child: Text('No features match that search.'),
                  )
                : ListView(
                    key: const Key('features-directory'),
                    children: [
                      for (final hub in hubNames) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: Text(
                            hub,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        for (final row in hubs[hub]!)
                          ListTile(
                            key: Key('feature-row-${row.name}'),
                            leading: Icon(row.icon),
                            title: Text(row.name),
                            subtitle: Text(
                              row.locked
                                  ? '${row.unlockStage}. ${row.preview}'
                                  : row.preview,
                            ),
                            trailing: row.locked
                                ? const Icon(Icons.lock_outline)
                                : const Icon(Icons.chevron_right),
                            onTap: () {
                              showModalBottomSheet<void>(
                                context: context,
                                showDragHandle: true,
                                builder: (sheetContext) {
                                  return Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      24,
                                      8,
                                      24,
                                      24,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                          row.name,
                                          style: Theme.of(sheetContext)
                                              .textTheme
                                              .titleLarge,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(row.preview),
                                        if (row.locked) ...[
                                          const SizedBox(height: 8),
                                          Text(row.unlockStage!),
                                        ],
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
