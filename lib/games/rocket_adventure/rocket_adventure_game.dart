import 'package:material_ui/material_ui.dart';

import '../../core/audio/sound_manager.dart';
import '../../core/storage/progress_store.dart';
import 'ui/rocket_game_screen.dart';

/// Public entry widget for the Rocket Adventure mini-game registered in
/// `GameRegistry`.
class RocketAdventureGame extends StatelessWidget {
  const RocketAdventureGame({
    super.key,
    required this.soundManager,
    this.progress,
  });

  final SoundManager soundManager;
  final TinyWorldsProgress? progress;

  @override
  Widget build(BuildContext context) {
    return RocketGameScreen(soundManager: soundManager, progress: progress);
  }
}
