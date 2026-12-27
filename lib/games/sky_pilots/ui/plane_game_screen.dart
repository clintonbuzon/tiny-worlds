import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/sound_manager.dart';
import '../../../core/storage/progress_store.dart';
import '../engine/plane_sim_engine.dart';
import '../models/plane_design.dart';
import '../models/plane_world.dart';
import '../painters/plane_world_painter.dart';
import 'plane_creator_screen.dart';
import 'plane_hud.dart';

/// Main interactive screen for Sky Pilots.
///
/// Runs a smooth [Ticker]-driven side-scrolling flight simulation, supports
/// tap and vertical drag altitude steering, opens the 4-area
/// [PlaneCreatorScreen], and syncs builds/stars/flights to [TinyWorldsProgress].
class PlaneGameScreen extends StatefulWidget {
  const PlaneGameScreen({
    super.key,
    required this.soundManager,
    this.progress,
    this.engine,
  });

  final SoundManager soundManager;

  /// Optional cross-game persistence store for saving plane designs and flights.
  final TinyWorldsProgress? progress;

  /// Optional injected engine for testing.
  final PlaneSimEngine? engine;

  @override
  State<PlaneGameScreen> createState() => _PlaneGameScreenState();
}

class _PlaneGameScreenState extends State<PlaneGameScreen>
    with SingleTickerProviderStateMixin {
  late final PlaneSimEngine _engine;
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  int _lastFlightStars = 0;
  bool _lastFlightCompleted = false;

  @override
  void initState() {
    super.initState();
    _engine = widget.engine ??
        PlaneSimEngine(initialDesign: widget.progress?.planeDesign);
    _lastFlightStars = _engine.state.flightStars;
    _lastFlightCompleted = _engine.state.flightCompleted;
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
    _syncProgress();
    _flushSoundCues();
    if (mounted) {
      setState(() {});
    }
  }

  void _syncProgress() {
    final currentStars = _engine.state.flightStars;
    if (currentStars > _lastFlightStars) {
      widget.progress?.addStars(currentStars - _lastFlightStars);
    }
    _lastFlightStars = currentStars;

    final completed = _engine.state.flightCompleted;
    if (!_lastFlightCompleted && completed) {
      // Stars were already credited via flightStars delta above.
      widget.progress?.recordPlaneFlightComplete(bonusStars: 0);
    }
    _lastFlightCompleted = completed;
  }

  void _flushSoundCues() {
    for (final cue in _engine.takeSoundCues()) {
      widget.soundManager.play(_mapCue(cue));
    }
  }

  SoundEffect _mapCue(PlaneSoundCue cue) {
    switch (cue) {
      case PlaneSoundCue.whoosh:
        return SoundEffect.planeWhoosh;
      case PlaneSoundCue.loop:
        return SoundEffect.planeLoop;
      case PlaneSoundCue.ringChime:
        return SoundEffect.planeRing;
      case PlaneSoundCue.dropParcel:
        return SoundEffect.planeDrop;
      case PlaneSoundCue.boing:
        return SoundEffect.trainBoing;
      case PlaneSoundCue.starChime:
        return SoundEffect.starChime;
      case PlaneSoundCue.fireworkPop:
        return SoundEffect.fireworkPop;
      case PlaneSoundCue.colorMagic:
        return SoundEffect.colorMagic;
      case PlaneSoundCue.landingFanfare:
        return SoundEffect.landingFanfare;
    }
  }

  Future<void> _openPlaneBuilder() async {
    widget.soundManager.play(SoundEffect.starChime);
    final result = await Navigator.of(context).push<PlaneDesign>(
      PageRouteBuilder<PlaneDesign>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, animation, secondaryAnimation) => FadeTransition(
          opacity: animation,
          child: PlaneCreatorScreen(
            initialDesign: _engine.state.planeDesign,
            soundManager: widget.soundManager,
          ),
        ),
      ),
    );
    if (result != null && mounted) {
      _engine.setPlaneDesign(result);
      widget.progress?.savePlaneDesign(result);
      _flushSoundCues();
      setState(() {});
    }
  }

  void _handleCanvasTap(TapUpDetails details, Size size) {
    final normX = (details.localPosition.dx / size.width).clamp(0.0, 1.0);
    final normY = (details.localPosition.dy / size.height).clamp(0.0, 1.0);
    _engine.handleWorldTap(normX, normY, size.width, size.height);
    _syncProgress();
    _flushSoundCues();
  }

  void _handleVerticalDrag(DragUpdateDetails details, Size size) {
    final normY = (details.localPosition.dy / size.height).clamp(0.0, 1.0);
    _engine.setAltitudeTarget(normY);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return Stack(
            children: [
              // Interactive side-scrolling sky adventure canvas.
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) => _handleCanvasTap(details, size),
                  onVerticalDragUpdate: (details) =>
                      _handleVerticalDrag(details, size),
                  child: CustomPaint(
                    size: size,
                    painter: PlaneWorldPainter(state: _engine.state),
                  ),
                ),
              ),

              // Toddler-friendly 2x3 pilot HUD & mission checklist.
              Positioned.fill(
                child: PlaneHud(
                  state: _engine.state,
                  onClimbUp: () {
                    _engine.climbUp();
                    _flushSoundCues();
                  },
                  onDiveDown: () {
                    _engine.diveDown();
                    _flushSoundCues();
                  },
                  onAirDrop: () {
                    _engine.triggerAirDrop();
                    _flushSoundCues();
                  },
                  onLoop: () {
                    _engine.triggerLoop();
                    _syncProgress();
                    _flushSoundCues();
                  },
                  onTurbo: () {
                    _engine.triggerTurbo();
                    _flushSoundCues();
                  },
                  onCycleMood: () {
                    _engine.cycleSkyMood();
                    _flushSoundCues();
                  },
                  onStartNewFlight: () {
                    _engine.startNewFlight();
                    _lastFlightStars = _engine.state.flightStars;
                    _lastFlightCompleted = _engine.state.flightCompleted;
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
                              child: PlaneStatusPill(
                                mood: _engine.state.mood,
                                ringsCleared: _engine.state.ringsCleared,
                                flightStars: _engine.state.flightStars,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _TopCircleButton(
                            key: const ValueKey('btn-build-plane'),
                            icon: Icons.build_rounded,
                            iconColor: const Color(0xFFFFDE59),
                            semanticLabel: 'Build plane',
                            onTap: _openPlaneBuilder,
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
