import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/planet_world.dart';
import '../models/rocket_phase.dart';
import '../models/rocket_state.dart';

/// Draws the sky-to-space backdrop, planet-specific low-altitude celestial
/// backdrops, twinkling stars, nebula wisps, shooting stars, interactive space
/// neighbor planets (Earth, Moon, Mars, Saturn), the glowing curved horizon
/// globe receding below in outer space, and the rainbow warp tunnel effect.
class SkySpacePainter {
  static void paint(Canvas canvas, Size size, RocketState state) {
    final alt = state.altitude;
    final t = state.elapsedTime;
    final theme = PlanetTheme.of(state.currentPlanet);

    _paintSkyGradient(canvas, size, alt, theme);
    _paintNebulaWisps(canvas, size, alt, t, theme);
    _paintStarfield(canvas, size, state, theme);
    _paintShootingStars(canvas, size, state);
    _paintLowAltBackdrop(canvas, size, alt, t, theme);
    if (state.phase != RocketPhase.warping) {
      _paintSpaceNeighbors(canvas, size, state);
    }
    _paintCurvedHorizonGlobe(canvas, size, alt, t, theme);
    if (state.phase == RocketPhase.warping) {
      _paintWarpEffect(canvas, size, state);
    }
  }

  static void _paintSkyGradient(
    Canvas canvas,
    Size size,
    double alt,
    PlanetTheme theme,
  ) {
    // 0 -> 260: planet atmosphere sky
    // 260 -> 520: twilight transition
    // 520 -> 880: velvety deep outer space
    final baseTop = Color(theme.skyTopArgb);
    final baseMid = Color(theme.skyMidArgb);
    final baseBottom = Color(theme.skyBottomArgb);

    const deepTop = Color(0xFF070C26);
    const deepMid = Color(0xFF111C4C);
    const deepBottom = Color(0xFF253A82);

    const spaceTop = Color(0xFF04071A);
    const spaceMid = Color(0xFF0A1438);
    const spaceBottom = Color(0xFF142963);

    final Color top;
    final Color mid;
    final Color bottom;

    if (theme.id == PlanetId.moon) {
      // Moon already has a deep starry night sky down to the surface, so blend
      // directly into velvety outer space without brightening through twilight.
      if (alt <= 520) {
        final u = (alt / 520.0).clamp(0.0, 1.0);
        top = Color.lerp(baseTop, deepTop, u)!;
        mid = Color.lerp(baseMid, deepMid, u)!;
        bottom = Color.lerp(baseBottom, deepBottom, u)!;
      } else {
        final u = ((alt - 520.0) / 360.0).clamp(0.0, 1.0);
        top = Color.lerp(deepTop, spaceTop, u)!;
        mid = Color.lerp(deepMid, spaceMid, u)!;
        bottom = Color.lerp(deepBottom, spaceBottom, u)!;
      }
    } else {
      final Color twiTop;
      final Color twiMid;
      final Color twiBottom;
      switch (theme.id) {
        case PlanetId.mars:
          twiTop = const Color(0xFF33215A);
          twiMid = const Color(0xFF5D3A82);
          twiBottom = const Color(0xFF9369A6);
        case PlanetId.saturn:
          twiTop = const Color(0xFF281D5E);
          twiMid = const Color(0xFF5C3A85);
          twiBottom = const Color(0xFF9C6AA0);
        case PlanetId.earth:
        case PlanetId.moon:
          twiTop = const Color(0xFF1A2B7A);
          twiMid = const Color(0xFF4254B5);
          twiBottom = const Color(0xFF8B99F2);
      }

      if (alt <= 260) {
        final u = (alt / 260.0).clamp(0.0, 1.0);
        top = Color.lerp(baseTop, twiTop, u)!;
        mid = Color.lerp(baseMid, twiMid, u)!;
        bottom = Color.lerp(baseBottom, twiBottom, u)!;
      } else if (alt <= 520) {
        final u = ((alt - 260.0) / 260.0).clamp(0.0, 1.0);
        top = Color.lerp(twiTop, deepTop, u)!;
        mid = Color.lerp(twiMid, deepMid, u)!;
        bottom = Color.lerp(twiBottom, deepBottom, u)!;
      } else {
        final u = ((alt - 520.0) / 360.0).clamp(0.0, 1.0);
        top = Color.lerp(deepTop, spaceTop, u)!;
        mid = Color.lerp(deepMid, spaceMid, u)!;
        bottom = Color.lerp(deepBottom, spaceBottom, u)!;
      }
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

  static void _paintNebulaWisps(
    Canvas canvas,
    Size size,
    double alt,
    double t,
    PlanetTheme theme,
  ) {
    final spaceAlpha = ((alt - 480) / 260.0).clamp(0.0, 1.0) * 0.24;
    final baseAlpha = theme.id == PlanetId.moon ? 0.09 : 0.0;
    final alpha = math.max(spaceAlpha, baseAlpha);
    if (alpha <= 0.01) return;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          size.width * 0.24,
          size.height * 0.26 + math.sin(t * 0.4) * 6,
        ),
        width: size.width * 0.72,
        height: size.height * 0.24,
      ),
      Paint()
        ..color = const Color(0xFF9C5EFF).withValues(alpha: alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 48),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          size.width * 0.76,
          size.height * 0.42 + math.cos(t * 0.35) * 6,
        ),
        width: size.width * 0.65,
        height: size.height * 0.22,
      ),
      Paint()
        ..color = const Color(0xFF2EC4F1).withValues(alpha: alpha * 0.85)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 44),
    );
  }

  static void _paintStarfield(
    Canvas canvas,
    Size size,
    RocketState state,
    PlanetTheme theme,
  ) {
    final double visibility;
    if (theme.id == PlanetId.moon) {
      // Twinkling stars stay visible all the way down to altitude == 0.
      visibility = 1.0;
    } else if (theme.id == PlanetId.saturn) {
      final altVis = ((state.altitude - 180.0) / 290.0).clamp(0.0, 1.0);
      visibility = math.max(0.36, altVis);
    } else {
      visibility = ((state.altitude - 230.0) / 240.0).clamp(0.0, 1.0);
    }
    if (visibility <= 0.01) return;

    final p = Paint();
    for (final dot in state.starfield) {
      final twinkle = 0.45 + 0.55 * math.sin(state.elapsedTime * 2.8 + dot.phase);
      final yOffset = ((state.altitude * 0.14) % 100) / 100.0;
      final yFrac = (dot.yFraction + yOffset * 0.18) % 0.92;
      // On Saturn at low altitude, let upper-sky stars softly sparkle brightest.
      final saturnBand = theme.id == PlanetId.saturn && state.altitude < 280
          ? (1.0 - (yFrac * 0.85)).clamp(0.28, 1.0)
          : 1.0;
      final pos = Offset(dot.xFraction * size.width, yFrac * size.height);
      p.color = Color(dot.colorArgb)
          .withValues(alpha: (visibility * twinkle * saturnBand).clamp(0.0, 1.0));
      canvas.drawCircle(pos, dot.radius, p);
    }
  }

  static void _paintShootingStars(
    Canvas canvas,
    Size size,
    RocketState state,
  ) {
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
      canvas.drawCircle(
        head,
        4.0 * fade,
        Paint()..color = Colors.white.withValues(alpha: fade),
      );
    }
  }

  static void _paintLowAltBackdrop(
    Canvas canvas,
    Size size,
    double alt,
    double t,
    PlanetTheme theme,
  ) {
    if (alt >= 480) return;
    final fade = (1.0 - (alt - 260) / 220.0).clamp(0.0, 1.0);

    switch (theme.id) {
      case PlanetId.earth:
        _paintSmilingSun(canvas, size, alt, t, fade, isMars: false);
      case PlanetId.mars:
        _paintSmilingSun(canvas, size, alt, t, fade, isMars: true);
      case PlanetId.moon:
        _paintEarthInMoonSky(canvas, size, alt, t, fade);
      case PlanetId.saturn:
        _paintSaturnSkyRings(canvas, size, alt, t, fade);
    }
  }

  static void _paintSmilingSun(
    Canvas canvas,
    Size size,
    double alt,
    double t,
    double fade, {
    required bool isMars,
  }) {
    final sunRadius = isMars ? 28.0 : 36.0;
    final sunCenter = Offset(
      size.width * (isMars ? 0.78 : 0.80),
      size.height * (isMars ? 0.21 : 0.19) + alt * size.height * 0.0014,
    );

    canvas.save();
    canvas.translate(sunCenter.dx, sunCenter.dy);

    // Warm halo glow.
    canvas.drawCircle(
      Offset.zero,
      isMars ? 68 : 64,
      Paint()
        ..color = (isMars ? const Color(0xFFFFC9A8) : const Color(0xFFFFEA85))
            .withValues(alpha: (isMars ? 0.42 : 0.35) * fade)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, isMars ? 28 : 22),
    );

    // Rotating gentle sun rays.
    canvas.save();
    canvas.rotate(t * (isMars ? 0.18 : 0.25));
    final rayPaint = Paint()
      ..color = (isMars ? const Color(0xFFFFBF91) : const Color(0xFFFFD84D))
          .withValues(alpha: (isMars ? 0.68 : 0.88) * fade)
      ..strokeWidth = isMars ? 5.5 : 7
      ..strokeCap = StrokeCap.round;
    final rayInner = isMars ? 32.0 : 40.0;
    final rayOuter = isMars ? 43.0 : 54.0;
    for (int i = 0; i < 10; i++) {
      final a = i * (math.pi * 2 / 10);
      canvas.drawLine(
        Offset(math.cos(a) * rayInner, math.sin(a) * rayInner),
        Offset(math.cos(a) * rayOuter, math.sin(a) * rayOuter),
        rayPaint,
      );
    }
    canvas.restore();

    // Sun body.
    canvas.drawCircle(
      Offset.zero,
      sunRadius,
      Paint()
        ..shader = RadialGradient(
          colors: isMars
              ? [
                  const Color(0xFFFFF0D4).withValues(alpha: fade),
                  const Color(0xFFFFAD73).withValues(alpha: fade),
                ]
              : [
                  const Color(0xFFFFF49A).withValues(alpha: fade),
                  const Color(0xFFFFC93C).withValues(alpha: fade),
                ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: sunRadius)),
    );

    // Cute rosy cheeks & happy smile.
    final s = sunRadius / 36.0;
    final cheek = Paint()
      ..color = (isMars ? const Color(0xFFFF8870) : const Color(0xFFFF927A))
          .withValues(alpha: 0.55 * fade);
    canvas.drawCircle(Offset(-16 * s, 6 * s), 5.5 * s, cheek);
    canvas.drawCircle(Offset(16 * s, 6 * s), 5.5 * s, cheek);

    final faceColor =
        isMars ? const Color(0xFF7D3624) : const Color(0xFF7D4500);
    final facePaint = Paint()..color = faceColor.withValues(alpha: fade);
    canvas.drawCircle(Offset(-10 * s, -4 * s), 3.6 * s, facePaint);
    canvas.drawCircle(Offset(10 * s, -4 * s), 3.6 * s, facePaint);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(0, 4 * s), width: 20 * s, height: 14 * s),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = faceColor.withValues(alpha: fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0 * s
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  /// Paints a big friendly glowing Earth hanging high in the Moon's starry sky.
  static void _paintEarthInMoonSky(
    Canvas canvas,
    Size size,
    double alt,
    double t,
    double fade,
  ) {
    final center = Offset(
      size.width * 0.74,
      size.height * 0.21 + alt * size.height * 0.0012 + math.sin(t * 0.5) * 4,
    );
    _paintEarthMini(canvas, center, 48, fade, driftTime: t, showFace: true);
  }

  /// Paints giant luminous tilted golden/cream rings arching gracefully across
  /// Saturn's pastel sky behind the clouds.
  static void _paintSaturnSkyRings(
    Canvas canvas,
    Size size,
    double alt,
    double t,
    double fade,
  ) {
    canvas.save();
    final center = Offset(
      size.width * 0.54,
      size.height * 0.62 + alt * size.height * 0.0015,
    );
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.24);

    final rx = size.width * 1.18;
    final ry = size.height * 0.42;
    final shimmer = 0.92 + 0.08 * math.sin(t * 1.6);

    // Outer soft luminous glow arch.
    final outerRect = Rect.fromCenter(
      center: Offset.zero,
      width: rx * 2.0,
      height: ry * 2.0,
    );
    canvas.drawArc(
      outerRect,
      math.pi * 1.02,
      math.pi * 0.96,
      false,
      Paint()
        ..color = const Color(0xFFFFEAB5).withValues(alpha: 0.28 * fade * shimmer)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 68
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );

    // Wide creamy golden ring band.
    canvas.drawArc(
      outerRect,
      math.pi * 1.02,
      math.pi * 0.96,
      false,
      Paint()
        ..color = const Color(0xFFFFDF9B).withValues(alpha: 0.48 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 42,
    );

    // Delicate pastel lavender-pink middle ribbon (Cassini separation tint).
    final midRect = Rect.fromCenter(
      center: Offset.zero,
      width: rx * 1.84,
      height: ry * 1.84,
    );
    canvas.drawArc(
      midRect,
      math.pi * 1.02,
      math.pi * 0.96,
      false,
      Paint()
        ..color = const Color(0xFFFFF5DA).withValues(alpha: 0.42 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10,
    );

    // Inner bright butterscotch-gold glowing arch.
    final innerRect = Rect.fromCenter(
      center: Offset.zero,
      width: rx * 1.70,
      height: ry * 1.70,
    );
    canvas.drawArc(
      innerRect,
      math.pi * 1.02,
      math.pi * 0.96,
      false,
      Paint()
        ..color = const Color(0xFFFFC978).withValues(alpha: 0.40 * fade * shimmer)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22,
    );

    // Crisp sunlit rim highlight.
    canvas.drawArc(
      outerRect,
      math.pi * 1.02,
      math.pi * 0.96,
      false,
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.34 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    canvas.restore();
  }

  static void _paintSpaceNeighbors(
    Canvas canvas,
    Size size,
    RocketState state,
  ) {
    final vis = ((state.altitude - 540.0) / 210.0).clamp(0.0, 1.0);
    if (vis <= 0.01) return;

    final t = state.elapsedTime;
    final slideY = (1.0 - vis) * -size.height * 0.16;
    final neighbors = PlanetTheme.neighborsOf(state.currentPlanet);
    final isSpaceFloat = state.phase == RocketPhase.spaceFloat;

    // These positions match RocketSimEngine.handleWorldTap normalized slots:
    // [-0.56, 0.20], [0.56, 0.27], [-0.72, 0.44].
    final slotCenters = <Offset>[
      Offset(
        size.width * 0.22,
        size.height * 0.20 + slideY + math.sin(t * 0.9) * 5,
      ),
      Offset(
        size.width * 0.78,
        size.height * 0.27 + slideY + math.cos(t * 0.75) * 6,
      ),
      Offset(
        size.width * 0.14,
        size.height * 0.44 + slideY + math.sin(t * 1.1 + 1.2) * 4,
      ),
    ];
    const slotRadii = <double>[38.0, 32.0, 22.0];

    for (int i = 0; i < neighbors.length && i < slotCenters.length; i++) {
      final id = neighbors[i];
      final center = slotCenters[i];
      final radius = slotRadii[i];

      if (isSpaceFloat) {
        _paintTappableHalo(
          canvas,
          center,
          id == PlanetId.saturn ? radius * 1.54 : radius + 12.0,
          t + i * 1.3,
          vis,
        );
      }

      switch (id) {
        case PlanetId.earth:
          _paintEarthMini(canvas, center, radius, vis, driftTime: t);
        case PlanetId.moon:
          _paintMoon(canvas, center, radius, vis);
        case PlanetId.saturn:
          _paintSaturn(canvas, center, radius * 0.88, vis);
        case PlanetId.mars:
          _paintMars(canvas, center, radius, vis);
      }
    }
  }

  /// Draws a soft pulsing dashed white-gold ring around a tappable neighbor
  /// planet during [RocketPhase.spaceFloat].
  static void _paintTappableHalo(
    Canvas canvas,
    Offset center,
    double baseRadius,
    double t,
    double alpha,
  ) {
    final pulse = 0.5 + 0.5 * math.sin(t * 3.4);
    final r = baseRadius + pulse * 4.5;

    // Soft white-gold halo glow.
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = const Color(0xFFFFF2B2)
            .withValues(alpha: (0.16 + 0.16 * pulse) * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Slowly rotating dashed white-gold ring.
    final dashPaint = Paint()
      ..color = Color.lerp(
        const Color(0xFFFFDF7A),
        Colors.white,
        0.5 + 0.4 * pulse,
      )!
          .withValues(alpha: (0.55 + 0.35 * pulse) * alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: r);
    const dashCount = 12;
    const step = (math.pi * 2) / dashCount;
    final startOffset = t * 0.35;
    for (int i = 0; i < dashCount; i++) {
      canvas.drawArc(
        rect,
        startOffset + i * step,
        step * 0.55,
        false,
        dashPaint,
      );
    }
  }

  static void _paintEarthMini(
    Canvas canvas,
    Offset center,
    double r,
    double alpha, {
    double driftTime = 0.0,
    bool showFace = false,
  }) {
    final s = r / 44.0;
    canvas.save();
    canvas.translate(center.dx, center.dy);

    // Soft cyan atmospheric halo.
    canvas.drawCircle(
      Offset.zero,
      r + 14 * s,
      Paint()
        ..color = const Color(0xFF5CE1FF).withValues(alpha: 0.34 * alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 14 * s),
    );

    final spherePath = Path()
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: r));
    canvas.save();
    canvas.clipPath(spherePath);

    // Ocean blue sphere.
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            const Color(0xFF53CEFF).withValues(alpha: alpha),
            const Color(0xFF1F87E5).withValues(alpha: alpha),
            const Color(0xFF0E4A9E).withValues(alpha: alpha),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );

    // Cute green continents.
    final drift = math.sin(driftTime * 0.35) * 3.0 * s;
    final land = Paint()
      ..color = const Color(0xFF52D17A).withValues(alpha: alpha);
    final landDark = Paint()
      ..color = const Color(0xFF39B561).withValues(alpha: alpha);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-16 * s + drift, -10 * s),
        width: 30 * s,
        height: 22 * s,
      ),
      land,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-12 * s + drift, 16 * s),
        width: 24 * s,
        height: 20 * s,
      ),
      landDark,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(20 * s + drift * 0.7, -4 * s),
        width: 28 * s,
        height: 26 * s,
      ),
      land,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(16 * s + drift * 0.7, 22 * s),
        width: 22 * s,
        height: 15 * s,
      ),
      landDark,
    );

    // Soft white cloud swirls.
    final cloud = Paint()
      ..color = Colors.white.withValues(alpha: 0.72 * alpha);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(-6 * s - drift * 0.8, -22 * s),
          width: 34 * s,
          height: 8 * s,
        ),
        Radius.circular(4 * s),
      ),
      cloud,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(10 * s + drift * 0.9, 10 * s),
          width: 30 * s,
          height: 7.5 * s,
        ),
        Radius.circular(4 * s),
      ),
      cloud,
    );

    // Atmospheric rim shine.
    canvas.drawCircle(
      Offset.zero,
      r - 1.5 * s,
      Paint()
        ..color = const Color(0xFFB5F4FF).withValues(alpha: 0.45 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5 * s,
    );
    canvas.restore();

    if (showFace) {
      final cheek = Paint()
        ..color = const Color(0xFFFFA8B8).withValues(alpha: 0.42 * alpha);
      canvas.drawCircle(Offset(-16 * s, 6 * s), 5 * s, cheek);
      canvas.drawCircle(Offset(16 * s, 6 * s), 5 * s, cheek);
      final face = Paint()
        ..color = const Color(0xFF0E2C59).withValues(alpha: 0.85 * alpha);
      canvas.drawCircle(Offset(-9 * s, -3 * s), 3.1 * s, face);
      canvas.drawCircle(Offset(9 * s, -3 * s), 3.1 * s, face);
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(0, 4 * s),
          width: 15 * s,
          height: 10 * s,
        ),
        0.15,
        math.pi - 0.3,
        false,
        Paint()
          ..color = const Color(0xFF0E2C59).withValues(alpha: 0.85 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4 * s
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.restore();
  }

  static void _paintMoon(
    Canvas canvas,
    Offset center,
    double r,
    double alpha,
  ) {
    final s = r / 44.0;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawCircle(
      Offset.zero,
      r + 14 * s,
      Paint()
        ..color = const Color(0xFFFFF5C2).withValues(alpha: 0.24 * alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 14 * s),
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
    final crater = Paint()
      ..color = const Color(0xFFCBC09D).withValues(alpha: 0.65 * alpha);
    canvas.drawCircle(Offset(-20 * s, -14 * s), 8 * s, crater);
    canvas.drawCircle(Offset(21 * s, -18 * s), 6 * s, crater);
    canvas.drawCircle(Offset(18 * s, 18 * s), 9 * s, crater);
    canvas.drawCircle(Offset(-22 * s, 16 * s), 5 * s, crater);

    // Happy sleepy-cute moon face.
    final cheek = Paint()
      ..color = const Color(0xFFFF9EB0).withValues(alpha: 0.45 * alpha);
    canvas.drawCircle(Offset(-16 * s, 6 * s), 5 * s, cheek);
    canvas.drawCircle(Offset(16 * s, 6 * s), 5 * s, cheek);
    final face = Paint()
      ..color = const Color(0xFF4F4838).withValues(alpha: alpha);
    canvas.drawCircle(Offset(-9 * s, -4 * s), 3.3 * s, face);
    canvas.drawCircle(Offset(9 * s, -4 * s), 3.3 * s, face);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(0, 4 * s),
        width: 16 * s,
        height: 11 * s,
      ),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = const Color(0xFF4F4838).withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6 * s
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  static void _paintSaturn(
    Canvas canvas,
    Offset center,
    double r,
    double alpha,
  ) {
    final s = r / 32.0;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.3);

    canvas.drawCircle(
      Offset.zero,
      r + 11 * s,
      Paint()
        ..color = const Color(0xFFFFE49E).withValues(alpha: 0.24 * alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 12 * s),
    );

    final ringRect = Rect.fromCenter(
      center: Offset.zero,
      width: r * 3.1,
      height: r * 0.9,
    );
    // Back half of ring.
    canvas.drawArc(
      ringRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFFFFDF9B).withValues(alpha: 0.72 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10 * s,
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
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    canvas.drawRect(
      Rect.fromLTWH(-r, -10 * s, r * 2, 7 * s),
      Paint()..color = const Color(0xFFFFEAB5).withValues(alpha: 0.42 * alpha),
    );
    canvas.drawRect(
      Rect.fromLTWH(-r, 6 * s, r * 2, 8 * s),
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
        ..strokeWidth = 10 * s,
    );
    canvas.restore();
  }

  static void _paintMars(
    Canvas canvas,
    Offset center,
    double r,
    double alpha,
  ) {
    final s = r / 19.0;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawCircle(
      Offset.zero,
      r + 7 * s,
      Paint()
        ..color = const Color(0xFFFFAD7A).withValues(alpha: 0.25 * alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 9 * s),
    );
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
    final crater = Paint()
      ..color = const Color(0xFFC44627).withValues(alpha: 0.55 * alpha);
    canvas.drawCircle(Offset(-6 * s, 5 * s), 4.5 * s, crater);
    canvas.drawCircle(Offset(7 * s, -6 * s), 3.5 * s, crater);
    canvas.drawCircle(Offset(5 * s, 7 * s), 2.4 * s, crater);
    canvas.restore();
  }

  /// Paints the glowing curved horizon globe of the current planet below the
  /// rocket once high enough to look down from orbit.
  static void _paintCurvedHorizonGlobe(
    Canvas canvas,
    Size size,
    double alt,
    double t,
    PlanetTheme theme,
  ) {
    if (alt < 390) return;

    final reveal = ((alt - 390.0) / 470.0).clamp(0.0, 1.0);
    final eased = 1.0 - math.pow(1.0 - reveal, 2.2);

    final radius = size.width * (1.45 - eased * 0.62); // 1.45w -> 0.83w
    final topY = size.height * (1.14 - eased * 0.45); // 1.14h -> 0.69h
    final center = Offset(size.width * 0.5, topY + radius);

    // For Saturn, draw the back arc of the huge golden horizon rings behind
    // the planet sphere.
    if (theme.hasRings) {
      _paintSaturnHorizonRingHalf(
        canvas,
        size,
        center,
        radius,
        reveal,
        t,
        frontHalf: false,
      );
    }

    // Soft glowing atmospheric halo using theme color.
    canvas.drawCircle(
      center,
      radius + 20,
      Paint()
        ..color = Color(theme.glowHaloArgb).withValues(alpha: 0.52 * reveal)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
    );
    canvas.drawCircle(
      center,
      radius + 7,
      Paint()
        ..color =
            Color(theme.rimHighlightArgb).withValues(alpha: 0.44 * reveal)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Clipped planet globe sphere.
    final globePath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    canvas.save();
    canvas.clipPath(globePath);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.25, -0.55),
          radius: 1.05,
          colors: [
            Color(theme.globeHighlightArgb),
            Color(theme.globeMidArgb),
            Color(theme.globeDarkArgb),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    final drift = math.sin(t * 0.14) * 28.0;
    switch (theme.id) {
      case PlanetId.earth:
        _paintEarthHorizonDetails(canvas, size, topY, drift, t);
      case PlanetId.moon:
        _paintMoonHorizonDetails(canvas, size, topY, drift);
      case PlanetId.mars:
        _paintMarsHorizonDetails(canvas, size, topY, drift);
      case PlanetId.saturn:
        _paintSaturnHorizonDetails(canvas, size, topY, drift);
    }

    // Bright rim highlight on top horizon curve.
    canvas.drawCircle(
      center,
      radius - 2,
      Paint()
        ..color = Color(theme.rimHighlightArgb).withValues(alpha: 0.48)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );

    canvas.restore();

    // Front sweep of Saturn's luminous golden rings across the horizon.
    if (theme.hasRings) {
      _paintSaturnHorizonRingHalf(
        canvas,
        size,
        center,
        radius,
        reveal,
        t,
        frontHalf: true,
      );
    }
  }

  static void _paintEarthHorizonDetails(
    Canvas canvas,
    Size size,
    double topY,
    double drift,
    double t,
  ) {
    final landPaint = Paint()..color = const Color(0xFF52D17A);
    final landDark = Paint()..color = const Color(0xFF3CB864);

    // Left continent cluster.
    final c1 = Offset(size.width * 0.24 + drift, topY + 72);
    canvas.drawOval(
      Rect.fromCenter(center: c1, width: 145, height: 84),
      landPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: c1.translate(38, 34), width: 92, height: 64),
      landDark,
    );
    canvas.drawOval(
      Rect.fromCenter(center: c1.translate(-42, 46), width: 70, height: 50),
      landDark,
    );

    // Right continent cluster.
    final c2 = Offset(size.width * 0.78 + drift * 0.8, topY + 86);
    canvas.drawOval(
      Rect.fromCenter(center: c2, width: 155, height: 92),
      landPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: c2.translate(-48, 38), width: 100, height: 62),
      landDark,
    );

    // Center island chain.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.52 + drift * 0.9, topY + 130),
        width: 88,
        height: 48,
      ),
      landPaint,
    );

    // Soft swirling white clouds over Earth.
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.72);
    final cd = math.sin(t * 0.22) * 34.0;
    _earthCloudSwirl(
      canvas,
      Offset(size.width * 0.32 - cd * 0.6, topY + 34),
      1.0,
      cloudPaint,
    );
    _earthCloudSwirl(
      canvas,
      Offset(size.width * 0.68 + cd * 0.5, topY + 58),
      1.15,
      cloudPaint,
    );
    _earthCloudSwirl(
      canvas,
      Offset(size.width * 0.48 + cd * 0.35, topY + 104),
      0.9,
      cloudPaint,
    );
  }

  static void _paintMoonHorizonDetails(
    Canvas canvas,
    Size size,
    double topY,
    double drift,
  ) {
    final craters = <List<double>>[
      [0.24, 58, 46, 26],
      [0.44, 34, 28, 16],
      [0.63, 76, 54, 32],
      [0.80, 52, 34, 20],
      [0.36, 114, 62, 36],
      [0.74, 128, 42, 24],
    ];
    for (final c in craters) {
      final center = Offset(size.width * c[0] + drift * 0.65, topY + c[1]);
      final rect = Rect.fromCenter(center: center, width: c[2], height: c[3]);
      // Soft recessed crater bowl.
      canvas.drawOval(
        rect,
        Paint()..color = const Color(0xFFB5A989).withValues(alpha: 0.65),
      );
      // Inner deeper shadow along upper edge.
      canvas.drawOval(
        Rect.fromCenter(
          center: center.translate(-2, -2),
          width: c[2] * 0.78,
          height: c[3] * 0.72,
        ),
        Paint()..color = const Color(0xFF9C9071).withValues(alpha: 0.40),
      );
      // Soft bright rim highlight along lower curve.
      canvas.drawArc(
        rect,
        0.15,
        math.pi - 0.3,
        false,
        Paint()
          ..color = const Color(0xFFFFFCEB).withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  static void _paintMarsHorizonDetails(
    Canvas canvas,
    Size size,
    double topY,
    double drift,
  ) {
    // Soft canyon ovals sweeping across the terracotta surface.
    final canyonPaint = Paint()
      ..color = const Color(0xFFB54223).withValues(alpha: 0.55);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.32 + drift * 0.7, topY + 62),
        width: 150,
        height: 36,
      ),
      canyonPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.70 + drift * 0.6, topY + 98),
        width: 165,
        height: 44,
      ),
      canyonPaint,
    );

    // Darker rust craters.
    final craterColor = const Color(0xFF8C2A14).withValues(alpha: 0.52);
    final rimColor = const Color(0xFFFFBA8F).withValues(alpha: 0.45);
    final spots = <List<double>>[
      [0.20, 98, 38, 22],
      [0.54, 48, 30, 18],
      [0.82, 56, 42, 24],
      [0.46, 126, 48, 28],
    ];
    for (final s in spots) {
      final center = Offset(size.width * s[0] + drift * 0.55, topY + s[1]);
      final rect = Rect.fromCenter(center: center, width: s[2], height: s[3]);
      canvas.drawOval(rect, Paint()..color = craterColor);
      canvas.drawArc(
        rect,
        0.15,
        math.pi - 0.3,
        false,
        Paint()
          ..color = rimColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    // Soft peach dust highlight near top polar curve.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5 + drift * 0.3, topY + 12),
        width: 120,
        height: 22,
      ),
      Paint()..color = const Color(0xFFFFDEC2).withValues(alpha: 0.45),
    );
  }

  static void _paintSaturnHorizonDetails(
    Canvas canvas,
    Size size,
    double topY,
    double drift,
  ) {
    // Pastel butterscotch-gold & cream curving latitude bands.
    final bands = <Map<String, Object>>[
      {'y': 28.0, 'h': 22.0, 'c': const Color(0xFFFFF2C9), 'a': 0.58},
      {'y': 56.0, 'h': 28.0, 'c': const Color(0xFFD98143), 'a': 0.42},
      {'y': 92.0, 'h': 26.0, 'c': const Color(0xFFFFDF9B), 'a': 0.52},
      {'y': 126.0, 'h': 32.0, 'c': const Color(0xFFB86730), 'a': 0.44},
      {'y': 164.0, 'h': 24.0, 'c': const Color(0xFFF5B86E), 'a': 0.48},
    ];
    for (final b in bands) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width * 0.5, topY + (b['y'] as double) + 40),
          width: size.width * 1.4,
          height: (b['h'] as double) * 2.2,
        ),
        Paint()
          ..color = (b['c'] as Color).withValues(alpha: b['a'] as double),
      );
    }

    // Soft drifting swirling buttercream storm oval.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.64 + drift * 0.8, topY + 86),
        width: 78,
        height: 28,
      ),
      Paint()..color = const Color(0xFFFFEBC2).withValues(alpha: 0.62),
    );
  }

  static void _paintSaturnHorizonRingHalf(
    Canvas canvas,
    Size size,
    Offset center,
    double radius,
    double reveal,
    double t, {
    required bool frontHalf,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy - radius * 0.72);
    canvas.rotate(-0.18);

    final ringRect = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 2.65,
      height: radius * 0.64,
    );
    final startAngle = frontHalf ? 0.0 : math.pi;
    final shimmer = 0.9 + 0.1 * math.sin(t * 1.8);

    // Outer glow aura.
    canvas.drawArc(
      ringRect,
      startAngle,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFFFFE49E)
            .withValues(alpha: (frontHalf ? 0.36 : 0.24) * reveal * shimmer)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 38
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    // Main golden ring band.
    canvas.drawArc(
      ringRect,
      startAngle,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFFFFDF9B)
            .withValues(alpha: (frontHalf ? 0.76 : 0.50) * reveal)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24,
    );
    // Crisp bright cream center highlight stripe.
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset.zero,
        width: ringRect.width * 0.94,
        height: ringRect.height * 0.94,
      ),
      startAngle,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFFFFF8DC)
            .withValues(alpha: (frontHalf ? 0.80 : 0.45) * reveal)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );

    canvas.restore();
  }

  static void _paintWarpEffect(
    Canvas canvas,
    Size size,
    RocketState state,
  ) {
    final p = state.warpProgress;
    // Fade in quickly and out gently around the warp tunnel duration.
    final envelope = math.min((p * 5.0).clamp(0.0, 1.0), ((1.0 - p) * 5.0).clamp(0.0, 1.0));
    if (envelope <= 0.01) return;

    final center = Offset(size.width * 0.5, size.height * 0.40);
    final rect = Offset.zero & size;

    // Vibrant radial rainbow speed aura behind the streaks.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = SweepGradient(
          center: const Alignment(0.0, -0.2),
          colors: [
            const Color(0xFFFF6B6B).withValues(alpha: 0.28 * envelope),
            const Color(0xFFFFE156).withValues(alpha: 0.28 * envelope),
            const Color(0xFF6BE585).withValues(alpha: 0.28 * envelope),
            const Color(0xFF56CCF2).withValues(alpha: 0.30 * envelope),
            const Color(0xFFB388FF).withValues(alpha: 0.30 * envelope),
            const Color(0xFFFF85C0).withValues(alpha: 0.28 * envelope),
            const Color(0xFFFF6B6B).withValues(alpha: 0.28 * envelope),
          ],
          transform: GradientRotation(state.elapsedTime * 1.8),
        ).createShader(rect),
    );

    // Soft glowing tunnel vignette spotlight around the rocket.
    canvas.drawCircle(
      center,
      size.width * 0.78,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.28 * envelope),
            const Color(0xFF56CCF2).withValues(alpha: 0.14 * envelope),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.78)),
    );

    // Glowing rounded rainbow speed streaks fanning subtly from center.
    final glowPaint = Paint()..strokeCap = StrokeCap.round;
    final corePaint = Paint()..strokeCap = StrokeCap.round;
    for (final s in state.warpStreaks) {
      final sx = size.width * (0.5 + s.x * 0.5);
      final headY = s.yFraction * size.height;
      final tailY = (s.yFraction - s.length) * size.height;
      final fan = s.x * 16.0;
      final tail = Offset(sx - fan * 0.6, tailY);
      final head = Offset(sx + fan * 0.4, headY);
      final color = Color(s.colorArgb);

      // Soft colored outer glow.
      glowPaint
        ..color = color.withValues(alpha: 0.48 * envelope)
        ..strokeWidth = s.width * 2.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawLine(tail, head, glowPaint);

      // Crisp rounded rainbow streak line.
      corePaint
        ..color = Color.lerp(color, Colors.white, 0.35)!
            .withValues(alpha: 0.92 * envelope)
        ..strokeWidth = s.width;
      canvas.drawLine(tail, head, corePaint);

      // Tiny sparkling white tip dot.
      canvas.drawCircle(
        head,
        s.width * 0.55,
        Paint()..color = Colors.white.withValues(alpha: 0.9 * envelope),
      );
    }

    // Brief joyous starburst flash as the planet pops in at midpoint (0.5).
    final midDist = (p - 0.5).abs();
    if (midDist < 0.14) {
      final flash = math.pow(1.0 - midDist / 0.14, 2.0).toDouble();
      canvas.drawRect(
        rect,
        Paint()..color = const Color(0xFFFFF8DC).withValues(alpha: 0.55 * flash),
      );
    }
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
