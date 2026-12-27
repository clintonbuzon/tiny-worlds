import 'package:material_ui/material_ui.dart';

import '../models/plane_world.dart';
import 'custom_plane_renderer.dart';
import 'sky_scenery_painter.dart';

/// Composite painter for Sky Pilots:
/// 1. Sky backdrop, hills, delivery houses, drop-aim guide, clouds, balloons, hoop backs
/// 2. Custom skywriting trail particles behind the airplane
/// 3. Player's customized airplane pitching, spinning propeller, and looping
/// 4. Golden sky hoop fronts, falling parachute parcels, silly balloons, sparkles,
///    and airshow finale banner
class PlaneWorldPainter extends CustomPainter {
  PlaneWorldPainter({required this.state});

  final PlaneState state;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Background sky, landmarks, clouds, balloons, and hoop back-halves.
    SkySceneryPainter.paintBackground(canvas, size, state);

    // 2. Trailing custom skywriting / exhaust particles behind the plane.
    for (final p in state.trailParticles) {
      final sx = SkySceneryPainter.worldToScreenX(
        p.worldX,
        state.distance,
        size.width,
      );
      if (sx < -60 || sx > size.width + 60) continue;
      final sy = p.screenYFrac * size.height;
      final progress = (p.age / p.maxAge).clamp(0.0, 1.0);
      CustomPlaneRenderer.paintTrailParticle(
        canvas,
        Offset(sx, sy),
        trailIndex: p.trailIndex,
        progress: progress,
        size: p.size,
        colorArgb: p.colorArgb,
        seedAngle: p.seedAngle,
      );
    }

    // 3. Player's customized airplane flying smoothly at altitudeFrac.
    final planeX = size.width * SkySceneryPainter.planeScreenXFraction;
    final planeY = size.height * state.altitudeFrac;

    canvas.save();
    canvas.translate(planeX, planeY);
    CustomPlaneRenderer.paintPlane(
      canvas,
      design: state.planeDesign,
      elapsedTime: state.elapsedTime,
      pitchAngle: state.pitchAngle,
      propellerAngle: state.propellerAngle,
      honkSquash: state.honkTimer.clamp(0.0, 1.0),
      isTurbo: state.isTurbo,
      headlightOn: state.headlightAmount > 0.25,
      showTrailPreview: false,
    );
    canvas.restore();

    // 4. Hoop front-halves (so plane threads through!), parcels, confetti & finale banner.
    SkySceneryPainter.paintForeground(canvas, size, state);
  }

  @override
  bool shouldRepaint(covariant PlaneWorldPainter oldDelegate) => true;
}
