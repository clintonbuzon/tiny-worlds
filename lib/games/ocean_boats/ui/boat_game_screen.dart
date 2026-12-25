import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/sound_manager.dart';
import '../../../core/storage/progress_store.dart';
import '../engine/boat_sim_engine.dart';
import '../models/boat_design.dart';
import '../models/boat_world.dart';
import '../painters/boat_world_painter.dart';
import 'boat_creator_screen.dart';
import 'boat_hud.dart';

/// Main interactive screen for Ocean Boats.
///
/// Runs a smooth [Ticker]-driven ocean simulation, supports tap and horizontal
/// drag steering across the waves, opens the 4-area [BoatCreatorScreen], and
/// connects the oversized 2x3 arcade button deck.
class BoatGameScreen extends StatefulWidget {
  const BoatGameScreen({
    super.key,
    required this.soundManager,
    this.engine,
    this.progress,
  });

  final SoundManager soundManager;

  /// Optional injected engine for testing.
  final BoatSimEngine? engine;

  /// Optional cross-game progress store for persisting designs, stars, and quests.
  final TinyWorldsProgress? progress;

  @override
  State<BoatGameScreen> createState() => _BoatGameScreenState();
}

class _BoatGameScreenState extends State<BoatGameScreen>
    with SingleTickerProviderStateMixin {
  late final BoatSimEngine _engine;
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  int _lastTreasuresCollected = 0;
  bool _lastQuestCompleted = false;

  @override
  void initState() {
    super.initState();
    _engine = widget.engine ??
        BoatSimEngine(initialDesign: widget.progress?.boatDesign);
    _lastTreasuresCollected = _engine.state.treasuresCollected;
    _lastQuestCompleted = _engine.state.questCompleted;
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTick == Duration.zero
        ? 1 / 60.0
        : (elapsed - _lastTick).inMicroseconds / 1000000.0;
    _lastTick = elapsed;

    _engine.step(dt);
    _flushSoundCues();
    if (_engine.state.treasuresCollected > _lastTreasuresCollected) {
      widget.progress
          ?.addStars(_engine.state.treasuresCollected - _lastTreasuresCollected);
    }
    _lastTreasuresCollected = _engine.state.treasuresCollected;

    if (!_lastQuestCompleted && _engine.state.questCompleted) {
      widget.progress?.recordBoatQuestComplete(bonusStars: 3);
    }
    _lastQuestCompleted = _engine.state.questCompleted;

    if (mounted) {
      setState(() {});
    }
  }

  void _flushSoundCues() {
    for (final cue in _engine.takeSoundCues()) {
      widget.soundManager.play(_mapCue(cue));
    }
  }

  SoundEffect _mapCue(BoatSoundCue cue) {
    switch (cue) {
      case BoatSoundCue.boatHorn:
        return SoundEffect.boatHorn;
      case BoatSoundCue.splash:
        return SoundEffect.waterSplash;
      case BoatSoundCue.waterCannon:
        return SoundEffect.waterCannon;
      case BoatSoundCue.treasureDing:
        return SoundEffect.treasureDing;
      case BoatSoundCue.boing:
        return SoundEffect.trainBoing;
      case BoatSoundCue.starChime:
        return SoundEffect.starChime;
      case BoatSoundCue.colorMagic:
        return SoundEffect.colorMagic;
      case BoatSoundCue.landingFanfare:
        return SoundEffect.landingFanfare;
    }
  }

  Future<void> _openBoatBuilder() async {
    widget.soundManager.play(SoundEffect.starChime);
    final result = await Navigator.of(context).push<BoatDesign>(
      PageRouteBuilder<BoatDesign>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, animation, secondaryAnimation) => FadeTransition(
          opacity: animation,
          child: BoatCreatorScreen(
            initialDesign: _engine.state.boatDesign,
            soundManager: widget.soundManager,
          ),
        ),
      ),
    );
    if (result != null && mounted) {
      _engine.setBoatDesign(result);
      widget.progress?.saveBoatDesign(result);
      _flushSoundCues();
      setState(() {});
    }
  }

  void _handleCanvasTap(TapUpDetails details, Size size) {
    final normX = (details.localPosition.dx / size.width).clamp(0.0, 1.0);
    final normY = (details.localPosition.dy / size.height).clamp(0.0, 1.0);
    _engine.handleWorldTap(normX, normY, size.width, size.height);
    _flushSoundCues();
  }

  void _handleHorizontalDrag(DragUpdateDetails details, Size size) {
    final normX = (details.localPosition.dx / size.width).clamp(0.0, 1.0);
    _engine.setSteerTarget(normX);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return Stack(
            children: [
              // Interactive split sky/underwater ocean world canvas.
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) => _handleCanvasTap(details, size),
                  onHorizontalDragUpdate: (details) =>
                      _handleHorizontalDrag(details, size),
                  child: CustomPaint(
                    size: size,
                    painter: BoatWorldPainter(state: _engine.state),
                  ),
                ),
              ),

              // Toddler-friendly 2x3 captain HUD.
              Positioned.fill(
                child: BoatHud(
                  state: _engine.state,
                  onSailOrTurbo: () {
                    _engine.triggerSailOrTurbo();
                    _flushSoundCues();
                  },
                  onWaterCannon: () {
                    _engine.triggerWaterCannon();
                    _flushSoundCues();
                  },
                  onTreasureScoop: () {
                    _engine.triggerTreasureScoop();
                    _flushSoundCues();
                  },
                  onWhaleShow: () {
                    _engine.triggerWhaleShow();
                    _flushSoundCues();
                  },
                  onBigWave: () {
                    _engine.triggerBigWave();
                    _flushSoundCues();
                  },
                  onCycleMood: () {
                    _engine.cycleOceanMood();
                    _flushSoundCues();
                  },
                  onStartNewQuest: () {
                    _engine.startNewQuest();
                    _flushSoundCues();
                    setState(() {});
                  },
                ),
              ),

              // Pinned top bar: Home, status pill, Build button, Mute button.
              Align(
                alignment: Alignment.topCenter,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: SizedBox(
                      height: 56,
                      child: Row(
                        children: [
                          _TopCircleButton(
                            icon: Icons.home_rounded,
                            semanticLabel: 'Home',
                            onTap: () => Navigator.of(context).maybePop(),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Center(
                              child: BoatStatusPill(
                                mood: _engine.state.mood,
                                treasuresCollected:
                                    _engine.state.treasuresCollected,
                                splashesCount: _engine.state.splashesCount,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _TopCircleButton(
                            key: const ValueKey('btn-build-boat'),
                            icon: Icons.build_rounded,
                            iconColor: const Color(0xFFFFDE59),
                            semanticLabel: 'Build boat',
                            onTap: _openBoatBuilder,
                          ),
                          const SizedBox(width: 8),
                          ValueListenableBuilder<bool>(
                            valueListenable: widget.soundManager.isMuted,
                            builder: (context, muted, _) {
                              return _TopCircleButton(
                                icon: muted
                                    ? Icons.volume_off_rounded
                                    : Icons.volume_up_rounded,
                                iconColor: muted
                                    ? const Color(0xFFFF8A80)
                                    : Colors.white,
                                semanticLabel:
                                    muted ? 'Unmute sound' : 'Mute sound',
                                onTap: widget.soundManager.toggleMute,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TopCircleButton extends StatelessWidget {
  const _TopCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
    this.iconColor = Colors.white,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(99),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF0E1D44).withValues(alpha: 0.48),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.45),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, color: iconColor, size: 25),
          ),
        ),
      ),
    );
  }
}
