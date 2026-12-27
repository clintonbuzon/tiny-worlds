import 'package:material_ui/material_ui.dart';

import 'audio/sound_manager.dart';
import 'storage/progress_store.dart';
import '../games/choo_choo/choo_choo_game.dart';
import '../games/ocean_boats/ocean_boats_game.dart';
import '../games/rocket_adventure/rocket_adventure_game.dart';
import '../games/sky_pilots/sky_pilots_game.dart';

/// Icon art category drawn for each mini-game card on the Tiny Worlds hub.
enum MiniGameIconKind { rocket, oceanSub, dinoDig, chooTrain, skyPlane }

/// Metadata and builder entry for a mini-game inside the Tiny Worlds launcher.
///
/// To add a new mini-game, create `lib/games/<game_id>/` and append a new
/// [MiniGameDefinition] entry to [GameRegistry.games].
class MiniGameDefinition {
  const MiniGameDefinition({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.secondaryColor,
    required this.isPlayable,
    required this.iconKind,
    required this.builder,
  });

  final String id;
  final String title;
  final String subtitle;
  final Color accentColor;
  final Color secondaryColor;
  final bool isPlayable;
  final MiniGameIconKind iconKind;
  final Widget Function(
    BuildContext context,
    SoundManager soundManager,
    TinyWorldsProgress progress,
  ) builder;
}

/// Central registry of all mini-games in Tiny Worlds.
class GameRegistry {
  GameRegistry._();

  static final List<MiniGameDefinition> games = <MiniGameDefinition>[
    MiniGameDefinition(
      id: 'rocket_adventure',
      title: 'Rocket Adventure',
      subtitle: 'Fly to Space!',
      accentColor: const Color(0xFFFF6B57),
      secondaryColor: const Color(0xFF1F3B8E),
      isPlayable: true,
      iconKind: MiniGameIconKind.rocket,
      builder: (context, soundManager, progress) =>
          RocketAdventureGame(soundManager: soundManager, progress: progress),
    ),
    MiniGameDefinition(
      id: 'choo_train',
      title: 'Choo-Choo Express',
      subtitle: 'Build & Ride!',
      accentColor: const Color(0xFFFFB53B),
      secondaryColor: const Color(0xFF288E56),
      isPlayable: true,
      iconKind: MiniGameIconKind.chooTrain,
      builder: (context, soundManager, progress) =>
          ChooChooGame(soundManager: soundManager, progress: progress),
    ),
    MiniGameDefinition(
      id: 'ocean_boats',
      title: 'Ocean Boats',
      subtitle: 'Sail & Splash!',
      accentColor: const Color(0xFF28B5D6),
      secondaryColor: const Color(0xFF135F82),
      isPlayable: true,
      iconKind: MiniGameIconKind.oceanSub,
      builder: (context, soundManager, progress) =>
          OceanBoatsGame(soundManager: soundManager, progress: progress),
    ),
    MiniGameDefinition(
      id: 'sky_pilots',
      title: 'Sky Pilots',
      subtitle: 'Fly & Loop!',
      accentColor: const Color(0xFFFF7A59),
      secondaryColor: const Color(0xFF2485E8),
      isPlayable: true,
      iconKind: MiniGameIconKind.skyPlane,
      builder: (context, soundManager, progress) =>
          SkyPilotsGame(soundManager: soundManager, progress: progress),
    ),
    MiniGameDefinition(
      id: 'dino_dig',
      title: 'Dino Dig',
      subtitle: 'Soon!',
      accentColor: const Color(0xFF56C472),
      secondaryColor: const Color(0xFF256D49),
      isPlayable: false,
      iconKind: MiniGameIconKind.dinoDig,
      builder: (context, soundManager, progress) => const SizedBox.shrink(),
    ),
  ];
}
