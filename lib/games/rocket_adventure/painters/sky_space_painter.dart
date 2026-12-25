import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/planet_world.dart';
import '../models/rocket_phase.dart';
import '../models/rocket_state.dart';

/// Draws the sky-to-space backdrop, planet-specific low-altitude celestial
/// backdrops, twinkling stars, nebula wisps, shooting stars, interactive space
/// neighbor planets (all 9 Solar System worlds), the glowing curved horizon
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

    if (theme.id == PlanetId.moon || theme.id == PlanetId.mercury) {
      // Moon and Mercury already have starry skies down to the surface, so
      // blend directly into velvety outer space without brightening through
      // twilight.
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
        case PlanetId.venus:
          twiTop = const Color(0xFF47254D);
          twiMid = const Color(0xFF8C493E);
          twiBottom = const Color(0xFFD98752);
        case PlanetId.mars:
          twiTop = const Color(0xFF33215A);
          twiMid = const Color(0xFF5D3A82);
          twiBottom = const Color(0xFF9369A6);
        case PlanetId.jupiter:
          twiTop = const Color(0xFF2B1A4F);
          twiMid = const Color(0xFF6B3A63);
          twiBottom = const Color(0xFFAD6D68);
        case PlanetId.saturn:
          twiTop = const Color(0xFF281D5E);
          twiMid = const Color(0xFF5C3A85);
          twiBottom = const Color(0xFF9C6AA0);
        case PlanetId.uranus:
          twiTop = const Color(0xFF102A5C);
          twiMid = const Color(0xFF235C8E);
          twiBottom = const Color(0xFF58A6BA);
        case PlanetId.neptune:
          twiTop = const Color(0xFF0A1447);
          twiMid = const Color(0xFF1A2D7D);
          twiBottom = const Color(0xFF355AC2);
        case PlanetId.mercury:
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
    final baseAlpha = switch (theme.id) {
      PlanetId.moon => 0.09,
      PlanetId.mercury => 0.07,
      _ => 0.0,
    };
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
    final bool isOuterGiant = theme.id == PlanetId.jupiter ||
        theme.id == PlanetId.saturn ||
        theme.id == PlanetId.uranus ||
        theme.id == PlanetId.neptune;
    if (theme.id == PlanetId.moon || theme.id == PlanetId.mercury) {
      // Twinkling stars stay visible all the way down to altitude == 0.
      visibility = 1.0;
    } else if (isOuterGiant) {
      final altVis = ((state.altitude - 180.0) / 290.0).clamp(0.0, 1.0);
      final floor = switch (theme.id) {
        PlanetId.jupiter => 0.30,
        PlanetId.saturn => 0.36,
        PlanetId.uranus => 0.38,
        PlanetId.neptune => 0.46,
        _ => 0.32,
      };
      visibility = math.max(floor, altVis);
    } else {
      visibility = ((state.altitude - 230.0) / 240.0).clamp(0.0, 1.0);
    }
    if (visibility <= 0.01) return;

    final p = Paint();
    for (final dot in state.starfield) {
      final twinkle = 0.45 + 0.55 * math.sin(state.elapsedTime * 2.8 + dot.phase);
      final yOffset = ((state.altitude * 0.14) % 100) / 100.0;
      final yFrac = (dot.yFraction + yOffset * 0.18) % 0.92;
      // On gas/ice giants at low altitude, upper-sky stars sparkle brightest.
      final bandFade = isOuterGiant && state.altitude < 280
          ? (1.0 - (yFrac * 0.85)).clamp(0.28, 1.0)
          : 1.0;
      final pos = Offset(dot.xFraction * size.width, yFrac * size.height);
      p.color = Color(dot.colorArgb)
          .withValues(alpha: (visibility * twinkle * bandFade).clamp(0.0, 1.0));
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
      case PlanetId.mercury:
        _paintMercuryBigSun(canvas, size, alt, t, fade);
      case PlanetId.venus:
        _paintVenusGoldenHaze(canvas, size, alt, t, fade);
      case PlanetId.earth:
        _paintSmilingSun(canvas, size, alt, t, fade, isMars: false);
      case PlanetId.mars:
        _paintSmilingSun(canvas, size, alt, t, fade, isMars: true);
      case PlanetId.moon:
        _paintEarthInMoonSky(canvas, size, alt, t, fade);
      case PlanetId.jupiter:
        _paintJupiterSkyBackdrop(canvas, size, alt, t, fade);
      case PlanetId.saturn:
        _paintSaturnSkyRings(canvas, size, alt, t, fade);
      case PlanetId.uranus:
        _paintUranusSkyBackdrop(canvas, size, alt, t, fade);
      case PlanetId.neptune:
        _paintNeptuneSkyBackdrop(canvas, size, alt, t, fade);
    }
  }

  /// Huge bright smiling golden Sun blazing in Mercury's starry sky!
  static void _paintMercuryBigSun(
    Canvas canvas,
    Size size,
    double alt,
    double t,
    double fade,
  ) {
    const sunRadius = 56.0;
    final sunCenter = Offset(
      size.width * 0.74,
      size.height * 0.22 + alt * size.height * 0.0013,
    );
    canvas.save();
    canvas.translate(sunCenter.dx, sunCenter.dy);

    canvas.drawCircle(
      Offset.zero,
      108,
      Paint()
        ..color = const Color(0xFFFFD86B).withValues(alpha: 0.42 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 32),
    );
    canvas.save();
    canvas.rotate(t * 0.22);
    final rayPaint = Paint()
      ..color = const Color(0xFFFFDF73).withValues(alpha: 0.85 * fade)
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 12; i++) {
      final a = i * (math.pi * 2 / 12);
      canvas.drawLine(
        Offset(math.cos(a) * 63, math.sin(a) * 63),
        Offset(math.cos(a) * 86, math.sin(a) * 86),
        rayPaint,
      );
    }
    canvas.restore();

    canvas.drawCircle(
      Offset.zero,
      sunRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF8BD).withValues(alpha: fade),
            const Color(0xFFFFC13B).withValues(alpha: fade),
          ],
        ).createShader(
          Rect.fromCircle(center: Offset.zero, radius: sunRadius),
        ),
    );
    final cheek = Paint()
      ..color = const Color(0xFFFF926E).withValues(alpha: 0.55 * fade);
    canvas.drawCircle(const Offset(-24, 10), 8.5, cheek);
    canvas.drawCircle(const Offset(24, 10), 8.5, cheek);
    final face = Paint()..color = const Color(0xFF7D4500).withValues(alpha: fade);
    canvas.drawCircle(const Offset(-15, -6), 5.2, face);
    canvas.drawCircle(const Offset(15, -6), 5.2, face);
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, 7), width: 32, height: 22),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = const Color(0xFF7D4500).withValues(alpha: fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  /// Soft dreamy warm sun glowing behind pastel-gold atmospheric haze swirls.
  static void _paintVenusGoldenHaze(
    Canvas canvas,
    Size size,
    double alt,
    double t,
    double fade,
  ) {
    final shiftY = alt * size.height * 0.0012;
    final sunCenter = Offset(size.width * 0.52, size.height * 0.24 + shiftY);
    canvas.drawCircle(
      sunCenter,
      96,
      Paint()
        ..color = const Color(0xFFFFECAD).withValues(alpha: 0.45 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 36),
    );
    canvas.drawCircle(
      sunCenter,
      48,
      Paint()
        ..color = const Color(0xFFFFF6D1).withValues(alpha: 0.72 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    final drift = math.sin(t * 0.4) * 18.0;
    final hazePaint = Paint()
      ..color = const Color(0xFFFFE5A6).withValues(alpha: 0.32 * fade)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width * 0.34 + drift, size.height * 0.23 + shiftY),
          width: size.width * 0.78,
          height: 36,
        ),
        const Radius.circular(18),
      ),
      hazePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width * 0.68 - drift, size.height * 0.32 + shiftY),
          width: size.width * 0.74,
          height: 28,
        ),
        const Radius.circular(14),
      ),
      Paint()
        ..color = const Color(0xFFFFCE80).withValues(alpha: 0.28 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
  }

  /// Sweeping pastel caramel/cream cloud ribbons + Io & Europa moons above Jupiter.
  static void _paintJupiterSkyBackdrop(
    Canvas canvas,
    Size size,
    double alt,
    double t,
    double fade,
  ) {
    final shiftY = alt * size.height * 0.0011;
    final drift = math.sin(t * 0.35) * 16.0;
    final ribbonColors = <Color>[
      const Color(0xFFFFD8B0),
      const Color(0xFFE89B74),
      const Color(0xFFFFEBD6),
    ];
    for (int i = 0; i < ribbonColors.length; i++) {
      final y = size.height * (0.28 + i * 0.11) + shiftY;
      final path = Path()
        ..moveTo(-40, y + 10)
        ..quadraticBezierTo(
          size.width * 0.32 + drift * (i.isEven ? 1 : -1),
          y - 26,
          size.width * 0.68,
          y + 16,
        )
        ..quadraticBezierTo(
          size.width * 0.9,
          y + 34,
          size.width + 40,
          y - 12,
        );
      canvas.drawPath(
        path,
        Paint()
          ..color = ribbonColors[i].withValues(alpha: 0.26 * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 30
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }

    // Two cute glowing moons: Io (golden) and Europa (pale icy blue).
    final ioCenter = Offset(
      size.width * 0.72,
      size.height * 0.18 + shiftY + math.sin(t * 0.9) * 4,
    );
    canvas.drawCircle(
      ioCenter,
      20,
      Paint()
        ..color = const Color(0xFFFFE180).withValues(alpha: 0.32 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(
      ioCenter,
      13,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.3),
          colors: [
            const Color(0xFFFFF5AD).withValues(alpha: fade),
            const Color(0xFFE8A443).withValues(alpha: fade),
          ],
        ).createShader(Rect.fromCircle(center: ioCenter, radius: 13)),
    );

    final europaCenter = Offset(
      size.width * 0.86,
      size.height * 0.25 + shiftY + math.cos(t * 0.8) * 3,
    );
    canvas.drawCircle(
      europaCenter,
      15,
      Paint()
        ..color = const Color(0xFFD6F4FF).withValues(alpha: 0.30 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(
      europaCenter,
      9.5,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.3),
          colors: [
            const Color(0xFFFFFFFF).withValues(alpha: fade),
            const Color(0xFF9EC7DE).withValues(alpha: fade),
          ],
        ).createShader(Rect.fromCircle(center: europaCenter, radius: 9.5)),
    );
  }

  /// Luminous steeply tilted icy-cyan ring arch + soft mint aurora ribbon.
  static void _paintUranusSkyBackdrop(
    Canvas canvas,
    Size size,
    double alt,
    double t,
    double fade,
  ) {
    final shiftY = alt * size.height * 0.0014;
    final shimmer = 0.9 + 0.1 * math.sin(t * 1.7);

    // Soft mint-cyan aurora ribbon across upper sky.
    final wave = math.sin(t * 0.9) * 18.0;
    final auroraPath = Path()
      ..moveTo(-20, size.height * 0.24 + shiftY)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.12 + shiftY + wave,
        size.width * 0.68,
        size.height * 0.22 + shiftY - wave * 0.7,
      )
      ..quadraticBezierTo(
        size.width * 0.9,
        size.height * 0.28 + shiftY,
        size.width + 20,
        size.height * 0.16 + shiftY,
      );
    canvas.drawPath(
      auroraPath,
      Paint()
        ..color = const Color(0xFF7BFFEA).withValues(alpha: 0.30 * fade * shimmer)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 34
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );

    // Steeply tilted icy ring arching across Uranus' sky.
    canvas.save();
    canvas.translate(size.width * 0.56, size.height * 0.58 + shiftY);
    canvas.rotate(-0.62);
    final ringRect = Rect.fromCenter(
      center: Offset.zero,
      width: size.width * 2.1,
      height: size.height * 0.72,
    );
    canvas.drawArc(
      ringRect,
      math.pi * 1.04,
      math.pi * 0.92,
      false,
      Paint()
        ..color = const Color(0xFF9FFBFF).withValues(alpha: 0.28 * fade * shimmer)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 36
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawArc(
      ringRect,
      math.pi * 1.04,
      math.pi * 0.92,
      false,
      Paint()
        ..color = const Color(0xFFD9FFFF).withValues(alpha: 0.52 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset.zero,
        width: ringRect.width * 0.90,
        height: ringRect.height * 0.90,
      ),
      math.pi * 1.04,
      math.pi * 0.92,
      false,
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.42 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.restore();
  }

  /// Glowing icy moon Triton in upper-right sky + shimmering diamond wind streaks.
  static void _paintNeptuneSkyBackdrop(
    Canvas canvas,
    Size size,
    double alt,
    double t,
    double fade,
  ) {
    final shiftY = alt * size.height * 0.0012;
    // Shimmering diagonal/horizontal cyan wind streaks.
    for (int i = 0; i < 4; i++) {
      final cycle = (t * 0.35 + i * 0.27) % 1.0;
      final sx = -0.2 * size.width + cycle * size.width * 1.4;
      final sy = size.height * (0.18 + i * 0.10) + shiftY;
      final len = 68.0 + (i % 2) * 34.0;
      canvas.drawLine(
        Offset(sx, sy),
        Offset(sx + len, sy - 6),
        Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.transparent,
              const Color(0xFF91F0FF).withValues(alpha: 0.45 * fade),
              Colors.transparent,
            ],
          ).createShader(Rect.fromLTWH(sx, sy - 8, len, 14))
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        Offset(sx + len * 0.6, sy - 3.6),
        2.6,
        Paint()..color = Colors.white.withValues(alpha: 0.65 * fade),
      );
    }

    // Glowing icy moon Triton.
    final triton = Offset(
      size.width * 0.78,
      size.height * 0.20 + shiftY + math.sin(t * 0.65) * 4,
    );
    canvas.drawCircle(
      triton,
      36,
      Paint()
        ..color = const Color(0xFF99E3FF).withValues(alpha: 0.36 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.drawCircle(
      triton,
      24,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            const Color(0xFFF2FCFF).withValues(alpha: fade),
            const Color(0xFF8ABFE8).withValues(alpha: fade),
          ],
        ).createShader(Rect.fromCircle(center: triton, radius: 24)),
    );
    canvas.drawCircle(
      triton.translate(-7, -5),
      5,
      Paint()..color = const Color(0xFF6B9EC7).withValues(alpha: 0.45 * fade),
    );
    canvas.drawCircle(
      triton.translate(8, 7),
      4,
      Paint()..color = const Color(0xFF6B9EC7).withValues(alpha: 0.40 * fade),
    );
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
        final hasRingHalo = id == PlanetId.saturn || id == PlanetId.uranus;
        _paintTappableHalo(
          canvas,
          center,
          hasRingHalo ? radius * 1.54 : radius + 12.0,
          t + i * 1.3,
          vis,
        );
      }

      switch (id) {
        case PlanetId.mercury:
          _paintMercury(canvas, center, radius, vis);
        case PlanetId.venus:
          _paintVenus(canvas, center, radius, vis);
        case PlanetId.earth:
          _paintEarthMini(canvas, center, radius, vis, driftTime: t);
        case PlanetId.moon:
          _paintMoon(canvas, center, radius, vis);
        case PlanetId.mars:
          _paintMars(canvas, center, radius, vis);
        case PlanetId.jupiter:
          _paintJupiter(canvas, center, radius, vis);
        case PlanetId.saturn:
          _paintSaturn(canvas, center, radius * 0.88, vis);
        case PlanetId.uranus:
          _paintUranus(canvas, center, radius * 0.90, vis);
        case PlanetId.neptune:
          _paintNeptune(canvas, center, radius, vis);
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

  static void _paintMercury(
    Canvas canvas,
    Offset center,
    double r,
    double alpha,
  ) {
    final s = r / 24.0;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawCircle(
      Offset.zero,
      r + 8 * s,
      Paint()
        ..color = const Color(0xFFFFCF75).withValues(alpha: 0.28 * alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10 * s),
    );
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            const Color(0xFFE6DBD0).withValues(alpha: alpha),
            const Color(0xFFB8ADA2).withValues(alpha: alpha),
            const Color(0xFF786C61).withValues(alpha: alpha),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    final crater = Paint()
      ..color = const Color(0xFF7A6F63).withValues(alpha: 0.58 * alpha);
    final rim = Paint()
      ..color = const Color(0xFFFFECD1).withValues(alpha: 0.50 * alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4 * s;
    for (final c in <List<double>>[
      [-7, -5, 5.2],
      [8, -6, 3.8],
      [6, 7, 5.6],
      [-8, 8, 3.4],
    ]) {
      final pos = Offset(c[0] * s, c[1] * s);
      canvas.drawCircle(pos, c[2] * s, crater);
      canvas.drawCircle(pos, c[2] * s, rim);
    }
    canvas.restore();
  }

  static void _paintVenus(
    Canvas canvas,
    Offset center,
    double r,
    double alpha,
  ) {
    final s = r / 26.0;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawCircle(
      Offset.zero,
      r + 9 * s,
      Paint()
        ..color = const Color(0xFFFFD885).withValues(alpha: 0.30 * alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 11 * s),
    );
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.32, -0.35),
          colors: [
            const Color(0xFFFFE8B0).withValues(alpha: alpha),
            const Color(0xFFF5B254).withValues(alpha: alpha),
            const Color(0xFFC26B2B).withValues(alpha: alpha),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    final bandPaint = Paint()
      ..color = const Color(0xFFFFEFC7).withValues(alpha: 0.62 * alpha);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(-4 * s, -8 * s), width: r * 2.2, height: 7 * s),
        Radius.circular(4 * s),
      ),
      bandPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(5 * s, 5 * s), width: r * 2.2, height: 6 * s),
        Radius.circular(3 * s),
      ),
      Paint()..color = const Color(0xFFD97E32).withValues(alpha: 0.45 * alpha),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(-2 * s, 14 * s), width: r * 1.9, height: 5 * s),
        Radius.circular(3 * s),
      ),
      bandPaint,
    );
    canvas.restore();
    canvas.restore();
  }

  static void _paintJupiter(
    Canvas canvas,
    Offset center,
    double r,
    double alpha,
  ) {
    final s = r / 32.0;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawCircle(
      Offset.zero,
      r + 10 * s,
      Paint()
        ..color = const Color(0xFFFFBD87).withValues(alpha: 0.28 * alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 12 * s),
    );
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            const Color(0xFFFFE0BD).withValues(alpha: alpha),
            const Color(0xFFDF8B5C).withValues(alpha: alpha),
            const Color(0xFF9C4D34).withValues(alpha: alpha),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    // Horizontal caramel & cream gas bands.
    canvas.drawRect(
      Rect.fromLTWH(-r, -19 * s, r * 2, 7 * s),
      Paint()..color = const Color(0xFFFFEAD4).withValues(alpha: 0.72 * alpha),
    );
    canvas.drawRect(
      Rect.fromLTWH(-r, -8 * s, r * 2, 8 * s),
      Paint()..color = const Color(0xFFB85C3E).withValues(alpha: 0.62 * alpha),
    );
    canvas.drawRect(
      Rect.fromLTWH(-r, 4 * s, r * 2, 9 * s),
      Paint()..color = const Color(0xFFFFD8B0).withValues(alpha: 0.68 * alpha),
    );
    canvas.drawRect(
      Rect.fromLTWH(-r, 16 * s, r * 2, 8 * s),
      Paint()..color = const Color(0xFFA8523A).withValues(alpha: 0.56 * alpha),
    );
    // Iconic Great Red Spot!
    canvas.drawOval(
      Rect.fromCenter(center: Offset(9 * s, 9 * s), width: 17 * s, height: 10 * s),
      Paint()..color = const Color(0xFFD94A38).withValues(alpha: 0.92 * alpha),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(8 * s, 8 * s), width: 9 * s, height: 5 * s),
      Paint()..color = const Color(0xFFFF967A).withValues(alpha: 0.68 * alpha),
    );
    canvas.restore();
    canvas.restore();
  }

  static void _paintUranus(
    Canvas canvas,
    Offset center,
    double r,
    double alpha,
  ) {
    final s = r / 30.0;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.56);

    canvas.drawCircle(
      Offset.zero,
      r + 10 * s,
      Paint()
        ..color = const Color(0xFF8FFBFF).withValues(alpha: 0.28 * alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 12 * s),
    );

    final ringRect = Rect.fromCenter(
      center: Offset.zero,
      width: r * 3.0,
      height: r * 0.68,
    );
    // Back half of thin icy ring.
    canvas.drawArc(
      ringRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFFC7FFFF).withValues(alpha: 0.72 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5 * s,
    );

    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            const Color(0xFFD9FFFF).withValues(alpha: alpha),
            const Color(0xFF72E2E8).withValues(alpha: alpha),
            const Color(0xFF349CB5).withValues(alpha: alpha),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    canvas.drawRect(
      Rect.fromLTWH(-r, -9 * s, r * 2, 7 * s),
      Paint()..color = const Color(0xFFE0FFFF).withValues(alpha: 0.45 * alpha),
    );
    canvas.drawRect(
      Rect.fromLTWH(-r, 8 * s, r * 2, 6 * s),
      Paint()..color = const Color(0xFF2889A3).withValues(alpha: 0.34 * alpha),
    );
    canvas.restore();

    // Front half of thin icy ring.
    canvas.drawArc(
      ringRect,
      0,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFFE8FFFF).withValues(alpha: 0.90 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5 * s,
    );
    canvas.restore();
  }

  static void _paintNeptune(
    Canvas canvas,
    Offset center,
    double r,
    double alpha,
  ) {
    final s = r / 28.0;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawCircle(
      Offset.zero,
      r + 10 * s,
      Paint()
        ..color = const Color(0xFF59AFFF).withValues(alpha: 0.34 * alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 12 * s),
    );
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            const Color(0xFF78B9FF).withValues(alpha: alpha),
            const Color(0xFF2B60F0).withValues(alpha: alpha),
            const Color(0xFF102A80).withValues(alpha: alpha),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    // Bright cyan wind swirls.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(-3 * s, -8 * s), width: r * 2.1, height: 5.5 * s),
        Radius.circular(3 * s),
      ),
      Paint()..color = const Color(0xFF8FF5FF).withValues(alpha: 0.68 * alpha),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(5 * s, 3 * s), width: r * 1.9, height: 4.5 * s),
        Radius.circular(3 * s),
      ),
      Paint()..color = const Color(0xFFB8E8FF).withValues(alpha: 0.56 * alpha),
    );
    // Deep sapphire storm oval.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(-6 * s, 10 * s), width: 13 * s, height: 8 * s),
      Paint()..color = const Color(0xFF0E236E).withValues(alpha: 0.72 * alpha),
    );
    canvas.restore();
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

    // For Saturn & Uranus, draw the back arc of the luminous horizon rings
    // behind the planet sphere.
    if (theme.hasRings) {
      _paintSaturnHorizonRingHalf(
        canvas,
        size,
        center,
        radius,
        reveal,
        t,
        frontHalf: false,
        isUranus: theme.id == PlanetId.uranus,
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
      case PlanetId.mercury:
        _paintMercuryHorizonDetails(canvas, size, topY, drift);
      case PlanetId.venus:
        _paintVenusHorizonDetails(canvas, size, topY, drift);
      case PlanetId.earth:
        _paintEarthHorizonDetails(canvas, size, topY, drift, t);
      case PlanetId.moon:
        _paintMoonHorizonDetails(canvas, size, topY, drift);
      case PlanetId.mars:
        _paintMarsHorizonDetails(canvas, size, topY, drift);
      case PlanetId.jupiter:
        _paintJupiterHorizonDetails(canvas, size, topY, drift);
      case PlanetId.saturn:
        _paintSaturnHorizonDetails(canvas, size, topY, drift);
      case PlanetId.uranus:
        _paintUranusHorizonDetails(canvas, size, topY, drift);
      case PlanetId.neptune:
        _paintNeptuneHorizonDetails(canvas, size, topY, drift);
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

    // Front sweep of Saturn's or Uranus' luminous rings across the horizon.
    if (theme.hasRings) {
      _paintSaturnHorizonRingHalf(
        canvas,
        size,
        center,
        radius,
        reveal,
        t,
        frontHalf: true,
        isUranus: theme.id == PlanetId.uranus,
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

  static void _paintMercuryHorizonDetails(
    Canvas canvas,
    Size size,
    double topY,
    double drift,
  ) {
    final craters = <List<double>>[
      [0.20, 56, 52, 28],
      [0.43, 30, 34, 18],
      [0.64, 72, 58, 32],
      [0.82, 48, 38, 22],
      [0.36, 118, 66, 36],
      [0.72, 130, 46, 24],
    ];
    for (final c in craters) {
      final center = Offset(size.width * c[0] + drift * 0.6, topY + c[1]);
      final rect = Rect.fromCenter(center: center, width: c[2], height: c[3]);
      canvas.drawOval(
        rect,
        Paint()..color = const Color(0xFF7D7064).withValues(alpha: 0.62),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: center.translate(-2, -2),
          width: c[2] * 0.72,
          height: c[3] * 0.68,
        ),
        Paint()..color = const Color(0xFF63584D).withValues(alpha: 0.42),
      );
      canvas.drawArc(
        rect,
        0.15,
        math.pi - 0.3,
        false,
        Paint()
          ..color = const Color(0xFFFFECD1).withValues(alpha: 0.62)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }
  }

  static void _paintVenusHorizonDetails(
    Canvas canvas,
    Size size,
    double topY,
    double drift,
  ) {
    final bands = <Map<String, Object>>[
      {'y': 26.0, 'h': 26.0, 'c': const Color(0xFFFFF2C4), 'a': 0.56},
      {'y': 64.0, 'h': 28.0, 'c': const Color(0xFFD98134), 'a': 0.45},
      {'y': 102.0, 'h': 24.0, 'c': const Color(0xFFFFE199), 'a': 0.54},
      {'y': 142.0, 'h': 32.0, 'c': const Color(0xFFC26C2D), 'a': 0.44},
    ];
    for (int i = 0; i < bands.length; i++) {
      final b = bands[i];
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            size.width * 0.5 + drift * (i.isEven ? 0.6 : -0.6),
            topY + (b['y'] as double) + 32,
          ),
          width: size.width * 1.45,
          height: (b['h'] as double) * 2.1,
        ),
        Paint()..color = (b['c'] as Color).withValues(alpha: b['a'] as double),
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.38 + drift * 0.8, topY + 78),
        width: 112,
        height: 26,
      ),
      Paint()..color = const Color(0xFFFFF5D4).withValues(alpha: 0.48),
    );
  }

  static void _paintJupiterHorizonDetails(
    Canvas canvas,
    Size size,
    double topY,
    double drift,
  ) {
    final bands = <Map<String, Object>>[
      {'y': 22.0, 'h': 22.0, 'c': const Color(0xFFFFEBD6), 'a': 0.68},
      {'y': 50.0, 'h': 26.0, 'c': const Color(0xFFC46D5E), 'a': 0.58},
      {'y': 82.0, 'h': 28.0, 'c': const Color(0xFFFFD8B0), 'a': 0.64},
      {'y': 116.0, 'h': 30.0, 'c': const Color(0xFFA85438), 'a': 0.55},
      {'y': 152.0, 'h': 26.0, 'c': const Color(0xFFF5BC94), 'a': 0.58},
    ];
    for (final b in bands) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width * 0.5, topY + (b['y'] as double) + 36),
          width: size.width * 1.48,
          height: (b['h'] as double) * 2.15,
        ),
        Paint()..color = (b['c'] as Color).withValues(alpha: b['a'] as double),
      );
    }
    // Iconic swirling Great Red Spot on the horizon globe!
    final spotCenter = Offset(size.width * 0.60 + drift * 0.85, topY + 94);
    canvas.drawOval(
      Rect.fromCenter(center: spotCenter, width: 92, height: 42),
      Paint()..color = const Color(0xFFD94A38).withValues(alpha: 0.88),
    );
    canvas.drawOval(
      Rect.fromCenter(center: spotCenter.translate(-6, -3), width: 52, height: 22),
      Paint()..color = const Color(0xFFFF9B7D).withValues(alpha: 0.65),
    );
    canvas.drawOval(
      Rect.fromCenter(center: spotCenter.translate(-6, -3), width: 24, height: 10),
      Paint()..color = const Color(0xFFFFDFC7).withValues(alpha: 0.62),
    );
  }

  static void _paintUranusHorizonDetails(
    Canvas canvas,
    Size size,
    double topY,
    double drift,
  ) {
    final bands = <Map<String, Object>>[
      {'y': 26.0, 'h': 24.0, 'c': const Color(0xFFE8FFFF), 'a': 0.54},
      {'y': 64.0, 'h': 28.0, 'c': const Color(0xFF4CC6D6), 'a': 0.42},
      {'y': 108.0, 'h': 26.0, 'c': const Color(0xFFBBFFFF), 'a': 0.46},
      {'y': 148.0, 'h': 32.0, 'c': const Color(0xFF2F94AD), 'a': 0.40},
    ];
    for (final b in bands) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width * 0.5, topY + (b['y'] as double) + 34),
          width: size.width * 1.44,
          height: (b['h'] as double) * 2.1,
        ),
        Paint()..color = (b['c'] as Color).withValues(alpha: b['a'] as double),
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.34 + drift * 0.7, topY + 86),
        width: 86,
        height: 22,
      ),
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.42),
    );
  }

  static void _paintNeptuneHorizonDetails(
    Canvas canvas,
    Size size,
    double topY,
    double drift,
  ) {
    final bands = <Map<String, Object>>[
      {'y': 28.0, 'h': 22.0, 'c': const Color(0xFF7BE8FF), 'a': 0.48},
      {'y': 64.0, 'h': 28.0, 'c': const Color(0xFF1A3DA8), 'a': 0.52},
      {'y': 104.0, 'h': 24.0, 'c': const Color(0xFF66B5FF), 'a': 0.46},
      {'y': 146.0, 'h': 32.0, 'c': const Color(0xFF0E2578), 'a': 0.52},
    ];
    for (final b in bands) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width * 0.5, topY + (b['y'] as double) + 34),
          width: size.width * 1.46,
          height: (b['h'] as double) * 2.1,
        ),
        Paint()..color = (b['c'] as Color).withValues(alpha: b['a'] as double),
      );
    }
    // Bright cyan wind streak ribbons.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width * 0.68 + drift * 0.9, topY + 58),
          width: 120,
          height: 12,
        ),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFC2F7FF).withValues(alpha: 0.62),
    );
    // Deep sapphire Great Dark Spot + bright companion cloud oval.
    final storm = Offset(size.width * 0.36 + drift * 0.75, topY + 98);
    canvas.drawOval(
      Rect.fromCenter(center: storm, width: 84, height: 36),
      Paint()..color = const Color(0xFF091B5E).withValues(alpha: 0.76),
    );
    canvas.drawOval(
      Rect.fromCenter(center: storm.translate(22, -16), width: 46, height: 14),
      Paint()..color = const Color(0xFFD6FAFF).withValues(alpha: 0.68),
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
    bool isUranus = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy - radius * 0.72);
    canvas.rotate(isUranus ? -0.44 : -0.18);

    final ringRect = Rect.fromCenter(
      center: Offset.zero,
      width: radius * (isUranus ? 2.55 : 2.65),
      height: radius * (isUranus ? 0.54 : 0.64),
    );
    final startAngle = frontHalf ? 0.0 : math.pi;
    final shimmer = 0.9 + 0.1 * math.sin(t * 1.8);
    final auraColor =
        isUranus ? const Color(0xFF9FFBFF) : const Color(0xFFFFE49E);
    final mainColor =
        isUranus ? const Color(0xFFC7FFFF) : const Color(0xFFFFDF9B);
    final stripeColor =
        isUranus ? const Color(0xFFFFFFFF) : const Color(0xFFFFF8DC);

    // Outer glow aura.
    canvas.drawArc(
      ringRect,
      startAngle,
      math.pi,
      false,
      Paint()
        ..color = auraColor
            .withValues(alpha: (frontHalf ? 0.36 : 0.24) * reveal * shimmer)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isUranus ? 26 : 38
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    // Main ring band.
    canvas.drawArc(
      ringRect,
      startAngle,
      math.pi,
      false,
      Paint()
        ..color = mainColor.withValues(alpha: (frontHalf ? 0.76 : 0.50) * reveal)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isUranus ? 13 : 24,
    );
    // Crisp bright center highlight stripe.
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
        ..color =
            stripeColor.withValues(alpha: (frontHalf ? 0.80 : 0.45) * reveal)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isUranus ? 4 : 6,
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
