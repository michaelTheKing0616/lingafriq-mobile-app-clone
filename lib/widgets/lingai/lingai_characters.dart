import 'package:flutter/material.dart';
import 'package:lingafriq/avatars/polie/polie_avatar.dart';

/// Poses of the LingAfriq bean mascot (reactions, empty states, celebrations).
enum LingAiMascotPose {
  wave('mascot_wave.png', 'LingAfriq mascot waving hello'),
  determined('mascot_determined.png', 'LingAfriq mascot looking focused'),
  idle('mascot_idle.png', 'LingAfriq mascot ready to help'),
  celebrate('mascot_celebrate.png', 'LingAfriq mascot celebrating'),
  welcome('mascot_welcome.png', 'LingAfriq mascot welcoming you'),
  thumbsUp('mascot_thumbs_up.png', 'LingAfriq mascot giving thumbs up'),
  sad('mascot_sad.png', 'LingAfriq mascot encouraging you to try again'),
  pointRight('mascot_point_right.png', 'LingAfriq mascot pointing right'),
  pointLeft('mascot_point_left.png', 'LingAfriq mascot pointing left');

  const LingAiMascotPose(this.fileName, this.defaultLabel);
  final String fileName;
  final String defaultLabel;

  String get assetPath => 'assets/images/mascots/$fileName';
}

/// Renders Tope's bean mascot with calm proportions and reduced-motion support.
class LingAiMascot extends StatelessWidget {
  const LingAiMascot({
    super.key,
    required this.pose,
    this.size = 72,
    this.semanticLabel,
    this.decorative = false,
  });

  final LingAiMascotPose pose;
  final double size;
  final String? semanticLabel;
  final bool decorative;

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      pose.assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      semanticLabel: decorative ? null : (semanticLabel ?? pose.defaultLabel),
      errorBuilder: (_, __, ___) => SizedBox(
        width: size,
        height: size,
        child: Icon(
          Icons.sentiment_satisfied_rounded,
          size: size * 0.55,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
    if (decorative) {
      return ExcludeSemantics(child: img);
    }
    return img;
  }
}

/// Calm neutral avatar for the LingAI guide (uses the Rive cast silhouette or
/// live Rive guide without neon glows or particles).
class LingAiGuideAvatar extends StatelessWidget {
  const LingAiGuideAvatar({
    super.key,
    this.size = 36,
    this.useRive = false,
    this.semanticLabel = 'LingAI guide',
  });

  final double size;
  final bool useRive;
  final String semanticLabel;

  static const String guideSilhouetteAsset =
      'assets/rive/lingafriq/silhouettes/Polie_chip_64.png';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (useRive) {
      return Semantics(
        label: semanticLabel,
        image: true,
        child: SizedBox(
          width: size,
          height: size,
          child: PolieAvatar(
            size: size,
            showAura: false,
            showParticles: false,
            interactive: false,
          ),
        ),
      );
    }
    return Semantics(
      label: semanticLabel,
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          shape: BoxShape.circle,
          border: Border.all(color: cs.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          guideSilhouetteAsset,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          color: cs.primary,
          colorBlendMode: BlendMode.srcIn,
          errorBuilder: (_, __, ___) => Center(
            child: Text(
              'LA',
              style: TextStyle(
                color: cs.onPrimaryContainer,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.36,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A cast character assigned to a Roleplay scene based on language and context.
class LingAiRoleplayCharacter {
  const LingAiRoleplayCharacter({
    required this.preset,
    required this.name,
    required this.role,
    required this.mood,
    required this.initials,
  });

  final String preset;
  final String name;
  final String role;
  final String mood;
  final String initials;

  String get chipAssetPath =>
      'assets/rive/lingafriq/silhouettes/${preset}_chip_64.png';

  /// Maps a roleplay [scene] and target [language] to a distinct character
  /// from assets/rive/lingafriq/CHARACTER_BIBLE.md.
  static LingAiRoleplayCharacter forSceneAndLanguage({
    required String scene,
    required String language,
  }) {
    final s = scene.toLowerCase().trim();
    final l = language.toLowerCase().trim();

    if (s.contains('elder') || s.contains('proverb') || s.contains('greeting')) {
      return const LingAiRoleplayCharacter(
        preset: 'PaLingAfriq',
        name: 'Pa LingAfriq',
        role: 'Community elder and storyteller',
        mood: 'Warm and respectful',
        initials: 'PL',
      );
    }
    if (s.contains('restaurant') || s.contains('cafe') || s.contains('food')) {
      if (l.contains('twi') || l.contains('akan')) {
        return const LingAiRoleplayCharacter(
          preset: 'Ama_Accra',
          name: 'Ama',
          role: 'Restaurant host',
          mood: 'Welcoming and brisk',
          initials: 'AA',
        );
      }
      if (l.contains('swahili')) {
        return const LingAiRoleplayCharacter(
          preset: 'Otieno_Nairobi',
          name: 'Otieno',
          role: 'Kitchen host',
          mood: 'Friendly and helpful',
          initials: 'ON',
        );
      }
      if (l.contains('amharic')) {
        return const LingAiRoleplayCharacter(
          preset: 'Liya_Addis',
          name: 'Liya',
          role: 'Cafe host',
          mood: 'Warm and attentive',
          initials: 'LA',
        );
      }
      return const LingAiRoleplayCharacter(
        preset: 'Amara',
        name: 'Amara',
        role: 'Restaurant host',
        mood: 'Warm and attentive',
        initials: 'AM',
      );
    }
    if (s.contains('interview') || s.contains('job') || s.contains('work')) {
      if (l.contains('zulu') || l.contains('xhosa')) {
        return const LingAiRoleplayCharacter(
          preset: 'Thandi_Durban',
          name: 'Thandi',
          role: 'Hiring manager',
          mood: 'Calm and professional',
          initials: 'TD',
        );
      }
      if (l.contains('wolof') || l.contains('french')) {
        return const LingAiRoleplayCharacter(
          preset: 'Moussa_Dakar',
          name: 'Moussa',
          role: 'Team lead',
          mood: 'Clear and encouraging',
          initials: 'MD',
        );
      }
      return const LingAiRoleplayCharacter(
        preset: 'Zuri',
        name: 'Zuri',
        role: 'Hiring manager',
        mood: 'Calm and encouraging',
        initials: 'ZU',
      );
    }
    if (s.contains('family') || s.contains('dinner') || s.contains('home')) {
      if (l.contains('yoruba')) {
        return const LingAiRoleplayCharacter(
          preset: 'Ayanwale',
          name: 'Ayanwale',
          role: 'Family host',
          mood: 'Warm and patient',
          initials: 'AY',
        );
      }
      if (l.contains('hausa')) {
        return const LingAiRoleplayCharacter(
          preset: 'Fuseini_Tamale',
          name: 'Fuseini',
          role: 'Family host',
          mood: 'Kind and welcoming',
          initials: 'FT',
        );
      }
      return const LingAiRoleplayCharacter(
        preset: 'Lamine',
        name: 'Lamine',
        role: 'Family host',
        mood: 'Warm and thoughtful',
        initials: 'LM',
      );
    }
    // Market / default
    if (l.contains('yoruba')) {
      return const LingAiRoleplayCharacter(
        preset: 'Adisa',
        name: 'Adisa',
        role: 'Market vendor',
        mood: 'Friendly and patient',
        initials: 'AD',
      );
    }
    if (l.contains('twi') || l.contains('akan')) {
      return const LingAiRoleplayCharacter(
        preset: 'Kofi',
        name: 'Kofi',
        role: 'Market vendor',
        mood: 'Cheerful and patient',
        initials: 'KF',
      );
    }
    if (l.contains('swahili')) {
      return const LingAiRoleplayCharacter(
        preset: 'Otieno_Nairobi',
        name: 'Otieno',
        role: 'Market vendor',
        mood: 'Friendly and direct',
        initials: 'ON',
      );
    }
    if (l.contains('hausa')) {
      return const LingAiRoleplayCharacter(
        preset: 'Fuseini_Tamale',
        name: 'Fuseini',
        role: 'Market vendor',
        mood: 'Friendly and patient',
        initials: 'FT',
      );
    }
    if (l.contains('igbo')) {
      return const LingAiRoleplayCharacter(
        preset: 'Tolu_Lagos',
        name: 'Tolu',
        role: 'Market vendor',
        mood: 'Upbeat and helpful',
        initials: 'TL',
      );
    }
    return const LingAiRoleplayCharacter(
      preset: 'Adisa',
      name: 'Adisa',
      role: 'Market vendor',
      mood: 'Friendly and patient',
      initials: 'AD',
    );
  }
}

/// Circular portrait for a [LingAiRoleplayCharacter] using its cast silhouette.
class LingAiCharacterPortrait extends StatelessWidget {
  const LingAiCharacterPortrait({
    super.key,
    required this.character,
    this.size = 44,
  });

  final LingAiRoleplayCharacter character;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      label: '${character.name}, ${character.role}',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: cs.surfaceContainerHigh,
          shape: BoxShape.circle,
          border: Border.all(color: cs.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          character.chipAssetPath,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          color: cs.onSurface,
          colorBlendMode: BlendMode.srcIn,
          errorBuilder: (_, __, ___) => Center(
            child: Text(
              character.initials,
              style: TextStyle(
                color: cs.onSurface,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.34,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
