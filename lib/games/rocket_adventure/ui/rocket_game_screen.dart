import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/sound_manager.dart';
import '../../../core/widgets/top_bar_controls.dart';
import '../engine/rocket_sim_engine.dart';
import '../models/rocket_phase.dart';
import '../painters/rocket_world_painter.dart';
import 'rocket_hud.dart';

/// Main interactive screen for Rocket Adventure.
///
/// Runs a smooth [Ticker]-driven simulation loop, drains audio cues safely to
/// [SoundManager], supports tap/drag steering and interactive world props.
class RocketGameScreen extends StatefulWidget {
  const RocketGameScreen({
    super.key,
    required this.soundManager,
    this.engine,
  });

  final SoundManager soundManager;

  /// Optional injected engine (helpful for tests).
  final RocketSimEngine? engine;

  @override
  State<RocketGameScreen> createState() => _RocketGameScreenState();
}

class _RocketGameScreenState extends State<RocketGameScreen>
    with SingleTickerProviderStateMixin {
  late final RocketSimEngine _engine;
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  @override
  void initState() {
    super.initState();
    _engine = widget.engine ?? RocketSimEngine();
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
              // Interactive painted sky/space/rocket canvas.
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

              // Toddler-friendly HUD + phase-aware controls.
              Positioned.fill(
                child: RocketHud(
                  state: _engine.state,
                  onLaunch: () {
                    _engine.triggerLaunch();
                    _flushSoundCues();
                    setState(() {});
                  },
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
                  onReturnHome: () {
                    _engine.triggerReturnHome();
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

              // Top Home button, star badge, and mute toggle.
              TopBarControls(
                soundManager: widget.soundManager,
                showHomeButton: true,
                onHomePressed: () => Navigator.of(context).maybePop(),
                centerWidget: StarCounterBadge(
                  count: _engine.state.starsCollected,
                  bounce: _engine.state.starBadgeBounce,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
