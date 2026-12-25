import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/rocket_state.dart';

/// Draws the sky-to-space backdrop, smiling sun, twinkling stars, nebula wisps,
/// shooting stars, celestial neighbors (Moon, ringed Saturn, Mars), and the
/// glowing curved Earth receding below in outer space.
class SkySpacePainter {
  static void paint(Canvas canvas, Size size, RocketState state) {
    final alt = state.altitude;
    final t = state.elapsedTime;

    _paintSkyGradient(canvas, size, alt);
    _paintNebulaWisps(canvas, size, alt, t);
    _paintStarfield(canvas, size, state);
    _paintShootingStars(canvas, size, state);
    _paintSmilingSun(canvas, size, alt, t);
    _paintSpaceNeighbors(canvas, size, alt, t);
    _paintCurvedEarth(canvas, size, alt, t);
  }

  static void _paintSkyGradient(Canvas canvas, Size size, double alt) {
    // 0 -> 260: sunny daytime blue
    // 260 -> 500: royal indigo/violet twilight
    // 500 -> 1000: velvety deep outer space
    final Color top;
    final Color mid;
    final Color bottom;

    if (alt <= 260) {
      final u = (alt / 260.0).clamp(0.0, 1.0);
      top = Color.lerp(const Color(0xFF288CE8), const Color(0xFF1A2B7A), u)!;
      mid = Color.lerp(const Color(0xFF69C2FF), const Color(0xFF4254B5), u)!;
      bottom = Color.lerp(const Color(0xFFB5ECFF), const Color(0xFF8B99F2), u)!;
    } else if (alt <= 520) {
      final u = ((alt - 260.0) / 260.0).clamp(0.0, 1.0);
      top = Color.lerp(const Color(0xFF1A2B7A), const Color(0xFF070C26), u)!;
      mid = Color.lerp(const Color(0xFF4254B5), const Color(0xFF111C4C), u)!;
      bottom = Color.lerp(const Color(0xFF8B99F2), const Color(0xFF253A82), u)!;
    } else {
      final u = ((alt - 520.0) / 360.0).clamp(0.0, 1.0);
      top = Color.lerp(const Color(0xFF070C26), const Color(0xFF04071A), u)!;
      mid = Color.lerp(const Color(0xFF111C4C), const Color(0xFF0A1438), u)!;
      bottom = Color.lerp(const Color(0xFF253A82), const Color(0xFF142963), u)!;
    }

    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, mid, bottom],
          stops: const [0.0, 0.56, 1.0],
        ).createShader(rect),
    );
  }

  static void _paintNebulaWisps(Canvas canvas, Size size, double alt, double t) {
    final alpha = ((alt - 480) / 260.0).clamp(0.0, 1.0) * 0.24;
    if (alpha <= 0.01) return;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.24, size.height * 0.26 + math.sin(t * 0.4) * 6),
        width: size.width * 0.72,
        height: size.height * 0.24,
      ),
      Paint()
        ..color = const Color(0xFF9C5EFF).withValues(alpha: alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 48),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.76, size.height * 0.42 + math.cos(t * 0.35) * 6),
        width: size.width * 0.65,
        height: size.height * 0.22,
      ),
      Paint()
        ..color = const Color(0xFF2EC4F1).withValues(alpha: alpha * 0.85)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 44),
    );
  }

  static void _paintStarfield(Canvas canvas, Size size, RocketState state) {
    final visibility = ((state.altitude - 230.0) / 240.0).clamp(0.0, 1.0);
    if (visibility <= 0.01) return;

    final p = Paint();
    for (final dot in state.starfield) {
      final twinkle = 0.45 + 0.55 * math.sin(state.elapsedTime * 2.8 + dot.phase);
      final yOffset = ((state.altitude * 0.14) % 100) / 100.0;
      final yFrac = (dot.yFraction + yOffset * 0.18) % 0.92;
      final pos = Offset(dot.xFraction * size.width, yFrac * size.height);
      p.color = Color(dot.colorArgb).withValues(alpha: visibility * twinkle);
      canvas.drawCircle(pos, dot.radius, p);
    }
  }

  static void _paintShootingStars(Canvas canvas, Size size, RocketState state) {
    for (final ss in state.shootingStars) {
      final head = Offset(
        size.width * (0.5 + ss.x * 0.5),
        size.height * ss.yFraction,
      );
      final tail = head.translate(-ss.vx * 48, -ss.vy * 48);
      final fade = (1.0 - ss.progress).clamp(0.0, 1.0);
      final paint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: fade),
            const Color(0xFFFFE57F).withValues(alpha: fade * 0.6),
            Colors.transparent,
          ],
        ).createShader(Rect.fromPoints(head, tail))
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(head, tail, paint);
      canvas.drawCircle(head, 4.0 * fade, Paint()..color = Colors.white.withValues(alpha: fade));
    }
  }

  static void _paintSmilingSun(Canvas canvas, Size size, double alt, double t) {
    if (alt > 460) return;
    final fade = (1.0 - (alt - 260) / 200.0).clamp(0.0, 1.0);
    final sunCenter = Offset(
      size.width * 0.80,
      size.height * 0.19 + alt * size.height * 0.0014,
    );

    canvas.save();
    canvas.translate(sunCenter.dx, sunCenter.dy);

    // Warm halo glow.
    canvas.drawCircle(
      Offset.zero,
      64,
      Paint()
        ..color = const Color(0xFFFFEA85).withValues(alpha: 0.35 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
    );

    // Rotating gentle sun rays.
    canvas.save();
    canvas.rotate(t * 0.25);
    final rayPaint = Paint()
      ..color = const Color(0xFFFFD84D).withValues(alpha: 0.88 * fade)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 10; i++) {
      final a = i * (math.pi * 2 / 10);
      canvas.drawLine(
        Offset(math.cos(a) * 40, math.sin(a) * 40),
        Offset(math.cos(a) * 54, math.sin(a) * 54),
        rayPaint,
      );
    }
    canvas.restore();

    // Sun body.
    canvas.drawCircle(
      Offset.zero,
      36,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF49A).withValues(alpha: fade),
            const Color(0xFFFFC93C).withValues(alpha: fade),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 36)),
    );

    // Cute rosy cheeks & happy smile.
    final cheek = Paint()..color = const Color(0xFFFF927A).withValues(alpha: 0.55 * fade);
    canvas.drawCircle(const Offset(-16, 6), 5.5, cheek);
    canvas.drawCircle(const Offset(16, 6), 5.5, cheek);

    final facePaint = Paint()..color = const Color(0xFF7D4500).withValues(alpha: fade);
    canvas.drawCircle(const Offset(-10, -4), 3.6, facePaint);
    canvas.drawCircle(const Offset(10, -4), 3.6, facePaint);
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, 4), width: 20, height: 14),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = const Color(0xFF7D4500).withValues(alpha: fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  static void _paintSpaceNeighbors(Canvas canvas, Size size, double alt, double t) {
    final vis = ((alt - 540.0) / 210.0).clamp(0.0, 1.0);
    if (vis <= 0.01) return;

    final slideY = (1.0 - vis) * -size.height * 0.16;

    // Friendly smiling cratered Moon (upper left).
    final moonCenter = Offset(
      size.width * 0.22,
      size.height * 0.20 + slideY + math.sin(t * 0.9) * 5,
    );
    _paintMoon(canvas, moonCenter, 44, vis);

    // Pastel ringed Saturn (upper right).
    final saturnCenter = Offset(
      size.width * 0.78,
      size.height * 0.27 + slideY + math.cos(t * 0.75) * 6,
    );
    _paintSaturn(canvas, saturnCenter, 32, vis);

    // Cute orange Mars (mid left).
    final marsCenter = Offset(
      size.width * 0.14,
      size.height * 0.44 + slideY + math.sin(t * 1.1 + 1.2) * 4,
    );
    _paintMars(canvas, marsCenter, 19, vis);
  }

  static void _paintMoon(Canvas canvas, Offset center, double r, double alpha) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawCircle(
      Offset.zero,
      r + 14,
      Paint()
        ..color = const Color(0xFFFFF5C2).withValues(alpha: 0.22 * alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            const Color(0xFFFFFCEB).withValues(alpha: alpha),
            const Color(0xFFE3D9B5).withValues(alpha: alpha),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    final crater = Paint()..color = const Color(0xFFCBC09D).withValues(alpha: 0.65 * alpha);
    canvas.drawCircle(const Offset(-20, -14), 8, crater);
    canvas.drawCircle(const Offset(21, -18), 6, crater);
    canvas.drawCircle(const Offset(18, 18), 9, crater);
    canvas.drawCircle(const Offset(-22, 16), 5, crater);

    // Happy sleepy-cute moon face.
    final cheek = Paint()..color = const Color(0xFFFF9EB0).withValues(alpha: 0.45 * alpha);
    canvas.drawCircle(const Offset(-16, 6), 5, cheek);
    canvas.drawCircle(const Offset(16, 6), 5, cheek);
    final face = Paint()..color = const Color(0xFF4F4838).withValues(alpha: alpha);
    canvas.drawCircle(const Offset(-9, -4), 3.3, face);
    canvas.drawCircle(const Offset(9, -4), 3.3, face);
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, 4), width: 16, height: 11),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = const Color(0xFF4F4838).withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  static void _paintSaturn(Canvas canvas, Offset center, double r, double alpha) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.3);

    final ringRect = Rect.fromCenter(center: Offset.zero, width: r * 3.1, height: r * 0.9);
    // Back half of ring.
    canvas.drawArc(
      ringRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFFFFDF9B).withValues(alpha: 0.72 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10,
    );

    // Planet body.
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFFD08A).withValues(alpha: alpha),
            const Color(0xFFF09859).withValues(alpha: alpha),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    // Soft pastel stripe bands.
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r)));
    canvas.drawRect(
      Rect.fromLTWH(-r, -10, r * 2, 7),
      Paint()..color = const Color(0xFFFFEAB5).withValues(alpha: 0.42 * alpha),
    );
    canvas.drawRect(
      Rect.fromLTWH(-r, 6, r * 2, 8),
      Paint()..color = const Color(0xFFDE7A3C).withValues(alpha: 0.35 * alpha),
    );
    canvas.restore();

    // Front half of ring.
    canvas.drawArc(
      ringRect,
      0,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFFFFE4A8).withValues(alpha: 0.92 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10,
    );
    canvas.restore();
  }

  static void _paintMars(Canvas canvas, Offset center, double r, double alpha) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            const Color(0xFFFF9B6B).withValues(alpha: alpha),
            const Color(0xFFD95B38).withValues(alpha: alpha),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    canvas.drawCircle(
      const Offset(-6, 5),
      4.5,
      Paint()..color = const Color(0xFFC44627).withValues(alpha: 0.55 * alpha),
    );
    canvas.drawCircle(
      const Offset(7, -6),
      3.5,
      Paint()..color = const Color(0xFFC44627).withValues(alpha: 0.45 * alpha),
    );
    canvas.restore();
  }

  /// Paints the unmistakable glowing curved Earth below the rocket once high
  /// enough to see outside our planet!
  static void _paintCurvedEarth(Canvas canvas, Size size, double alt, double t) {
    if (alt < 390) return;

    // Smoothly pull back from a huge flat horizon into a gorgeous curved globe.
    final reveal = ((alt - 390.0) / 470.0).clamp(0.0, 1.0);
    final eased = 1.0 - math.pow(1.0 - reveal, 2.2);

    // At reveal = 0, radius is huge and just peeks below the bottom edge.
    // At reveal = 1 (spaceFloat), a gorgeous curved Earth crown occupies the
    // lower quarter of the screen behind the bottom controls!
    final radius = size.width * (1.45 - eased * 0.62); // 1.45w -> 0.83w
    final topY = size.height * (1.14 - eased * 0.45); // 1.14h -> 0.69h
    final center = Offset(size.width * 0.5, topY + radius);

    // Soft glowing cyan atmosphere halo.
    canvas.drawCircle(
      center,
      radius + 20,
      Paint()
        ..color = const Color(0xFF5CE1FF).withValues(alpha: 0.55 * reveal)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
    );
    canvas.drawCircle(
      center,
      radius + 7,
      Paint()
        ..color = const Color(0xFFA6F0FF).withValues(alpha: 0.48 * reveal)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Ocean blue sphere clipped to Earth circle.
    final earthPath = Path()..addOval(Rect.fromCircle(center: center, radius: radius));
    canvas.save();
    canvas.clipPath(earthPath);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.25, -0.55),
          radius: 1.05,
          colors: const [
            Color(0xFF42C2FF),
            Color(0xFF1F87E5),
            Color(0xFF0E4A9E),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    // Friendly rounded continents slowly rotating along Earth's surface.
    final drift = math.sin(t * 0.14) * 28.0;
    final landPaint = Paint()..color = const Color(0xFF52D17A);
    final landDark = Paint()..color = const Color(0xFF3CB864);

    // Left continent cluster.
    final c1 = Offset(size.width * 0.24 + drift, topY + 72);
    canvas.drawOval(Rect.fromCenter(center: c1, width: 145, height: 84), landPaint);
    canvas.drawOval(Rect.fromCenter(center: c1.translate(38, 34), width: 92, height: 64), landDark);
    canvas.drawOval(Rect.fromCenter(center: c1.translate(-42, 46), width: 70, height: 50), landDark);

    // Right continent cluster.
    final c2 = Offset(size.width * 0.78 + drift * 0.8, topY + 86);
    canvas.drawOval(Rect.fromCenter(center: c2, width: 155, height: 92), landPaint);
    canvas.drawOval(Rect.fromCenter(center: c2.translate(-48, 38), width: 100, height: 62), landDark);

    // Center island chain.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width * 0.52 + drift * 0.9, topY + 130), width: 88, height: 48),
      landPaint,
    );

    // Soft swirling white clouds over Earth.
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.72);
    final cd = math.sin(t * 0.22) * 34.0;
    _earthCloudSwirl(canvas, Offset(size.width * 0.32 - cd * 0.6, topY + 34), 1.0, cloudPaint);
    _earthCloudSwirl(canvas, Offset(size.width * 0.68 + cd * 0.5, topY + 58), 1.15, cloudPaint);
    _earthCloudSwirl(canvas, Offset(size.width * 0.48 + cd * 0.35, topY + 104), 0.9, cloudPaint);

    // Bright rim highlight on top horizon curve.
    canvas.drawCircle(
      center,
      radius - 2,
      Paint()
        ..color = const Color(0xFFB5F4FF).withValues(alpha: 0.48)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );

    canvas.restore();
  }

  static void _earthCloudSwirl(
    Canvas canvas,
    Offset center,
    double scale,
    Paint paint,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-46, -8, 92, 16),
        const Radius.circular(8),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-28, -18, 48, 14),
        const Radius.circular(7),
      ),
      paint,
    );
    canvas.restore();
  }
}
