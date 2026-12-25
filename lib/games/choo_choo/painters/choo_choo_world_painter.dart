import 'package:material_ui/material_ui.dart';

import '../models/train_world.dart';
import 'choo_choo_scenery_painter.dart';
import 'custom_train_renderer.dart';

/// Master [CustomPainter] for Choo-Choo Express.
///
/// Orchestrates biome scenery, smoke puffs, the customizable side-scrolling
/// train aligned cleanly onto the rails, and foreground tunnel arches/balloons.
class ChooChooWorldPainter extends CustomPainter {
  ChooChooWorldPainter({required this.state});

  final TrainState state;

  @override
  void paint(Canvas canvas, Size size) {
    final railY = ChooChooSceneryPainter.railYFor(size);
    final trainCenterX = size.width * 0.50;
    final trainScale = (size.width / 375.0).clamp(0.85, 1.18);

    // 1. Parallax biome sky, hills, props, bridges, tunnel interior, track & station.
    ChooChooSceneryPainter.paintBackground(canvas, size, state);

    // 2. Smoke puffs rising from the engine chimney in the chosen smoke style.
    for (final puff in state.smokePuffs) {
      final pos = Offset(
        trainCenterX + puff.xOffset * trainScale,
        railY - puff.yOffset * trainScale,
      );
      CustomTrainRenderer.paintSmokeParticle(
        canvas,
        pos,
        smokeIndex: puff.smokeIndex,
        progress: puff.progress,
        size: puff.size * trainScale,
        colorArgb: puff.colorArgb,
        seedAngle: puff.seedAngle,
      );
    }

    // 3. Customizable train aligned so wheel bottoms rest at railY!
    canvas.save();
    canvas.translate(trainCenterX, railY - 40.0 * trainScale);
    canvas.scale(trainScale);

    // Subtle soft glow halo while turbo speed boost is active.
    if (state.turboGlowTimer > 0) {
      final alpha = (state.turboGlowTimer / 1.2).clamp(0.0, 1.0) * 0.35;
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(-10, -4), width: 320, height: 112),
        Paint()
          ..color = const Color(0xFFFFCA3A).withValues(alpha: alpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
    }

    CustomTrainRenderer.paintTrain(
      canvas,
      design: state.trainDesign,
      wheelAngle: state.wheelAngle,
      elapsedTime: state.elapsedTime,
      passengers: state.passengers,
      carHopOffsets: state.carHopOffsets,
      engineHopOffset: state.engineHopOffset,
      whistleSquash: state.whistleTimer > 0
          ? (state.whistleTimer / 0.55).clamp(0.0, 1.0)
          : 0.0,
      headlightOn: state.headlightAmount > 0.08,
      showSmokePreview: false,
    );
    canvas.restore();

    // 4. Foreground tunnel arch, balloons, boarding leap, confetti, snow & flash.
    ChooChooSceneryPainter.paintForeground(canvas, size, state);
  }

  @override
  bool shouldRepaint(covariant ChooChooWorldPainter oldDelegate) => true;
}
