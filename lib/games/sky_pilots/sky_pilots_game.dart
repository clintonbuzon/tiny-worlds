import 'package:material_ui/material_ui.dart';

import '../../core/audio/sound_manager.dart';
import '../../core/storage/progress_store.dart';
import 'ui/plane_game_screen.dart';

/// Public entry widget for the Sky Pilots airplane mini-game registered in
/// `GameRegistry`.
class SkyPilotsGame extends StatelessWidget {
  const SkyPilotsGame({
    super.key,
    required this.soundManager,
    this.progress,
  });

  final SoundManager soundManager;
  final TinyWorldsProgress? progress;

  @override
  Widget build(BuildContext context) {
    return PlaneGameScreen(
      soundManager: soundManager,
      progress: progress,
    );
  }
}
