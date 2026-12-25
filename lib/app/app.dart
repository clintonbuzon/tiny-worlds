import 'package:material_ui/material_ui.dart';

import '../core/audio/sound_manager.dart';
import 'hub/game_hub_screen.dart';

/// Root widget for the Tiny Worlds multi-game Android app.
class TinyWorldsApp extends StatefulWidget {
  const TinyWorldsApp({super.key, this.soundManager});

  /// Optional injectable sound manager (handy for tests with audio disabled).
  final SoundManager? soundManager;

  @override
  State<TinyWorldsApp> createState() => _TinyWorldsAppState();
}

class _TinyWorldsAppState extends State<TinyWorldsApp> {
  late final SoundManager _soundManager;
  late final bool _ownsSoundManager;

  @override
  void initState() {
    super.initState();
    if (widget.soundManager != null) {
      _soundManager = widget.soundManager!;
      _ownsSoundManager = false;
    } else {
      _soundManager = SoundManager();
      _ownsSoundManager = true;
    }
  }

  @override
  void dispose() {
    if (_ownsSoundManager) {
      _soundManager.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tiny Worlds',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2855A8),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Roboto',
      ),
      home: GameHubScreen(soundManager: _soundManager),
    );
  }
}
