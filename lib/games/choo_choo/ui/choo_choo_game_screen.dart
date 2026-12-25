import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/sound_manager.dart';
import '../../../core/storage/progress_store.dart';
import '../engine/choo_choo_sim_engine.dart';
import '../models/train_design.dart';
import '../models/train_world.dart';
import '../painters/choo_choo_world_painter.dart';
import 'choo_choo_creator_screen.dart';
import 'choo_choo_hud.dart';

/// Main interactive screen for Choo-Choo Express.
///
/// Runs a smooth [Ticker]-driven side-scrolling train simulation, opens the
/// 4-area [ChooChooCreatorScreen], and handles direct world taps.
class ChooChooGameScreen extends StatefulWidget {
  const ChooChooGameScreen({
    super.key,
    required this.soundManager,
    this.engine,
    this.progress,
  });

  final SoundManager soundManager;

  /// Optional injected engine for testing.
  final ChooChooSimEngine? engine;

  /// Optional cross-game progress store for persisting design and route stars.
  final TinyWorldsProgress? progress;

  @override
  State<ChooChooGameScreen> createState() => _ChooChooGameScreenState();
}

class _ChooChooGameScreenState extends State<ChooChooGameScreen>
    with SingleTickerProviderStateMixin {
  late final ChooChooSimEngine _engine;
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  bool _lastRouteCompleted = false;

  @override
  void initState() {
    super.initState();
    _engine = widget.engine ??
        ChooChooSimEngine(initialDesign: widget.progress?.trainDesign);
    _lastRouteCompleted = _engine.state.routeCompleted;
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
    if (!_lastRouteCompleted && _engine.state.routeCompleted) {
      widget.progress?.recordTrainRouteComplete(
        bonusStars: _engine.state.routeStars,
      );
    }
    _lastRouteCompleted = _engine.state.routeCompleted;
    _flushSoundCues();
    if (mounted) {
      setState(() {});
    }
  }

  void _flushSoundCues() {
    for (final cue in _engine.takeSoundCues()) {
      widget.soundManager.play(_mapCue(cue));
    }
  }

  SoundEffect _mapCue(TrainSoundCue cue) {
    switch (cue) {
      case TrainSoundCue.whistle:
        return SoundEffect.trainWhistle;
      case TrainSoundCue.chug:
        return SoundEffect.trainChug;
      case TrainSoundCue.boing:
        return SoundEffect.trainBoing;
      case TrainSoundCue.stationBell:
        return SoundEffect.stationBell;
      case TrainSoundCue.starChime:
        return SoundEffect.starChime;
      case TrainSoundCue.fireworkPop:
        return SoundEffect.fireworkPop;
      case TrainSoundCue.colorMagic:
        return SoundEffect.colorMagic;
      case TrainSoundCue.landingFanfare:
        return SoundEffect.landingFanfare;
    }
  }

  Future<void> _openTrainBuilder() async {
    widget.soundManager.play(SoundEffect.starChime);
    final result = await Navigator.of(context).push<TrainDesign>(
      PageRouteBuilder<TrainDesign>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, animation, secondaryAnimation) => FadeTransition(
          opacity: animation,
          child: ChooChooCreatorScreen(
            initialDesign: _engine.state.trainDesign,
            soundManager: widget.soundManager,
          ),
        ),
      ),
    );
    if (result != null && mounted) {
      _engine.setTrainDesign(result);
      widget.progress?.saveTrainDesign(result);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return Stack(
            children: [
              // Interactive side-scrolling train world canvas.
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) => _handleCanvasTap(details, size),
                  child: CustomPaint(
                    size: size,
                    painter: ChooChooWorldPainter(state: _engine.state),
                  ),
                ),
              ),

              // Toddler-friendly 2x3 conductor HUD.
              Positioned.fill(
                child: ChooChooHud(
                  state: _engine.state,
                  onStop: () {
                    _engine.triggerStop();
                    _flushSoundCues();
                  },
                  onGoOrTurbo: () {
                    _engine.triggerGoOrTurbo();
                    _flushSoundCues();
                  },
                  onJump: () {
                    _engine.triggerJump();
                    _flushSoundCues();
                  },
                  onWhistle: () {
                    _engine.triggerWhistle();
                    _flushSoundCues();
                  },
                  onBalloonShower: () {
                    _engine.triggerBalloonShower();
                    _flushSoundCues();
                  },
                  onCycleBiome: () {
                    _engine.cycleBiome();
                    _flushSoundCues();
                  },
                  onStartNewRoute: () {
                    _engine.startNewRoute();
                    _lastRouteCompleted = _engine.state.routeCompleted;
                    _flushSoundCues();
                    setState(() {});
                  },
                ),
              ),

              // Pinned top bar: Home, status pill, Build pill, Mute pill.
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
                              child: TrainStatusPill(
                                biome: _engine.state.biome,
                                passengersCount:
                                    _engine.state.passengers.length,
                                balloonsPopped: _engine.state.balloonsPopped,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _TopCircleButton(
                            key: const ValueKey('btn-build-train'),
                            icon: Icons.build_rounded,
                            iconColor: const Color(0xFFFFDE59),
                            semanticLabel: 'Build train',
                            onTap: _openTrainBuilder,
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
