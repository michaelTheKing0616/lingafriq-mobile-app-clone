import 'package:flutter/material.dart';
import 'package:lingafriq/avatars/polie/polie_avatar.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';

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

/// Calm neutral avatar for the LingAI guide using Tope's full-color bean
/// mascot (or live Rive guide when requested) with no outer border or glow.
class LingAiGuideAvatar extends StatelessWidget {
  const LingAiGuideAvatar({
    super.key,
    this.size = 36,
    this.useRive = false,
    this.pose = LingAiMascotPose.idle,
    this.semanticLabel = 'LingAI guide',
  });

  final double size;
  final bool useRive;
  final LingAiMascotPose pose;
  final String semanticLabel;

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
        ),
        padding: EdgeInsets.all(size * 0.08),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          pose.assetPath,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, __, ___) => Center(
            child: Text(
              'LA',
              style: TextStyle(
                color: cs.primary,
                fontWeight: FontWeight.w800,
                fontSize: size * 0.36,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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
          role: 'Restaurant host',
          mood: 'Cheerful and helpful',
          initials: 'OT',
        );
      }
      return const LingAiRoleplayCharacter(
        preset: 'Ngozi_Enugu',
        name: 'Ngozi',
        role: 'Restaurant host',
        mood: 'Warm and attentive',
        initials: 'NG',
      );
    }
    if (s.contains('interview') || s.contains('job') || s.contains('office')) {
      if (l.contains('hausa')) {
        return const LingAiRoleplayCharacter(
          preset: 'Sani_Kano',
          name: 'Sani',
          role: 'Hiring manager',
          mood: 'Calm and professional',
          initials: 'SA',
        );
      }
      return const LingAiRoleplayCharacter(
        preset: 'Zuri_Dar',
        name: 'Zuri',
        role: 'Hiring manager',
        mood: 'Professional and encouraging',
        initials: 'ZU',
      );
    }
    if (s.contains('family') || s.contains('dinner') || s.contains('home')) {
      return const LingAiRoleplayCharacter(
        preset: 'Lindiwe_Joburg',
        name: 'Lindiwe',
        role: 'Family host',
        mood: 'Affectionate and lively',
        initials: 'LI',
      );
    }
    // Market (default)
    if (l.contains('swahili')) {
      return const LingAiRoleplayCharacter(
        preset: 'Juma_Zanzibar',
        name: 'Juma',
        role: 'Market vendor',
        mood: 'Friendly and patient',
        initials: 'JU',
      );
    }
    if (l.contains('zulu') || l.contains('xhosa')) {
      return const LingAiRoleplayCharacter(
        preset: 'Thabo_CapeTown',
        name: 'Thabo',
        role: 'Market vendor',
        mood: 'Friendly and encouraging',
        initials: 'TH',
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

/// Crisp warm-palette monogram portrait for roleplay characters.
/// Uses flat brand colours with verified text contrast (dark ink on orange/gold).
class LingAiCharacterPortrait extends StatelessWidget {
  const LingAiCharacterPortrait({
    super.key,
    required this.character,
    this.size = 44,
  });

  final LingAiRoleplayCharacter character;
  final double size;

  static const _swatches = <(Color bg, Color fg)>[
    (Color(0xFFEB8937), Color(0xFF2B2320)), // orange + dark ink
    (Color(0xFFC7463A), Color(0xFFFFFFFF)), // brand red + white
    (Color(0xFFF7CB46), Color(0xFF2B2320)), // gold + dark ink
  ];

  @override
  Widget build(BuildContext context) {
    final hash = character.preset.codeUnits.fold<int>(0, (a, b) => a + b);
    final (bg, fg) = _swatches[hash % _swatches.length];
    return Semantics(
      label: '${character.name}, ${character.role}',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          character.initials,
          style: TextStyle(
            fontFamily: LingAfriqFonts.display,
            color: fg,
            fontWeight: FontWeight.w800,
            fontSize: size * 0.36,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
