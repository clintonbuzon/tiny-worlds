import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/rocket_phase.dart';
import '../models/rocket_state.dart';
import 'world_objects_painter.dart';

/// Paints exhaust particles, smoke, the striped rainbow parachute, and the
/// plump illustrated storybook rocket with its expressive smiling astronaut.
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
      _paintParachuteCanopy(canvas, 1.0, fade: (1.0 - state.landedTimer / 5.0).clamp(0.0, 1.0));
      canvas.restore();
    }

    canvas.save();
    canvas.translate(rx, ry);

    // Parachute swings gently above the rocket while gliding.
    if (state.phase == RocketPhase.parachuteGlide && state.parachuteOpenAmount > 0.01) {
      final sway = math.sin(state.parachuteSwayPhase) * 0.14;
      canvas.save();
      canvas.rotate(sway);
      _paintParachuteWithCords(canvas, state.parachuteOpenAmount);
      canvas.restore();
    }

    // Main rocket rotation (tilt + 360° barrel roll spin + horn wiggle).
    final hornWiggle = state.hornTimer > 0
        ? math.sin(state.hornTimer * 40.0) * 0.12
        : 0.0;
    canvas.rotate(state.tiltAngle + state.spinAngle + hornWiggle);
    canvas.scale(state.squashX, state.squashY);

    // Active thruster flame plume.
    if (state.phase == RocketPhase.ascending ||
        (state.phase == RocketPhase.spaceFloat && state.isBoosting)) {
      _paintFlamePlume(
        canvas,
        state.elapsedTime,
        turbo: state.isBoosting,
      );
    } else if (state.phase == RocketPhase.spaceFloat) {
      _paintFlamePlume(canvas, state.elapsedTime, turbo: false, gentle: true);
    }

    _paintRocketBody(canvas, state.astronautMood, state.elapsedTime);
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

    final canopyRect = Rect.fromCenter(center: Offset(0, 10), width: w, height: h);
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

  static void _paintFlamePlume(
    Canvas canvas,
    double t, {
    required bool turbo,
    bool gentle = false,
  }) {
    final flicker = math.sin(t * 36.0) * (turbo ? 12.0 : 6.0);
    final len = gentle
        ? 22.0 + math.sin(t * 14.0) * 4.0
        : (turbo ? 78.0 : 48.0) + flicker;
    final w = gentle ? 14.0 : (turbo ? 28.0 : 21.0);

    // Outer glow aura.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, 56 + len * 0.35), width: w * 2.1, height: len * 1.25),
      Paint()
        ..color = (turbo ? const Color(0xFFFF6BCB) : const Color(0xFFFF9800))
            .withValues(alpha: gentle ? 0.25 : 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    if (turbo) {
      // Rainbow outer halo flame during Turbo Boost!
      final rainbow = Path()
        ..moveTo(-w * 1.15, 50)
        ..lineTo(w * 1.15, 50)
        ..lineTo(0, 54 + len * 1.12)
        ..close();
      canvas.drawPath(
        rainbow,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF56CCF2),
              Color(0xFFB388FF),
              Color(0xFFFF6B9D),
            ],
          ).createShader(Rect.fromLTWH(-w, 50, w * 2, len * 1.2)),
      );
    }

    final outer = Path()
      ..moveTo(-w, 50)
      ..lineTo(w, 50)
      ..lineTo(0, 52 + len)
      ..close();
    canvas.drawPath(outer, Paint()..color = const Color(0xFFFF6D2E));

    final mid = Path()
      ..moveTo(-w * 0.65, 50)
      ..lineTo(w * 0.65, 50)
      ..lineTo(0, 52 + len * 0.72)
      ..close();
    canvas.drawPath(mid, Paint()..color = const Color(0xFFFFCE3B));

    final core = Path()
      ..moveTo(-w * 0.34, 50)
      ..lineTo(w * 0.34, 50)
      ..lineTo(0, 52 + len * 0.42)
      ..close();
    canvas.drawPath(core, Paint()..color = const Color(0xFFFFFCE0));
  }

  static void _paintRocketBody(
    Canvas canvas,
    AstronautMood mood,
    double t,
  ) {
    // Swept side fins (coral red).
    final leftFin = Path()
      ..moveTo(-26, 12)
      ..quadraticBezierTo(-56, 36, -50, 60)
      ..lineTo(-22, 46)
      ..close();
    final rightFin = Path()
      ..moveTo(26, 12)
      ..quadraticBezierTo(56, 36, 50, 60)
      ..lineTo(22, 46)
      ..close();
    canvas.drawPath(leftFin, Paint()..color = const Color(0xFFFF594E));
    canvas.drawPath(rightFin, Paint()..color = const Color(0xFFE6453C));

    // Metallic thruster nozzle.
    final nozzle = Path()
      ..moveTo(-16, 44)
      ..lineTo(16, 44)
      ..lineTo(22, 56)
      ..lineTo(-22, 56)
      ..close();
    canvas.drawPath(nozzle, Paint()..color = const Color(0xFF607089));
    canvas.drawLine(
      const Offset(-18, 52),
      const Offset(18, 52),
      Paint()
        ..color = const Color(0xFF8FA1BA)
        ..strokeWidth = 2.5,
    );

    // Main plump storybook fuselage clipped to smooth egg-rocket shape.
    final bodyPath = Path()
      ..moveTo(0, -68)
      ..cubicTo(24, -46, 34, -8, 32, 34)
      ..quadraticBezierTo(30, 50, 16, 50)
      ..lineTo(-16, 50)
      ..quadraticBezierTo(-30, 50, -32, 34)
      ..cubicTo(-34, -8, -24, -46, 0, -68)
      ..close();

    canvas.save();
    canvas.clipPath(bodyPath);

    // Warm cream gradient body with subtle 3D rounding.
    canvas.drawRect(
      const Rect.fromLTWH(-36, -72, 72, 126),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFFFFDF7),
            Color(0xFFFFF6E4),
            Color(0xFFE4DCC8),
          ],
          stops: [0.0, 0.58, 1.0],
        ).createShader(const Rect.fromLTWH(-36, -72, 72, 126)),
    );

    // Glossy coral nose cone.
    canvas.drawRect(
      const Rect.fromLTWH(-36, -72, 72, 42),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFFF7C6E),
            Color(0xFFFF594E),
            Color(0xFFD93E35),
          ],
        ).createShader(const Rect.fromLTWH(-36, -72, 72, 42)),
    );

    // Sunny yellow accent stripe.
    canvas.drawRect(
      const Rect.fromLTWH(-36, 26, 72, 12),
      Paint()..color = const Color(0xFFFFD63B),
    );
    // Cute tiny blue rivet dots along lower collar.
    for (final rx in [-20.0, -10.0, 0.0, 10.0, 20.0]) {
      canvas.drawCircle(
        Offset(rx, 43),
        1.8,
        Paint()..color = const Color(0xFF9EAAC0),
      );
    }
    canvas.restore();

    // Subtle crisp outline around rocket body.
    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = const Color(0xFF1F2B44).withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Center little fin on front of lower body.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-5, 22, 10, 38),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFFF594E),
    );

    // Gloss specular highlight on left side.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-16, -34), width: 6, height: 18),
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );

    // Big glass porthole with our adorable expressive astronaut!
    const portCenter = Offset(0, -4);
    canvas.drawCircle(portCenter, 21, Paint()..color = const Color(0xFF326AD6));
    canvas.drawCircle(portCenter, 17, Paint()..color = const Color(0xFF8BE5FF));

    // Clip face inside porthole.
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: portCenter, radius: 16.5)));
    _paintAstronaut(canvas, portCenter, mood, t);
    canvas.restore();

    // Glass reflection curve.
    canvas.drawArc(
      Rect.fromCircle(center: portCenter, radius: 13.5),
      math.pi * 1.12,
      math.pi * 0.42,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
  }

  static void _paintAstronaut(
    Canvas canvas,
    Offset center,
    AstronautMood mood,
    double t,
  ) {
    // Little white space suit shoulders.
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(0, 14), width: 28, height: 18),
      Paint()..color = Colors.white,
    );
    // Warm skin face.
    canvas.drawCircle(
      center.translate(0, 1),
      10.5,
      Paint()..color = const Color(0xFFFFD8B5),
    );
    // Rosy cheeks.
    final cheek = Paint()..color = const Color(0xFFFF9A9A).withValues(alpha: 0.55);
    canvas.drawCircle(center.translate(-6, 3), 2.6, cheek);
    canvas.drawCircle(center.translate(6, 3), 2.6, cheek);

    final ink = Paint()..color = const Color(0xFF283044);
    switch (mood) {
      case AstronautMood.starryEyed:
        canvas.save();
        canvas.translate(center.dx - 4.2, center.dy - 1.2);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 3.1,
          innerRadius: 1.4,
          paint: Paint()..color = const Color(0xFFFFB703),
        );
        canvas.restore();
        canvas.save();
        canvas.translate(center.dx + 4.2, center.dy - 1.2);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 3.1,
          innerRadius: 1.4,
          paint: Paint()..color = const Color(0xFFFFB703),
        );
        canvas.restore();
        canvas.drawCircle(center.translate(0, 4.5), 2.8, ink);
        break;
      case AstronautMood.giggling:
        // Happy ^ ^ laughing eyes and big open grin.
        final eyeStroke = Paint()
          ..color = const Color(0xFF283044)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCenter(center: center.translate(-4, 0), width: 5, height: 4),
          math.pi,
          math.pi,
          false,
          eyeStroke,
        );
        canvas.drawArc(
          Rect.fromCenter(center: center.translate(4, 0), width: 5, height: 4),
          math.pi,
          math.pi,
          false,
          eyeStroke,
        );
        canvas.drawArc(
          Rect.fromCenter(center: center.translate(0, 3.5), width: 8, height: 6),
          0,
          math.pi,
          true,
          ink,
        );
        break;
      case AstronautMood.excited:
        canvas.drawCircle(center.translate(-4, -1.5), 2.2, ink);
        canvas.drawCircle(center.translate(4, -1.5), 2.2, ink);
        canvas.drawCircle(center.translate(0, 4.8), 3.0, ink);
        break;
      case AstronautMood.waving:
        canvas.drawCircle(center.translate(-4, -1), 1.9, ink);
        canvas.drawCircle(center.translate(4, -1), 1.9, ink);
        canvas.drawArc(
          Rect.fromCenter(center: center.translate(0, 2.5), width: 9, height: 6),
          0.1,
          math.pi - 0.2,
          false,
          Paint()
            ..color = const Color(0xFF283044)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round,
        );
        // Tiny waving hand near bottom-right of porthole!
        final wave = math.sin(t * 10.0) * 3.0;
        canvas.drawCircle(
          center.translate(10.5, 6.5 + wave),
          3.4,
          Paint()..color = Colors.white,
        );
        break;
      case AstronautMood.happy:
        canvas.drawCircle(center.translate(-4, -1), 1.9, ink);
        canvas.drawCircle(center.translate(4, -1), 1.9, ink);
        canvas.drawArc(
          Rect.fromCenter(center: center.translate(0, 2.5), width: 8, height: 5.5),
          0.15,
          math.pi - 0.3,
          false,
          Paint()
            ..color = const Color(0xFF283044)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.9
            ..strokeCap = StrokeCap.round,
        );
        break;
    }
  }
}
