import 'package:material_ui/material_ui.dart';

import '../models/boat_world.dart';
import 'custom_boat_renderer.dart';
import 'ocean_scenery_painter.dart';

/// Composite painter for Ocean Boats:
/// 1. Background sky, mood celestial features, islands, whale, dolphins, back waves
/// 2. Trailing custom wake particles behind the boat stern
/// 3. Player's customized rocking boat riding the waves (+ surf boost)
/// 4. Translucent front ocean waves, underwater sea creatures, treasures, scoop,
///    surface toys, water cannon spray, and celebration sparkles
class BoatWorldPainter extends CustomPainter {
  BoatWorldPainter({required this.state});

  final BoatState state;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Sky & distant ocean background.
    OceanSceneryPainter.paintBackground(canvas, size, state);

    final waterlineY = size.height * OceanSceneryPainter.waterlineYFraction;
    final bigWaveBoost = OceanSceneryPainter.bigWaveBoostFor(state);

    // 2. Trailing custom wake particles behind the boat.
    for (final p in state.wakeParticles) {
      final sx = OceanSceneryPainter.worldToScreenX(
        p.worldX,
        state.distance,
        size.width,
        state.boatScreenXFrac,
      );
      if (sx < -60 || sx > size.width + 60) continue;
      final waveAtP = OceanSceneryPainter.waveOffsetAt(
        sx,
        state.distance,
        state.elapsedTime,
        bigWaveBoost: bigWaveBoost,
      );
      final sy = waterlineY + waveAtP + p.yOffset;
      final progress = (p.age / p.maxAge).clamp(0.0, 1.0);
      CustomBoatRenderer.paintWakeParticle(
        canvas,
        Offset(sx, sy),
        wakeIndex: p.wakeIndex,
        progress: progress,
        size: p.size,
        colorArgb: p.colorArgb,
        seedAngle: p.seedAngle,
      );
    }

    // 3. Player's customized boat riding the animated wave crest.
    final boatX = size.width * state.boatScreenXFrac;
    final waveY = OceanSceneryPainter.waveOffsetAt(
      boatX,
      state.distance,
      state.elapsedTime,
      bigWaveBoost: bigWaveBoost,
    );
    final boatY = waterlineY + waveY - 18.0 - state.boatSurfOffset;

    canvas.save();
    canvas.translate(boatX, boatY);
    CustomBoatRenderer.paintBoat(
      canvas,
      design: state.boatDesign,
      elapsedTime: state.elapsedTime,
      waveRockAngle: state.waveRockAngle,
      hornSquash: state.hornTimer.clamp(0.0, 1.0),
      lanternOn: state.lanternAmount > 0.25,
      showWakePreview: false,
      facingRight: state.facingRight,
    );
    canvas.restore();

    // 4. Translucent underwater world, creatures, treasures, scoop, & foreground spray.
    OceanSceneryPainter.paintUnderwaterAndForeground(canvas, size, state);
  }

  @override
  bool shouldRepaint(covariant BoatWorldPainter oldDelegate) => true;
}
