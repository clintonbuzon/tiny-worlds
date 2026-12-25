import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/rocket_state.dart';

/// Paints the rolling green meadow hills, daisies, concrete launchpad, and cute
/// launch tower at the bottom of the flight world.
class LaunchpadPainter {
  static void paint(Canvas canvas, Size size, RocketState state) {
    final groundY = RocketState.worldToScreenY(
          objectAltitude: 0,
          cameraAltitude: state.altitude,
          viewportHeight: size.height,
        ) +
        58;

    // Skip entirely once well above the ground.
    if (groundY > size.height + 260) return;

    final cx = size.width * 0.5;
    final t = state.elapsedTime;

    // Distant blue-green rolling hills.
    final farHills = Path()
      ..moveTo(-20, groundY + 12)
      ..quadraticBezierTo(size.width * 0.22, groundY - 68, size.width * 0.50, groundY - 14)
      ..quadraticBezierTo(size.width * 0.78, groundY - 76, size.width + 20, groundY - 6)
      ..lineTo(size.width + 20, size.height + 300)
      ..lineTo(-20, size.height + 300)
      ..close();
    canvas.drawPath(farHills, Paint()..color = const Color(0xFF5CCB6B));

    // Near lush green meadow floor.
    final meadowPath = Path()
      ..moveTo(-20, groundY + 8)
      ..quadraticBezierTo(size.width * 0.25, groundY - 18, size.width * 0.55, groundY - 4)
      ..quadraticBezierTo(size.width * 0.82, groundY - 20, size.width + 20, groundY + 6)
      ..lineTo(size.width + 20, size.height + 300)
      ..lineTo(-20, size.height + 300)
      ..close();
    canvas.drawPath(
      meadowPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [Color(0xFF50C45F), Color(0xFF319A45)],
        ).createShader(Rect.fromLTWH(0, groundY - 20, size.width, 320)),
    );

    // Cheerful little daisies dotted on the grass.
    const flowerOffsets = <double>[-0.42, -0.34, 0.31, 0.39, 0.46];
    for (int i = 0; i < flowerOffsets.length; i++) {
      final fx = cx + size.width * flowerOffsets[i];
      final fy = groundY + 14 + (i % 2) * 14;
      _paintDaisy(canvas, Offset(fx, fy), i.isEven ? Colors.white : const Color(0xFFFFF176));
    }

    // Little launch tower next to the rocket.
    _paintLaunchTower(canvas, Offset(cx - 72, groundY), t);

    // Concrete launchpad base slab.
    final padRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, groundY + 6), width: 158, height: 22),
      const Radius.circular(8),
    );
    canvas.drawRRect(padRect, Paint()..color = const Color(0xFFD6DCE5));
    // Hazard yellow-dark stripe edge.
    canvas.save();
    canvas.clipRRect(padRect);
    final stripePaint = Paint()..color = const Color(0xFFFFC93C);
    for (double x = cx - 90; x < cx + 90; x += 22) {
      canvas.drawRect(Rect.fromLTWH(x, groundY + 8, 11, 10), stripePaint);
    }
    canvas.restore();
    // Pad support shadow.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, groundY - 2), width: 88, height: 12),
      Paint()..color = const Color(0xFF23324D).withValues(alpha: 0.25),
    );

    // Dark flame trench inset.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, groundY + 16), width: 76, height: 8),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF536073),
    );
  }

  static void _paintDaisy(Canvas canvas, Offset p, Color petalColor) {
    final petal = Paint()..color = petalColor;
    for (int i = 0; i < 5; i++) {
      final a = i * (math.pi * 2 / 5);
      canvas.drawCircle(p + Offset(math.cos(a) * 4.5, math.sin(a) * 4.5), 3.2, petal);
    }
    canvas.drawCircle(p, 3.0, Paint()..color = const Color(0xFFFFB74D));
  }

  static void _paintLaunchTower(Canvas canvas, Offset base, double t) {
    final steel = Paint()
      ..color = const Color(0xFFE55B4D)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final brace = Paint()
      ..color = const Color(0xFFFF8F82)
      ..strokeWidth = 3;

    // Two vertical rails.
    final topY = base.dy - 148;
    canvas.drawLine(Offset(base.dx - 12, base.dy), Offset(base.dx - 12, topY), steel);
    canvas.drawLine(Offset(base.dx + 12, base.dy), Offset(base.dx + 12, topY), steel);

    // Diagonal truss bars.
    for (double y = base.dy; y > topY + 20; y -= 26) {
      canvas.drawLine(Offset(base.dx - 12, y), Offset(base.dx + 12, y - 24), brace);
      canvas.drawLine(Offset(base.dx + 12, y), Offset(base.dx - 12, y - 24), brace);
    }

    // Friendly boarding arm toward rocket.
    canvas.drawLine(
      Offset(base.dx + 12, base.dy - 88),
      Offset(base.dx + 46, base.dy - 88),
      Paint()
        ..color = const Color(0xFFFFC93C)
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );

    // Top platform + blinking beacon + waving red pennant flag.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(base.dx, topY), width: 34, height: 10),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFFC93C),
    );
    // Flag pole.
    canvas.drawLine(
      Offset(base.dx - 8, topY - 4),
      Offset(base.dx - 8, topY - 38),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 3,
    );
    final wave = math.sin(t * 5.2) * 4.0;
    final flag = Path()
      ..moveTo(base.dx - 8, topY - 36)
      ..quadraticBezierTo(base.dx - 24, topY - 34 + wave, base.dx - 40, topY - 28 - wave)
      ..lineTo(base.dx - 8, topY - 20)
      ..close();
    canvas.drawPath(flag, Paint()..color = const Color(0xFFFF5252));

    // Blinking warm yellow beacon light.
    final blink = 0.4 + 0.6 * (math.sin(t * 4.0) * 0.5 + 0.5);
    canvas.drawCircle(
      Offset(base.dx + 8, topY - 12),
      8,
      Paint()
        ..color = const Color(0xFFFFEB3B).withValues(alpha: blink * 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(
      Offset(base.dx + 8, topY - 12),
      4,
      Paint()..color = Color.lerp(const Color(0xFFFFB74D), Colors.white, blink)!,
    );
  }
}
