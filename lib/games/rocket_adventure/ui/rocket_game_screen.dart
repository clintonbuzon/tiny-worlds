import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/sound_manager.dart';
import '../../../core/storage/progress_store.dart';
import '../../../core/widgets/top_bar_controls.dart';
import '../engine/rocket_sim_engine.dart';
import '../models/rocket_design.dart';
import '../models/rocket_phase.dart';
import '../painters/rocket_world_painter.dart';
import 'rocket_creator_screen.dart';
import 'rocket_hud.dart';

/// Main interactive screen for Rocket Adventure.
///
/// Runs a smooth [Ticker]-driven simulation loop, drains audio cues safely to
/// [SoundManager], opens the 4-area [RocketCreatorScreen], and handles planet
/// travel and toddler toy controls.
class RocketGameScreen extends StatefulWidget {
  const RocketGameScreen({
    super.key,
    required this.soundManager,
    this.engine,
    this.progress,
  });

  final SoundManager soundManager;

  /// Optional injected engine (helpful for tests).
  final RocketSimEngine? engine;

  /// Optional cross-game persistence store.
  final TinyWorldsProgress? progress;

  @override
  State<RocketGameScreen> createState() => _RocketGameScreenState();
}

class _RocketGameScreenState extends State<RocketGameScreen>
    with SingleTickerProviderStateMixin {
  late final RocketSimEngine _engine;
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  RocketPhase _lastPhase = RocketPhase.onPad;

  @override
  void initState() {
    super.initState();
    _engine = widget.engine ??
        RocketSimEngine(
          initialDesign: widget.progress?.rocketDesign,
          initialVisitedPlanets: widget.progress?.visitedPlanets,
        );
    _lastPhase = _engine.state.phase;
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
    if (_lastPhase != RocketPhase.landed &&
        _engine.state.phase == RocketPhase.landed) {
      widget.progress?.recordVisitedPlanet(_engine.state.currentPlanet);
      widget.progress?.addStars(_engine.state.starsCollected);
      if (_engine.state.missionDeliveredThisFlight) {
        widget.progress?.recordRocketMissionComplete(bonusStars: 0);
      }
    }
    _lastPhase = _engine.state.phase;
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

  SoundEffect _mapCue(SoundCue cue) {
    switch (cue) {
      case SoundCue.countdownBeep:
        return SoundEffect.countdownBeep;
      case SoundCue.launchBlast:
        return SoundEffect.launchBlast;
      case SoundCue.boostWhoosh:
        return SoundEffect.boostWhoosh;
      case SoundCue.spinWhee:
        return SoundEffect.spinWhee;
      case SoundCue.hornToot:
        return SoundEffect.hornToot;
      case SoundCue.starChime:
        return SoundEffect.starChime;
      case SoundCue.parachutePop:
        return SoundEffect.parachutePop;
      case SoundCue.ufoGiggle:
        return SoundEffect.ufoGiggle;
      case SoundCue.landingFanfare:
        return SoundEffect.landingFanfare;
      case SoundCue.warpZoom:
        return SoundEffect.warpZoom;
      case SoundCue.fireworkPop:
        return SoundEffect.fireworkPop;
      case SoundCue.colorMagic:
        return SoundEffect.colorMagic;
      case SoundCue.musicJingle:
        return SoundEffect.musicJingle;
    }
  }

  Future<void> _openRocketBuilder() async {
    widget.soundManager.play(SoundEffect.starChime);
    final result = await Navigator.of(context).push<RocketDesign>(
      PageRouteBuilder<RocketDesign>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, animation, secondaryAnimation) => FadeTransition(
          opacity: animation,
          child: RocketCreatorScreen(
            initialDesign: _engine.state.rocketDesign,
            soundManager: widget.soundManager,
          ),
        ),
      ),
    );
    if (result != null && mounted) {
      _engine.setRocketDesign(result);
      widget.progress?.saveRocketDesign(result);
      _flushSoundCues();
      setState(() {});
    }
  }

  void _handleCanvasTap(TapUpDetails details, Size size) {
    final normX = (details.localPosition.dx / size.width) * 2.0 - 1.0;
    final normY = details.localPosition.dy / size.height;
    _engine.handleWorldTap(normX, normY, size.height);
    _flushSoundCues();
  }

  void _handleCanvasDrag(DragUpdateDetails details, Size size) {
    final normX = (details.localPosition.dx / size.width) * 2.0 - 1.0;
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
              // Interactive painted sky/space/planet/rocket canvas.
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) => _handleCanvasTap(details, size),
                  onHorizontalDragUpdate: (details) =>
                      _handleCanvasDrag(details, size),
                  child: CustomPaint(
                    size: size,
                    painter: RocketWorldPainter(state: _engine.state),
                  ),
                ),
              ),

              // Toddler-friendly HUD + planet selector + 6 toy buttons.
              Positioned.fill(
                child: RocketHud(
                  state: _engine.state,
                  onLaunch: () {
                    _engine.triggerLaunch();
                    _flushSoundCues();
                    setState(() {});
                  },
                  onOpenBuilder: _openRocketBuilder,
                  onBoostTap: () {
                    _engine.triggerBoost();
                    _flushSoundCues();
                  },
                  onBoostHoldStart: () {
                    _engine.setBoostHeld(true);
                    _flushSoundCues();
                  },
                  onBoostHoldEnd: () => _engine.setBoostHeld(false),
                  onSpin: () {
                    _engine.triggerSpin();
                    _flushSoundCues();
                  },
                  onHorn: () {
                    _engine.triggerHorn();
                    _flushSoundCues();
                  },
                  onFireworks: () {
                    _engine.triggerFireworks();
                    _flushSoundCues();
                  },
                  onMagicGlow: () {
                    _engine.triggerMagicGlow();
                    _flushSoundCues();
                  },
                  onDance: () {
                    _engine.triggerDance();
                    _flushSoundCues();
                  },
                  onTravelToPlanet: (planet) {
                    _engine.travelToPlanet(planet);
                    _flushSoundCues();
                  },
                  onParachute: () {
                    _engine.triggerParachute();
                    _flushSoundCues();
                  },
                  onPlayAgain: () {
                    _engine.triggerPlayAgain();
                    _flushSoundCues();
                  },
                ),
              ),

              // Top Home button, planet + star badge, and mute toggle.
              TopBarControls(
                soundManager: widget.soundManager,
                showHomeButton: true,
                onHomePressed: () => Navigator.of(context).maybePop(),
                centerWidget: StarCounterBadge(
                  count: _engine.state.starsCollected,
                  bounce: _engine.state.starBadgeBounce,
                  planet: _engine.state.currentPlanet,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
