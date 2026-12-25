import 'package:material_ui/material_ui.dart';

import '../../core/audio/sound_manager.dart';
import 'ui/boat_game_screen.dart';

/// Public entry widget for the Ocean Boats mini-game registered in
/// `GameRegistry`.
class OceanBoatsGame extends StatelessWidget {
  const OceanBoatsGame({super.key, required this.soundManager});

  final SoundManager soundManager;

  @override
  Widget build(BuildContext context) {
    return BoatGameScreen(soundManager: soundManager);
  }
}
