import 'package:material_ui/material_ui.dart';

import '../../core/audio/sound_manager.dart';
import '../../core/storage/progress_store.dart';
import 'ui/choo_choo_game_screen.dart';

/// Public entry widget for the Choo-Choo Express mini-game registered in
/// `GameRegistry`.
class ChooChooGame extends StatelessWidget {
  const ChooChooGame({
    super.key,
    required this.soundManager,
    this.progress,
  });

  final SoundManager soundManager;
  final TinyWorldsProgress? progress;

  @override
  Widget build(BuildContext context) {
    return ChooChooGameScreen(
      soundManager: soundManager,
      progress: progress,
    );
  }
}
