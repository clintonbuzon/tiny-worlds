import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/planet_world.dart';
import '../models/rocket_state.dart';

/// Paints the planet-themed rolling hills or cloud floor, charming surface
/// props (daisies, lunar pebbles, sun-crystals, bubbling Venus pools, purple
/// Mars crystals & smiling rover, Neptune diamond sparkles), launchpad /
/// floating sky-dock, and cute launch tower at the bottom of the flight world.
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
    final theme = PlanetTheme.of(state.currentPlanet);

    switch (theme.id) {
      case PlanetId.mercury:
        _paintRollingHills(canvas, size, groundY, theme);
        _paintMercuryCratersAndCrystals(canvas, size, cx, groundY, t);
      case PlanetId.venus:
        _paintRollingHills(canvas, size, groundY, theme);
        _paintVenusPools(canvas, size, cx, groundY, t);
      case PlanetId.earth:
        _paintRollingHills(canvas, size, groundY, theme);
        _paintEarthDaisies(canvas, size, cx, groundY);
      case PlanetId.moon:
        _paintRollingHills(canvas, size, groundY, theme);
        _paintMoonCratersAndPebbles(canvas, size, cx, groundY, t);
      case PlanetId.mars:
        _paintMarsMesas(canvas, size, groundY, theme);
        _paintMarsCrystals(canvas, size, cx, groundY, t);
      case PlanetId.jupiter:
        _paintCloudHills(
          canvas,
          size,
          groundY,
          theme,
          altFarColor: const Color(0xFFB8634B),
          highlightColor: const Color(0xFFFFEBD6),
          stripeColor: const Color(0xFFC46D5E),
        );
      case PlanetId.saturn:
        _paintSaturnCloudHills(canvas, size, groundY, theme);
      case PlanetId.uranus:
        _paintCloudHills(
          canvas,
          size,
          groundY,
          theme,
          altFarColor: const Color(0xFF7CE8EE),
          highlightColor: const Color(0xFFE8FFFF),
        );
      case PlanetId.neptune:
        _paintCloudHills(
          canvas,
          size,
          groundY,
          theme,
          altFarColor: const Color(0xFF1F47B8),
          highlightColor: const Color(0xFFA8D4FF),
        );
        _paintNeptuneSparkles(canvas, size, cx, groundY, t);
    }

    // Little launch tower next to the rocket.
    _paintLaunchTower(canvas, Offset(cx - 72, groundY), t, theme);

    // Launchpad base (classic concrete pad, lunar pad, Mars pad, or themed
    // floating sky-dock for gas & ice giants).
    if (theme.hasFloatingPad) {
      _paintSaturnFloatingPad(canvas, cx, groundY, t, theme);
    } else {
      _paintGroundLaunchpad(canvas, cx, groundY, theme);
    }

    // Cute smiling Mars Rover parked beside the launchpad on Mars.
    if (theme.hasMarsRover) {
      _paintMarsRover(canvas, Offset(cx + 84, groundY - 2), t);
    }
  }

  static void _paintRollingHills(
    Canvas canvas,
    Size size,
    double groundY,
    PlanetTheme theme,
  ) {
    // Distant rolling hills.
    final farHills = Path()
      ..moveTo(-20, groundY + 12)
      ..quadraticBezierTo(
        size.width * 0.22,
        groundY - 68,
        size.width * 0.50,
        groundY - 14,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        groundY - 76,
        size.width + 20,
        groundY - 6,
      )
      ..lineTo(size.width + 20, size.height + 300)
      ..lineTo(-20, size.height + 300)
      ..close();
    canvas.drawPath(farHills, Paint()..color = Color(theme.farHillArgb));

    // Near lush meadow / cratered lunar hill floor.
    final meadowPath = Path()
      ..moveTo(-20, groundY + 8)
      ..quadraticBezierTo(
        size.width * 0.25,
        groundY - 18,
        size.width * 0.55,
        groundY - 4,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        groundY - 20,
        size.width + 20,
        groundY + 6,
      )
      ..lineTo(size.width + 20, size.height + 300)
      ..lineTo(-20, size.height + 300)
      ..close();
    canvas.drawPath(
      meadowPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(theme.nearHillTopArgb),
            Color(theme.nearHillBottomArgb),
          ],
        ).createShader(Rect.fromLTWH(0, groundY - 20, size.width, 320)),
    );
  }

  static void _paintEarthDaisies(
    Canvas canvas,
    Size size,
    double cx,
    double groundY,
  ) {
    const flowerOffsets = <double>[-0.42, -0.34, 0.31, 0.39, 0.46];
    for (int i = 0; i < flowerOffsets.length; i++) {
      final fx = cx + size.width * flowerOffsets[i];
      final fy = groundY + 14 + (i % 2) * 14;
      _paintDaisy(
        canvas,
        Offset(fx, fy),
        i.isEven ? Colors.white : const Color(0xFFFFF176),
      );
    }
  }

  static void _paintMoonCratersAndPebbles(
    Canvas canvas,
    Size size,
    double cx,
    double groundY,
    double t,
  ) {
    // Subtle darker elliptical craters dotted across the lunar hills.
    final craterSpecs = <List<double>>[
      [-0.38, 22, 46, 15],
      [-0.24, 42, 30, 10],
      [0.29, 28, 52, 17],
      [0.42, 14, 28, 9],
      [0.05, 48, 36, 12],
    ];
    for (final c in craterSpecs) {
      final rect = Rect.fromCenter(
        center: Offset(cx + size.width * c[0], groundY + c[1]),
        width: c[2],
        height: c[3],
      );
      canvas.drawOval(
        rect,
        Paint()..color = const Color(0xFFAFA78E).withValues(alpha: 0.55),
      );
      canvas.drawArc(
        rect,
        0.15,
        math.pi - 0.3,
        false,
        Paint()
          ..color = const Color(0xFFFFFCEB).withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    // Glowing golden moon pebbles.
    const pebbleOffsets = <double>[-0.44, -0.31, 0.34, 0.45];
    for (int i = 0; i < pebbleOffsets.length; i++) {
      final p = Offset(
        cx + size.width * pebbleOffsets[i],
        groundY + 13 + (i % 2) * 14,
      );
      final twinkle = 0.6 + 0.4 * math.sin(t * 2.6 + i * 1.4);
      canvas.drawCircle(
        p,
        8.5,
        Paint()
          ..color = const Color(0xFFFFE57F).withValues(alpha: 0.35 * twinkle)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawOval(
        Rect.fromCenter(center: p, width: 11, height: 7.5),
        Paint()..color = const Color(0xFFFFE082),
      );
      canvas.drawCircle(
        p.translate(-2, -1.5),
        2.0,
        Paint()..color = const Color(0xFFFFF8E1),
      );
    }
  }

  static void _paintMarsMesas(
    Canvas canvas,
    Size size,
    double groundY,
    PlanetTheme theme,
  ) {
    final farPaint = Paint()..color = Color(theme.farHillArgb);

    // Distant rounded terracotta canyon mesas (left and right).
    final leftMesa = Path()
      ..moveTo(-20, groundY + 10)
      ..lineTo(size.width * 0.04, groundY - 62)
      ..quadraticBezierTo(
        size.width * 0.14,
        groundY - 82,
        size.width * 0.25,
        groundY - 64,
      )
      ..lineTo(size.width * 0.36, groundY - 10)
      ..quadraticBezierTo(
        size.width * 0.44,
        groundY - 34,
        size.width * 0.54,
        groundY - 8,
      )
      ..lineTo(size.width * 0.62, groundY - 18)
      ..lineTo(size.width * 0.70, groundY - 70)
      ..quadraticBezierTo(
        size.width * 0.84,
        groundY - 86,
        size.width * 0.96,
        groundY - 66,
      )
      ..lineTo(size.width + 20, groundY - 8)
      ..lineTo(size.width + 20, size.height + 300)
      ..lineTo(-20, size.height + 300)
      ..close();
    canvas.drawPath(leftMesa, farPaint);

    // Soft terracotta horizontal canyon strata stripe on the mesas.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.06, groundY - 46, size.width * 0.21, 9),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFBC5332).withValues(alpha: 0.45),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.70, groundY - 48, size.width * 0.26, 10),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFBC5332).withValues(alpha: 0.45),
    );

    // Near warm rust floor.
    final nearPath = Path()
      ..moveTo(-20, groundY + 8)
      ..quadraticBezierTo(
        size.width * 0.24,
        groundY - 14,
        size.width * 0.54,
        groundY - 4,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        groundY - 16,
        size.width + 20,
        groundY + 6,
      )
      ..lineTo(size.width + 20, size.height + 300)
      ..lineTo(-20, size.height + 300)
      ..close();
    canvas.drawPath(
      nearPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(theme.nearHillTopArgb),
            Color(theme.nearHillBottomArgb),
          ],
        ).createShader(Rect.fromLTWH(0, groundY - 18, size.width, 320)),
    );
  }

  static void _paintMarsCrystals(
    Canvas canvas,
    Size size,
    double cx,
    double groundY,
    double t,
  ) {
    _paintCrystalCluster(
      canvas,
      Offset(cx - size.width * 0.36, groundY + 14),
      scale: 1.0,
      phase: t,
    );
    _paintCrystalCluster(
      canvas,
      Offset(cx + size.width * 0.38, groundY + 26),
      scale: 0.85,
      phase: t + 1.5,
    );
  }

  static void _paintCrystalCluster(
    Canvas canvas,
    Offset base, {
    required double scale,
    required double phase,
  }) {
    final shimmer = 0.55 + 0.45 * math.sin(phase * 3.0);
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.scale(scale);

    // Soft lavender sparkle glow behind the cluster.
    canvas.drawCircle(
      const Offset(0, -10),
      20,
      Paint()
        ..color = const Color(0xFFD58CFF).withValues(alpha: 0.32 * shimmer)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    _drawCrystalShard(canvas, const Offset(-9, 0), 9, 20, -0.32, const Color(0xFF9C5EFF));
    _drawCrystalShard(canvas, const Offset(8, 2), 8, 17, 0.35, const Color(0xFFC28AFF));
    _drawCrystalShard(canvas, const Offset(0, 2), 11, 28, 0.04, const Color(0xFFB374FF));

    // Tiny twinkle star perched above the tallest shard.
    canvas.save();
    canvas.translate(2, -31);
    canvas.scale(0.65 + 0.35 * shimmer);
    _drawMiniStar(canvas, 5.5, 2.3, Colors.white.withValues(alpha: 0.92));
    canvas.restore();

    canvas.restore();
  }

  static void _drawCrystalShard(
    Canvas canvas,
    Offset offset,
    double width,
    double height,
    double angle,
    Color color,
  ) {
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.rotate(angle);
    final path = Path()
      ..moveTo(-width * 0.5, 0)
      ..lineTo(-width * 0.42, -height * 0.68)
      ..lineTo(0, -height)
      ..lineTo(width * 0.42, -height * 0.68)
      ..lineTo(width * 0.5, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);

    final shine = Path()
      ..moveTo(-width * 0.25, -2)
      ..lineTo(-width * 0.2, -height * 0.66)
      ..lineTo(0, -height)
      ..lineTo(0, -2)
      ..close();
    canvas.drawPath(
      shine,
      Paint()..color = const Color(0xFFF3DFFF).withValues(alpha: 0.55),
    );
    canvas.restore();
  }

  static void _paintSaturnCloudHills(
    Canvas canvas,
    Size size,
    double groundY,
    PlanetTheme theme,
  ) {
    // Distant scalloped lavender-peach cloud humps.
    final farPaint = Paint()..color = Color(theme.farHillArgb);
    final farBase = Path()
      ..moveTo(-20, groundY + 12)
      ..lineTo(size.width + 20, groundY + 12)
      ..lineTo(size.width + 20, size.height + 300)
      ..lineTo(-20, size.height + 300)
      ..close();
    canvas.drawPath(farBase, farPaint);

    final farPuffs = <List<double>>[
      [0.06, -12, 62],
      [0.24, -28, 72],
      [0.46, -14, 68],
      [0.68, -32, 78],
      [0.88, -18, 66],
    ];
    for (int i = 0; i < farPuffs.length; i++) {
      final p = farPuffs[i];
      canvas.drawCircle(
        Offset(size.width * p[0], groundY + p[1]),
        p[2],
        Paint()
          ..color = i.isEven
              ? Color(theme.farHillArgb)
              : const Color(0xFFD9B2E6),
      );
    }

    // Near butterscotch-cream scalloped cloud hills.
    final nearShader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(theme.nearHillTopArgb),
        Color(theme.nearHillBottomArgb),
      ],
    ).createShader(Rect.fromLTWH(0, groundY - 26, size.width, 320));
    final nearPaint = Paint()..shader = nearShader;

    final nearBase = Path()
      ..moveTo(-20, groundY + 14)
      ..lineTo(size.width + 20, groundY + 14)
      ..lineTo(size.width + 20, size.height + 300)
      ..lineTo(-20, size.height + 300)
      ..close();
    canvas.drawPath(nearBase, nearPaint);

    final nearPuffs = <List<double>>[
      [0.04, 18, 48],
      [0.20, 12, 52],
      [0.36, 20, 48],
      [0.52, 16, 52],
      [0.68, 18, 50],
      [0.84, 12, 54],
      [0.98, 20, 48],
    ];
    for (final p in nearPuffs) {
      final c = Offset(size.width * p[0], groundY + p[1]);
      canvas.drawCircle(c, p[2], nearPaint);
      // Soft creamy upper highlight arc on each cloud scallop.
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: p[2] - 4),
        math.pi * 1.18,
        math.pi * 0.64,
        false,
        Paint()
          ..color = const Color(0xFFFFF6DD).withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.0
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  static void _paintMercuryCratersAndCrystals(
    Canvas canvas,
    Size size,
    double cx,
    double groundY,
    double t,
  ) {
    final craterSpecs = <List<double>>[
      [-0.40, 20, 48, 15],
      [-0.22, 44, 34, 11],
      [0.27, 26, 54, 17],
      [0.44, 15, 30, 10],
      [0.06, 46, 38, 13],
    ];
    for (final c in craterSpecs) {
      final rect = Rect.fromCenter(
        center: Offset(cx + size.width * c[0], groundY + c[1]),
        width: c[2],
        height: c[3],
      );
      canvas.drawOval(
        rect,
        Paint()..color = const Color(0xFF706459).withValues(alpha: 0.56),
      );
      canvas.drawArc(
        rect,
        0.15,
        math.pi - 0.3,
        false,
        Paint()
          ..color = const Color(0xFFFFECD1).withValues(alpha: 0.62)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    _paintGoldSunCrystalCluster(
      canvas,
      Offset(cx - size.width * 0.35, groundY + 14),
      scale: 0.95,
      phase: t,
    );
    _paintGoldSunCrystalCluster(
      canvas,
      Offset(cx + size.width * 0.38, groundY + 26),
      scale: 0.82,
      phase: t + 1.4,
    );
  }

  static void _paintGoldSunCrystalCluster(
    Canvas canvas,
    Offset base, {
    required double scale,
    required double phase,
  }) {
    final shimmer = 0.55 + 0.45 * math.sin(phase * 3.1);
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.scale(scale);
    canvas.drawCircle(
      const Offset(0, -10),
      19,
      Paint()
        ..color = const Color(0xFFFFD86B).withValues(alpha: 0.34 * shimmer)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    _drawCrystalShard(
      canvas,
      const Offset(-8, 0),
      8,
      18,
      -0.30,
      const Color(0xFFE0A44A),
    );
    _drawCrystalShard(
      canvas,
      const Offset(8, 2),
      7.5,
      16,
      0.34,
      const Color(0xFFFFD670),
    );
    _drawCrystalShard(
      canvas,
      const Offset(0, 2),
      10,
      25,
      0.04,
      const Color(0xFFFFBE4F),
    );
    canvas.save();
    canvas.translate(1, -28);
    canvas.scale(0.65 + 0.35 * shimmer);
    _drawMiniStar(canvas, 5.0, 2.1, const Color(0xFFFFF8DC));
    canvas.restore();
    canvas.restore();
  }

  static void _paintVenusPools(
    Canvas canvas,
    Size size,
    double cx,
    double groundY,
    double t,
  ) {
    final pools = <List<double>>[
      [-0.36, 22, 54, 15],
      [0.37, 26, 58, 16],
      [-0.18, 46, 36, 11],
    ];
    for (int i = 0; i < pools.length; i++) {
      final spec = pools[i];
      final center = Offset(cx + size.width * spec[0], groundY + spec[1]);
      final rect = Rect.fromCenter(
        center: center,
        width: spec[2],
        height: spec[3],
      );
      canvas.drawOval(
        rect,
        Paint()
          ..color = const Color(0xFFFFD970).withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawOval(
        rect,
        Paint()..color = const Color(0xFFFFAE42).withValues(alpha: 0.85),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: center.translate(-3, -1),
          width: spec[2] * 0.56,
          height: spec[3] * 0.45,
        ),
        Paint()..color = const Color(0xFFFFF0A8).withValues(alpha: 0.72),
      );

      // Cute rising warm golden bubbles.
      for (int b = 0; b < 2; b++) {
        final cycle = (t * 0.85 + i * 0.37 + b * 0.5) % 1.0;
        final bx = center.dx + (b == 0 ? -9 : 9) + math.sin(t * 2.5 + i + b) * 3;
        final by = center.dy - 4 - cycle * 24;
        final br = 3.2 + (1.0 - cycle) * 2.6;
        canvas.drawCircle(
          Offset(bx, by),
          br,
          Paint()
            ..color = const Color(0xFFFFEBA8)
                .withValues(alpha: (1.0 - cycle) * 0.8),
        );
      }
    }
  }

  static void _paintCloudHills(
    Canvas canvas,
    Size size,
    double groundY,
    PlanetTheme theme, {
    required Color altFarColor,
    required Color highlightColor,
    Color? stripeColor,
  }) {
    final farPaint = Paint()..color = Color(theme.farHillArgb);
    final farBase = Path()
      ..moveTo(-20, groundY + 12)
      ..lineTo(size.width + 20, groundY + 12)
      ..lineTo(size.width + 20, size.height + 300)
      ..lineTo(-20, size.height + 300)
      ..close();
    canvas.drawPath(farBase, farPaint);

    final farPuffs = <List<double>>[
      [0.06, -12, 62],
      [0.24, -28, 72],
      [0.46, -14, 68],
      [0.68, -32, 78],
      [0.88, -18, 66],
    ];
    for (int i = 0; i < farPuffs.length; i++) {
      final p = farPuffs[i];
      canvas.drawCircle(
        Offset(size.width * p[0], groundY + p[1]),
        p[2],
        Paint()..color = i.isEven ? Color(theme.farHillArgb) : altFarColor,
      );
    }

    final nearShader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(theme.nearHillTopArgb),
        Color(theme.nearHillBottomArgb),
      ],
    ).createShader(Rect.fromLTWH(0, groundY - 26, size.width, 320));
    final nearPaint = Paint()..shader = nearShader;

    final nearBase = Path()
      ..moveTo(-20, groundY + 14)
      ..lineTo(size.width + 20, groundY + 14)
      ..lineTo(size.width + 20, size.height + 300)
      ..lineTo(-20, size.height + 300)
      ..close();
    canvas.drawPath(nearBase, nearPaint);

    final nearPuffs = <List<double>>[
      [0.04, 18, 48],
      [0.20, 12, 52],
      [0.36, 20, 48],
      [0.52, 16, 52],
      [0.68, 18, 50],
      [0.84, 12, 54],
      [0.98, 20, 48],
    ];
    for (final p in nearPuffs) {
      final c = Offset(size.width * p[0], groundY + p[1]);
      canvas.drawCircle(c, p[2], nearPaint);
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: p[2] - 4),
        math.pi * 1.18,
        math.pi * 0.64,
        false,
        Paint()
          ..color = highlightColor.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.0
          ..strokeCap = StrokeCap.round,
      );
    }

    if (stripeColor != null) {
      canvas.drawRect(
        Rect.fromLTWH(-20, groundY + 34, size.width + 40, 14),
        Paint()..color = stripeColor.withValues(alpha: 0.36),
      );
      canvas.drawRect(
        Rect.fromLTWH(-20, groundY + 62, size.width + 40, 11),
        Paint()..color = highlightColor.withValues(alpha: 0.34),
      );
    }
  }

  static void _paintNeptuneSparkles(
    Canvas canvas,
    Size size,
    double cx,
    double groundY,
    double t,
  ) {
    final spots = <List<double>>[
      [-0.41, 18, 0.0],
      [-0.25, 36, 1.3],
      [0.30, 22, 2.4],
      [0.44, 12, 3.6],
      [0.14, 48, 0.9],
    ];
    for (final s in spots) {
      final twinkle = 0.55 + 0.45 * math.sin(t * 3.8 + s[2]);
      final pos = Offset(cx + size.width * s[0], groundY + s[1]);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.scale(0.65 + 0.55 * twinkle);
      _drawMiniStar(
        canvas,
        7.5,
        2.4,
        const Color(0xFFBDF5FF).withValues(alpha: 0.85 * twinkle),
      );
      canvas.restore();
    }
  }

  static void _paintDaisy(Canvas canvas, Offset p, Color petalColor) {
    final petal = Paint()..color = petalColor;
    for (int i = 0; i < 5; i++) {
      final a = i * (math.pi * 2 / 5);
      canvas.drawCircle(
        p + Offset(math.cos(a) * 4.5, math.sin(a) * 4.5),
        3.2,
        petal,
      );
    }
    canvas.drawCircle(p, 3.0, Paint()..color = const Color(0xFFFFB74D));
  }

  static void _paintGroundLaunchpad(
    Canvas canvas,
    double cx,
    double groundY,
    PlanetTheme theme,
  ) {
    final padColor = switch (theme.id) {
      PlanetId.mercury => const Color(0xFFD6CEC4),
      PlanetId.venus => const Color(0xFFEBD3B0),
      PlanetId.moon => const Color(0xFFE3E8F2),
      PlanetId.mars => const Color(0xFFC2C9D6),
      PlanetId.earth ||
      PlanetId.jupiter ||
      PlanetId.saturn ||
      PlanetId.uranus ||
      PlanetId.neptune =>
        const Color(0xFFD6DCE5),
    };
    final stripeColor = switch (theme.id) {
      PlanetId.mercury => const Color(0xFFFFB74D),
      PlanetId.venus => const Color(0xFFFF8F3B),
      PlanetId.moon => const Color(0xFF7FA8E8),
      PlanetId.mars => const Color(0xFFFF8F57),
      PlanetId.jupiter => const Color(0xFFE88F5A),
      PlanetId.uranus => const Color(0xFF4ADEDE),
      PlanetId.neptune => const Color(0xFF56A8FF),
      PlanetId.earth || PlanetId.saturn => const Color(0xFFFFC93C),
    };

    // Concrete / metal launchpad base slab.
    final padRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, groundY + 6), width: 158, height: 22),
      const Radius.circular(8),
    );
    canvas.drawRRect(padRect, Paint()..color = padColor);

    // Hazard stripe edge.
    canvas.save();
    canvas.clipRRect(padRect);
    final stripePaint = Paint()..color = stripeColor;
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

  /// Magical floating sky-dock launchpad with glowing hover-thruster cones
  /// shimmering underneath, tinted per gas/ice giant [theme].
  static void _paintSaturnFloatingPad(
    Canvas canvas,
    double cx,
    double groundY,
    double t,
    PlanetTheme theme,
  ) {
    final shimmer = 0.8 + 0.2 * math.sin(t * 7.5);
    final (
      Color coneTop,
      Color coneBottom,
      Color nozzleColor,
      List<Color> bodyColors,
      List<Color> trimColors,
      Color shadowColor,
    ) = switch (theme.id) {
      PlanetId.jupiter => (
          const Color(0xFFFFE59E),
          const Color(0xFFFF8A5C),
          const Color(0xFF9C4D34),
          const <Color>[Color(0xFFFFE8C2), Color(0xFFE08B53)],
          const <Color>[
            Color(0xFFFF7A52),
            Color(0xFFFFE199),
            Color(0xFFD96459),
            Color(0xFFFFC178),
          ],
          const Color(0xFF703020),
        ),
      PlanetId.uranus => (
          const Color(0xFFD9FFFF),
          const Color(0xFF4CD6E8),
          const Color(0xFF2A85A3),
          const <Color>[Color(0xFFE0FFFF), Color(0xFF66D8DE)],
          const <Color>[
            Color(0xFF8FFBFF),
            Color(0xFFFFFFFF),
            Color(0xFF6BE5C8),
            Color(0xFF52B8FF),
          ],
          const Color(0xFF1D627A),
        ),
      PlanetId.neptune => (
          const Color(0xFFA8F0FF),
          const Color(0xFF3B7BFF),
          const Color(0xFF1A3A9E),
          const <Color>[Color(0xFF75B5FF), Color(0xFF2A59E0)],
          const <Color>[
            Color(0xFF64E6FF),
            Color(0xFF9AC5FF),
            Color(0xFFB388FF),
            Color(0xFF47C4FF),
          ],
          const Color(0xFF0A1B5C),
        ),
      _ => (
          const Color(0xFF7BFFFA),
          const Color(0xFFFFE156),
          const Color(0xFF7A63B8),
          const <Color>[Color(0xFFFFF1A8), Color(0xFFFFBF47)],
          const <Color>[
            Color(0xFFFF6B6B),
            Color(0xFFFFE156),
            Color(0xFF6BE585),
            Color(0xFF56CCF2),
            Color(0xFFB388FF),
          ],
          const Color(0xFF6B42A8),
        ),
    };

    // Glowing hover-thruster cones underneath the floating dock.
    for (final offsetX in <double>[-58, 0, 58]) {
      final tx = cx + offsetX;
      final coneH = (offsetX == 0 ? 38.0 : 30.0) *
          (0.9 + 0.14 * math.sin(t * 9.0 + offsetX));
      final coneW = offsetX == 0 ? 34.0 : 24.0;
      final cone = Path()
        ..moveTo(tx - coneW * 0.45, groundY + 16)
        ..lineTo(tx + coneW * 0.45, groundY + 16)
        ..lineTo(tx, groundY + 16 + coneH)
        ..close();

      canvas.drawPath(
        cone,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              coneTop.withValues(alpha: 0.85 * shimmer),
              coneBottom.withValues(alpha: 0.55 * shimmer),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromLTWH(tx - coneW, groundY + 16, coneW * 2, coneH),
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );

      // Bright thruster nozzle rim.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(tx, groundY + 17),
            width: coneW * 0.86,
            height: 7,
          ),
          const Radius.circular(3.5),
        ),
        Paint()..color = nozzleColor,
      );
    }

    // Floating dock body.
    final dockRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx - 4, groundY + 6), width: 174, height: 22),
      const Radius.circular(11),
    );
    canvas.drawRRect(
      dockRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: bodyColors,
        ).createShader(dockRect.outerRect),
    );

    // Glowing themed trim band across the sky-dock!
    canvas.save();
    canvas.clipRRect(dockRect);
    canvas.drawRect(
      Rect.fromLTWH(cx - 94, groundY + 7, 180, 9),
      Paint()
        ..shader = LinearGradient(colors: trimColors)
            .createShader(Rect.fromLTWH(cx - 94, groundY + 7, 180, 9)),
    );
    canvas.restore();

    // Soft top rim glow + shadow under rocket.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, groundY - 2), width: 86, height: 11),
      Paint()..color = shadowColor.withValues(alpha: 0.24),
    );
    canvas.drawRRect(
      dockRect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  /// Cute smiling Mars Rover parked to the right of the launchpad!
  static void _paintMarsRover(Canvas canvas, Offset anchor, double t) {
    canvas.save();
    canvas.translate(anchor.dx + 18, anchor.dy);

    // Soft shadow under the rover.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 8), width: 46, height: 10),
      Paint()..color = const Color(0xFF5E2010).withValues(alpha: 0.3),
    );

    // Tiny antenna bobbing playfully.
    final wiggle = math.sin(t * 4.0) * 1.5;
    canvas.drawLine(
      const Offset(-14, -10),
      Offset(-16 + wiggle, -28),
      Paint()
        ..color = const Color(0xFFD6E2F0)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(-16 + wiggle, -30),
      3.4,
      Paint()..color = const Color(0xFF69F0AE),
    );

    // Camera mast stalk rising to head eyes.
    canvas.drawLine(
      const Offset(8, -10),
      const Offset(8, -26),
      Paint()
        ..color = const Color(0xFF9EB0C7)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    // Friendly rover head with camera-mast eyes & happy smile!
    final headRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(8, -32), width: 28, height: 16),
      const Radius.circular(6),
    );
    canvas.drawRRect(headRect, Paint()..color = const Color(0xFFF5F7FA));
    // Camera eyes.
    canvas.drawCircle(const Offset(1, -33), 4.0, Paint()..color = const Color(0xFF28374D));
    canvas.drawCircle(const Offset(15, -33), 4.0, Paint()..color = const Color(0xFF28374D));
    canvas.drawCircle(const Offset(2, -34.2), 1.4, Paint()..color = Colors.white);
    canvas.drawCircle(const Offset(16, -34.2), 1.4, Paint()..color = Colors.white);
    // Cute smile.
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(8, -29.5), width: 9, height: 6),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = const Color(0xFF28374D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );

    // Chunky cream-and-orange rover body.
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(0, -6), width: 38, height: 16),
      const Radius.circular(5),
    );
    canvas.drawRRect(bodyRect, Paint()..color = const Color(0xFFF2F5F9));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(0, -6), width: 24, height: 7),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFFA726),
    );

    // Three chunky wheels touching the Martian dust.
    for (final wx in <double>[-14, 0, 14]) {
      canvas.drawCircle(
        Offset(wx, 4),
        6.5,
        Paint()..color = const Color(0xFF394659),
      );
      canvas.drawCircle(
        Offset(wx, 4),
        3.0,
        Paint()..color = const Color(0xFFCFD8E6),
      );
    }

    canvas.restore();
  }

  static void _paintLaunchTower(
    Canvas canvas,
    Offset base,
    double t,
    PlanetTheme theme,
  ) {
    final steel = Paint()
      ..color = Color(theme.towerColorArgb)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final brace = Paint()
      ..color = Color(theme.towerBraceArgb)
      ..strokeWidth = 3;

    // Two vertical rails.
    final topY = base.dy - 148;
    canvas.drawLine(
      Offset(base.dx - 12, base.dy),
      Offset(base.dx - 12, topY),
      steel,
    );
    canvas.drawLine(
      Offset(base.dx + 12, base.dy),
      Offset(base.dx + 12, topY),
      steel,
    );

    // Diagonal truss bars.
    for (double y = base.dy; y > topY + 20; y -= 26) {
      canvas.drawLine(
        Offset(base.dx - 12, y),
        Offset(base.dx + 12, y - 24),
        brace,
      );
      canvas.drawLine(
        Offset(base.dx + 12, y),
        Offset(base.dx - 12, y - 24),
        brace,
      );
    }

    final accentColor = switch (theme.id) {
      PlanetId.mercury => const Color(0xFFFFCF75),
      PlanetId.venus => const Color(0xFFFFE180),
      PlanetId.moon => const Color(0xFFFFD84D),
      PlanetId.mars => const Color(0xFF69F0AE),
      PlanetId.jupiter => const Color(0xFFFFC178),
      PlanetId.saturn => const Color(0xFFFFD54F),
      PlanetId.uranus => const Color(0xFF8FFBFF),
      PlanetId.neptune => const Color(0xFF64E6FF),
      PlanetId.earth => const Color(0xFFFFC93C),
    };

    // Friendly boarding arm toward rocket.
    canvas.drawLine(
      Offset(base.dx + 12, base.dy - 88),
      Offset(base.dx + 46, base.dy - 88),
      Paint()
        ..color = accentColor
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );

    // Top platform + blinking beacon + waving flag.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(base.dx, topY), width: 34, height: 10),
        const Radius.circular(4),
      ),
      Paint()..color = accentColor,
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
      ..quadraticBezierTo(
        base.dx - 24,
        topY - 34 + wave,
        base.dx - 40,
        topY - 28 - wave,
      )
      ..lineTo(base.dx - 8, topY - 20)
      ..close();

    final flagColor = switch (theme.id) {
      PlanetId.mercury => const Color(0xFFFFB74D),
      PlanetId.venus => const Color(0xFFFF7A52),
      PlanetId.moon => const Color(0xFFFFD54F),
      PlanetId.mars => const Color(0xFF56CCF2),
      PlanetId.jupiter => const Color(0xFFE55B4D),
      PlanetId.saturn => const Color(0xFFFF85C0),
      PlanetId.uranus => const Color(0xFF69F0AE),
      PlanetId.neptune => const Color(0xFF7BE8FF),
      PlanetId.earth => const Color(0xFFFF5252),
    };
    canvas.drawPath(flag, Paint()..color = flagColor);

    // Golden star emblem on Moon's waving star-flag!
    if (theme.id == PlanetId.moon) {
      canvas.save();
      canvas.translate(base.dx - 19, topY - 28 + wave * 0.3);
      _drawMiniStar(canvas, 5.2, 2.3, Colors.white);
      canvas.restore();
    }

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

  static void _drawMiniStar(
    Canvas canvas,
    double outerRadius,
    double innerRadius,
    Color color,
  ) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * (math.pi / 5);
      final r = i.isEven ? outerRadius : innerRadius;
      final pt = Offset(math.cos(angle) * r, math.sin(angle) * r);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }
}
