import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/rocket_state.dart';
import 'launchpad_painter.dart';
import 'rocket_painter.dart';
import 'sky_space_painter.dart';
import 'world_objects_painter.dart';

/// Master [CustomPainter] for the Rocket Adventure canvas.
///
/// Orchestrates sky/space backdrop, curved Earth, rolling meadow launchpad,
/// world objects, exhaust particles, rocket + parachute, and celebration FX.
class RocketWorldPainter extends CustomPainter {
  RocketWorldPainter({required this.state});

  final RocketState state;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    // Subtle tactile screen shake on countdown rumble, liftoff, and boost.
    if (state.screenShake > 0.1) {
      final dx = math.sin(state.elapsedTime * 68.0) * state.screenShake;
      final dy = math.cos(state.elapsedTime * 83.0) * state.screenShake * 0.65;
      canvas.translate(dx, dy);
    }

    SkySpacePainter.paint(canvas, size, state);
    WorldObjectsPainter.paintBackgroundLayer(canvas, size, state);
    LaunchpadPainter.paint(canvas, size, state);
    RocketPainter.paintParticles(canvas, size, state);
    RocketPainter.paintRocketAndParachute(canvas, size, state);
    WorldObjectsPainter.paintForegroundParticles(canvas, size, state);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant RocketWorldPainter oldDelegate) => true;
}
