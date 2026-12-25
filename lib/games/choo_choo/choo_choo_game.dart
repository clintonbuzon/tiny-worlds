import 'package:material_ui/material_ui.dart';

import '../../core/audio/sound_manager.dart';
import 'ui/choo_choo_game_screen.dart';

/// Public entry widget for the Choo-Choo Express mini-game registered in
/// `GameRegistry`.
class ChooChooGame extends StatelessWidget {
  const ChooChooGame({super.key, required this.soundManager});

  final SoundManager soundManager;

  @override
  Widget build(BuildContext context) {
    return ChooChooGameScreen(soundManager: soundManager);
  }
}
