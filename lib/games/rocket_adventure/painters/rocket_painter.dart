import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/rocket_phase.dart';
import '../models/rocket_state.dart';
import 'custom_rocket_renderer.dart';
import 'world_objects_painter.dart';

/// Paints exhaust particles, smoke, the striped rainbow parachute, and the
/// customizable storybook rocket rendered via [CustomRocketRenderer].
class RocketPainter {
  static const List<Color> _chuteColors = <Color>[
    Color(0xFFFF595E),
    Color(0xFFFFCA3A),
    Color(0xFF8AC926),
    Color(0xFF1982C4),
    Color(0xFFFF7EB6),
  ];

  static void paintParticles(Canvas canvas, Size size, RocketState state) {
    for (final p in state.flameParticles) {
      final x = size.width * (0.5 + p.x * 0.5);
      final y = RocketState.worldToScreenY(
        objectAltitude: p.altitude,
        cameraAltitude: state.altitude,
        viewportHeight: size.height,
      );
      if (y < -80 || y > size.height + 80) continue;

      final fade = (1.0 - p.progress).clamp(0.0, 1.0);
      if (p.isSpark) {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(p.age * 6.0);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: p.size * fade,
          innerRadius: p.size * fade * 0.45,
          paint: Paint()..color = Color(p.colorArgb).withValues(alpha: fade),
        );
        canvas.restore();
      } else {
        canvas.drawCircle(
          Offset(x, y),
          p.isSmoke ? p.size : p.size * (0.4 + fade * 0.7),
          Paint()
            ..color = Color(p.colorArgb).withValues(
              alpha: p.isSmoke ? fade * 0.58 : fade * 0.9,
            ),
        );
      }
    }
  }

  static void paintRocketAndParachute(
    Canvas canvas,
    Size size,
    RocketState state,
  ) {
    final rx = size.width * (0.5 + state.horizontalOffset * 0.5);
    final ry = size.height * RocketState.rocketScreenYFraction(state.altitude);

    // Draw detached drifting parachute right after touchdown.
    if (state.parachuteDetached && state.landedTimer < 5.0) {
      final dx = rx + state.parachuteDetachedOffsetX * size.width * 0.5;
      final dy = ry + state.parachuteDetachedOffsetY * 2.0 - 95;
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(0.28);
      _paintParachuteCanopy(
        canvas,
        1.0,
        fade: (1.0 - state.landedTimer / 5.0).clamp(0.0, 1.0),
      );
      canvas.restore();
    }

    canvas.save();
    canvas.translate(rx, ry);

    // Parachute swings gently above the rocket while gliding.
    if (state.phase == RocketPhase.parachuteGlide &&
        state.parachuteOpenAmount > 0.01) {
      final sway = math.sin(state.parachuteSwayPhase) * 0.14;
      canvas.save();
      canvas.rotate(sway);
      _paintParachuteWithCords(canvas, state.parachuteOpenAmount);
      canvas.restore();
    }

    // Main rocket rotation (tilt + 360° barrel roll + horn wiggle + dance sway).
    final hornWiggle = state.hornTimer > 0
        ? math.sin(state.hornTimer * 40.0) * 0.12
        : 0.0;
    final danceSway = state.isDancing
        ? math.sin(state.elapsedTime * 14.0) * 0.16
        : 0.0;
    canvas.rotate(state.tiltAngle + state.spinAngle + hornWiggle + danceSway);
    canvas.scale(state.squashX, state.squashY);

    // Cheerful pulsing rainbow disco aura behind the rocket while dancing!
    if (state.isDancing) {
      final pulse = 0.5 + 0.5 * math.sin(state.elapsedTime * 12.0);
      canvas.drawCircle(
        Offset.zero,
        66 + pulse * 14,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFF6BCB).withValues(alpha: 0.42),
              const Color(0xFF56CCF2).withValues(alpha: 0.28),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: 80)),
      );
    }

    final showFlame = state.phase == RocketPhase.ascending ||
        state.phase == RocketPhase.spaceFloat ||
        state.phase == RocketPhase.warping;
    final turbo = state.isBoosting || state.phase == RocketPhase.warping;
    final gentleFlame = state.phase == RocketPhase.spaceFloat && !turbo;

    CustomRocketRenderer.paintRocket(
      canvas,
      design: state.rocketDesign,
      mood: state.astronautMood,
      elapsedTime: state.elapsedTime,
      showFlame: showFlame,
      turbo: turbo,
      gentleFlame: gentleFlame,
      magicAuraIndex: state.rocketColorIndex,
      colorFlashTimer: state.colorFlashTimer,
    );

    canvas.restore();
  }

  static void _paintParachuteWithCords(Canvas canvas, double openAmount) {
    final eased = Curves.easeOutBack.transform(openAmount.clamp(0.0, 1.0));
    final canopyY = -124.0 * eased - 16.0;
    final halfWidth = 68.0 * eased;

    // Taut parachute cords connecting canopy edge to rocket nose shoulder.
    final cordPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.88)
      ..strokeWidth = 2.0;
    for (final frac in [-0.92, -0.46, 0.0, 0.46, 0.92]) {
      canvas.drawLine(
        Offset(halfWidth * frac, canopyY + 8),
        Offset(frac * 14, -44),
        cordPaint,
      );
    }

    canvas.save();
    canvas.translate(0, canopyY);
    _paintParachuteCanopy(canvas, eased);
    canvas.restore();
  }

  static void _paintParachuteCanopy(
    Canvas canvas,
    double scale, {
    double fade = 1.0,
  }) {
    final w = 148.0 * scale;
    final h = 112.0 * scale;
    if (w < 8) return;

    final canopyRect = Rect.fromCenter(
      center: const Offset(0, 10),
      width: w,
      height: h,
    );
    final panelCount = _chuteColors.length;

    // Draw colorful curved rainbow canopy slices.
    for (int i = 0; i < panelCount; i++) {
      final left = -w * 0.5 + (w / panelCount) * i;
      final segW = w / panelCount + 1.0;
      canvas.save();
      canvas.clipPath(
        Path()
          ..addArc(canopyRect, math.pi, math.pi)
          ..close(),
      );
      canvas.drawRect(
        Rect.fromLTWH(left, -h, segW, h * 1.3),
        Paint()..color = _chuteColors[i].withValues(alpha: fade),
      );
      canvas.restore();
    }

    // Crisp scalloped rim & highlight gloss.
    canvas.drawArc(
      canopyRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );
    canvas.drawLine(
      Offset(-w * 0.5, 10),
      Offset(w * 0.5, 10),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85 * fade)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
  }
}
