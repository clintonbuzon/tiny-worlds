import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/boat_world.dart';

/// Paints the lush multi-mood storybook ocean scenery for Ocean Boats:
/// skies, smiling sun/moon, aurora, rainbow, tropical lighthouse islands,
/// seagulls, breaching Blue Whale, leaping dolphins, layered waves,
/// surfing big-wave crest, kelp & coral seafloor, bioluminescence,
/// 6 animated sea creatures, 5 sparkling treasures, golden Treasure Scoop,
/// 3 bobbing surface toys, water cannon droplets, and confetti sparkles.
class OceanSceneryPainter {
  OceanSceneryPainter._();

  static const double waterlineYFraction = 0.52;
  static const double islandParallax = 0.45;

  /// Converts a world X coordinate into screen X so `distance` equals the boat's world X.
  static double worldToScreenX(
    double worldX,
    double distance,
    double width,
    double boatScreenXFrac,
  ) {
    return (worldX - distance) + width * boatScreenXFrac;
  }

  /// Parallax screen X for distant horizon islands (matches `BoatSimEngine.islandParallax`).
  static double islandToScreenX(
    double worldX,
    double distance,
    double width,
    double boatScreenXFrac,
  ) {
    return (worldX - distance * islandParallax) + width * boatScreenXFrac;
  }

  /// Resting vertical screen coordinate for underwater creatures and treasures.
  static double underwaterYFor(
    double depthFrac,
    double waterlineY,
    double viewportHeight,
  ) {
    final span = math.max(80.0, viewportHeight - waterlineY - 66.0);
    return waterlineY + 26.0 + depthFrac * span;
  }

  /// Smooth layered sine wave displacement at [screenX].
  static double waveOffsetAt(
    double screenX,
    double distance,
    double elapsedTime, {
    double bigWaveBoost = 0.0,
  }) {
    return math.sin((screenX + distance * 0.65) * 0.022 + elapsedTime * 2.6) *
            (6.5 + bigWaveBoost * 10.0) +
        math.sin((screenX * 0.045) - elapsedTime * 1.9) * 3.0;
  }

  /// Returns the current surf boost envelope `0..1` for active big waves.
  static double bigWaveBoostFor(BoatState state) =>
      state.bigWaveActive ? math.sin(state.bigWaveProgress * math.pi) : 0.0;

  /// Draws sky, mood celestial features, islands, seagulls, whale, dolphins,
  /// and the back ocean wave band behind the player's boat.
  static void paintBackground(Canvas canvas, Size size, BoatState state) {
    final theme = OceanMoodTheme.of(state.mood);
    final waterlineY = size.height * waterlineYFraction;
    final boost = bigWaveBoostFor(state);

    _paintSky(canvas, size, theme, waterlineY);
    _paintMoodSkyDetails(canvas, size, state, theme, waterlineY);
    _paintIslands(canvas, size, state, waterlineY);
    _paintSeagulls(canvas, size, state);
    if (state.whaleEvent.active) {
      _paintBreachingWhale(canvas, size, state, waterlineY);
    }
    _paintDolphins(canvas, size, state, waterlineY);
    _paintBackWaveBand(canvas, size, state, theme, waterlineY, boost);
  }

  /// Draws the curling surf wave, translucent underwater ocean body, seafloor
  /// flora, bioluminescence, sea creatures, treasures, Treasure Scoop, surface
  /// toys, water cannon droplets, celebration particles, and mood flash.
  static void paintUnderwaterAndForeground(
    Canvas canvas,
    Size size,
    BoatState state,
  ) {
    final theme = OceanMoodTheme.of(state.mood);
    final waterlineY = size.height * waterlineYFraction;
    final boost = bigWaveBoostFor(state);

    if (state.bigWaveActive) {
      _paintBigSurfWave(canvas, size, state, waterlineY, boost);
    }

    _paintFrontWaterBody(canvas, size, state, theme, waterlineY, boost);
    _paintSeafloorAndFlora(canvas, size, state, theme, waterlineY);
    _paintAmbientBubbles(canvas, size, state, waterlineY);

    if (theme.hasBioluminescence) {
      _paintBioluminescence(canvas, size, state, waterlineY);
    }

    _paintSeaCreatures(canvas, size, state, waterlineY);
    _paintTreasures(canvas, size, state, waterlineY);
    _paintSonarAimBeam(canvas, size, state, waterlineY, boost);

    if (state.scoopLine.active) {
      _paintTreasureScoop(canvas, size, state, waterlineY, boost);
    }

    _paintSurfaceToys(canvas, size, state, waterlineY, boost);
    _paintWaterDroplets(canvas, size, state);
    _paintPopParticles(canvas, size, state);

    if (state.moodFlashTimer > 0.0) {
      _paintMoodFlash(canvas, size, state);
    }
  }

  static void _paintSky(
    Canvas canvas,
    Size size,
    OceanMoodTheme theme,
    double waterlineY,
  ) {
    final skyRect = Rect.fromLTWH(0, 0, size.width, waterlineY + 34.0);
    canvas.drawRect(
      skyRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(theme.skyTopArgb),
            Color(theme.skyBottomArgb),
          ],
        ).createShader(skyRect),
    );
  }

  static void _paintMoodSkyDetails(
    Canvas canvas,
    Size size,
    BoatState state,
    OceanMoodTheme theme,
    double waterlineY,
  ) {
    switch (state.mood) {
      case OceanMood.sunnyLagoon:
        _paintSmilingSun(canvas, size, state.elapsedTime);
        _paintClouds(
          canvas,
          size,
          state,
          topColor: Colors.white.withValues(alpha: 0.96),
          bottomColor: const Color(0xFFD6EEFF).withValues(alpha: 0.88),
          smiling: false,
        );
      case OceanMood.goldenSunset:
        _paintSunsetSunAndShimmer(canvas, size, state, waterlineY);
        _paintClouds(
          canvas,
          size,
          state,
          topColor: const Color(0xFFFFEFE0).withValues(alpha: 0.94),
          bottomColor: const Color(0xFFFFBE98).withValues(alpha: 0.86),
          smiling: false,
        );
      case OceanMood.rainbowShowers:
        _paintRainbowArc(canvas, size, waterlineY);
        _paintClouds(
          canvas,
          size,
          state,
          topColor: Colors.white.withValues(alpha: 0.96),
          bottomColor: const Color(0xFFCDE9FF).withValues(alpha: 0.90),
          smiling: true,
        );
        _paintSparklingRain(canvas, size, state.elapsedTime, waterlineY);
      case OceanMood.starryGlow:
        _paintStars(canvas, size, state.elapsedTime, waterlineY);
        _paintAuroraRibbon(canvas, size, state.elapsedTime, waterlineY);
        _paintCrescentMoon(canvas, size, state.elapsedTime);
    }
  }

  static void _paintSmilingSun(Canvas canvas, Size size, double elapsed) {
    // Upper-right placement keeps clear of the top banner and central action.
    final center = Offset(size.width * 0.84, size.height * 0.17);
    final radius = (size.shortestSide * 0.072).clamp(32.0, 52.0);

    canvas.drawCircle(
      center,
      radius * 2.35,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF39C).withValues(alpha: 0.56),
            const Color(0xFFFFD84A).withValues(alpha: 0.18),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 2.35)),
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(elapsed * 0.22);
    final rayPaint = Paint()
      ..color = const Color(0xFFFFE761).withValues(alpha: 0.94)
      ..strokeWidth = radius * 0.21
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 10; i++) {
      final a = i * (math.pi * 2.0 / 10.0);
      final inner = radius * 1.24;
      final outer = radius * (i.isEven ? 1.66 : 1.46);
      canvas.drawLine(
        Offset(math.cos(a) * inner, math.sin(a) * inner),
        Offset(math.cos(a) * outer, math.sin(a) * outer),
        rayPaint,
      );
    }
    canvas.restore();

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.25, -0.3),
          colors: <Color>[Color(0xFFFFF6A8), Color(0xFFFFC736)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    _drawCuteFace(
      canvas,
      center,
      radius,
      inkColor: const Color(0xFF7A4700),
      cheekColor: const Color(0xFFFF8C66).withValues(alpha: 0.58),
    );
  }

  static void _paintSunsetSunAndShimmer(
    Canvas canvas,
    Size size,
    BoatState state,
    double waterlineY,
  ) {
    final center = Offset(size.width * 0.72, waterlineY - 14.0);
    final radius = (size.shortestSide * 0.115).clamp(48.0, 82.0);

    // Wide peach/coral horizon glow.
    canvas.drawCircle(
      center,
      radius * 2.9,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFE082).withValues(alpha: 0.65),
            const Color(0xFFFF8A65).withValues(alpha: 0.28),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 2.9)),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFFF176), Color(0xFFFF7043)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    // Shimmer ribbons just above the waterline.
    for (int i = 0; i < 4; i++) {
      final y = waterlineY - 2.0 + i * 7.0;
      final wobble = math.sin(state.elapsedTime * 2.8 + i * 1.4) * 14.0;
      final w = radius * (1.5 - i * 0.22);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(center.dx + wobble, y),
            width: w,
            height: 4.5,
          ),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFFFFE599).withValues(alpha: 0.42 - i * 0.06),
      );
    }
  }

  static void _paintRainbowArc(Canvas canvas, Size size, double waterlineY) {
    const colors = <Color>[
      Color(0xFFFF595E),
      Color(0xFFFF924C),
      Color(0xFFFFCA3A),
      Color(0xFF8AC926),
      Color(0xFF1982C4),
      Color(0xFF6A4C93),
    ];
    final center = Offset(size.width * 0.50, waterlineY + 18.0);
    final outerR = math.min(size.width * 0.46, waterlineY * 0.96);
    final bandWidth = (outerR * 0.068).clamp(8.0, 15.0);

    for (int i = 0; i < colors.length; i++) {
      final r = outerR - i * bandWidth;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = colors[i].withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = bandWidth + 0.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  static void _paintSparklingRain(
    Canvas canvas,
    Size size,
    double elapsed,
    double waterlineY,
  ) {
    final streakPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.56)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 34; i++) {
      final speed = 210.0 + (i % 4) * 45.0;
      final rawX = ((i * 89.0) - elapsed * 62.0) % (size.width + 60.0);
      final x = rawX < -30.0 ? rawX + size.width + 60.0 : rawX;
      final y = ((i * 53.0) + elapsed * speed) % (waterlineY + 24.0);
      canvas.drawLine(Offset(x, y), Offset(x - 6.0, y + 18.0), streakPaint);

      if (i % 4 == 0) {
        canvas.drawCircle(
          Offset(x - 3.0, y + 9.0),
          2.1,
          Paint()..color = const Color(0xFFBDF7FF).withValues(alpha: 0.78),
        );
      }
    }
  }

  static void _paintStars(
    Canvas canvas,
    Size size,
    double elapsed,
    double waterlineY,
  ) {
    for (int i = 0; i < 46; i++) {
      final fx = ((i * 73 + 17) % 100) / 100.0;
      final fy = ((i * 39 + 9) % 74) / 100.0;
      final twinkle = 0.55 + 0.45 * math.sin(elapsed * 2.5 + i * 1.6);
      final pt = Offset(fx * size.width, fy * waterlineY * 0.90);

      if (i % 6 == 0) {
        canvas.save();
        canvas.translate(pt.dx, pt.dy);
        canvas.rotate(math.sin(elapsed * 0.9 + i) * 0.2);
        _drawStar(
          canvas,
          outerR: 5.5 + twinkle * 2.8,
          innerR: 2.3 + twinkle * 1.1,
          paint: Paint()
            ..color =
                const Color(0xFFFFF4A8).withValues(alpha: 0.74 + twinkle * 0.24),
        );
        canvas.restore();
      } else {
        canvas.drawCircle(
          pt,
          1.4 + (i % 3) * 0.8 * twinkle,
          Paint()
            ..color = (i.isEven ? Colors.white : const Color(0xFFCCF2FF))
                .withValues(alpha: 0.48 + twinkle * 0.48),
        );
      }
    }
  }

  static void _paintAuroraRibbon(
    Canvas canvas,
    Size size,
    double elapsed,
    double waterlineY,
  ) {
    final bands = <Color>[
      const Color(0xFF3FFFD2).withValues(alpha: 0.26),
      const Color(0xFF56C2FF).withValues(alpha: 0.20),
      const Color(0xFFA975FF).withValues(alpha: 0.18),
    ];

    for (int b = 0; b < bands.length; b++) {
      final baseY = waterlineY * (0.28 + b * 0.11);
      final path = Path();
      for (double x = -20.0; x <= size.width + 20.0; x += 24.0) {
        final y = baseY +
            math.sin(x * 0.008 + elapsed * (0.9 + b * 0.22) + b * 1.5) * 20.0 +
            math.sin(x * 0.017 - elapsed * 0.6) * 9.0;
        if (x == -20.0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = bands[b]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 24.0 - b * 3.0
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }
  }

  static void _paintCrescentMoon(Canvas canvas, Size size, double elapsed) {
    final center = Offset(size.width * 0.84, size.height * 0.17);
    final radius = (size.shortestSide * 0.068).clamp(30.0, 48.0);

    canvas.drawCircle(
      center,
      radius * 2.4,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF8C4).withValues(alpha: 0.40),
            const Color(0xFF8EC5FF).withValues(alpha: 0.12),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 2.4)),
    );

    final outer = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final cutout = Path()
      ..addOval(
        Rect.fromCircle(
          center: center.translate(-radius * 0.40, -radius * 0.18),
          radius: radius * 0.82,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, outer, cutout);

    canvas.drawPath(
      crescent,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFFFFBE2), Color(0xFFF7DC79)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    // Friendly smiling eye & grin on the crescent belly.
    final ink = Paint()..color = const Color(0xFF5D4B1F);
    canvas.drawCircle(center.translate(radius * 0.44, radius * 0.02), radius * 0.08, ink);
    canvas.drawArc(
      Rect.fromCenter(
        center: center.translate(radius * 0.34, radius * 0.24),
        width: radius * 0.34,
        height: radius * 0.26,
      ),
      0.15,
      math.pi * 0.72,
      false,
      Paint()
        ..color = const Color(0xFF5D4B1F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.07
        ..strokeCap = StrokeCap.round,
    );

    // Floating little moon sparkle.
    final sparklePulse = 0.75 + 0.25 * math.sin(elapsed * 3.0);
    canvas.save();
    canvas.translate(center.dx - radius * 0.52, center.dy + radius * 0.34);
    _drawStar(
      canvas,
      outerR: 7.0 * sparklePulse,
      innerR: 2.8 * sparklePulse,
      paint: Paint()..color = const Color(0xFFFFF6B3),
    );
    canvas.restore();
  }

  static void _paintClouds(
    Canvas canvas,
    Size size,
    BoatState state, {
    required Color topColor,
    required Color bottomColor,
    required bool smiling,
  }) {
    final span = size.width + 320.0;
    for (int i = 0; i < 5; i++) {
      final rawX = (i * 270.0) -
          (state.distance * 0.06 + state.elapsedTime * (10.0 + (i % 3) * 3.5));
      final x = ((rawX % span) + span) % span - 160.0;
      final y = size.height * (0.12 + (i % 3) * 0.085);
      final scale = 0.78 + (i % 3) * 0.16;

      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scale);
      final bottomPaint = Paint()..color = bottomColor;
      final topPaint = Paint()..color = topColor;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-46, 5, 92, 22),
          const Radius.circular(12),
        ),
        bottomPaint,
      );
      canvas.drawCircle(const Offset(-28, 2), 20, topPaint);
      canvas.drawCircle(const Offset(-2, -13), 26, topPaint);
      canvas.drawCircle(const Offset(24, -4), 21, topPaint);
      canvas.drawCircle(const Offset(36, 7), 15, topPaint);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-46, -2, 92, 22),
          const Radius.circular(11),
        ),
        topPaint,
      );
      if (smiling) {
        _drawCuteFace(
          canvas,
          const Offset(2, 0),
          18.0,
          inkColor: const Color(0xFF456080),
          cheekColor: const Color(0xFFFF9EC4).withValues(alpha: 0.50),
        );
      }
      canvas.restore();
    }
  }

  static void _paintIslands(
    Canvas canvas,
    Size size,
    BoatState state,
    double waterlineY,
  ) {
    for (final island in state.islands) {
      final sx = islandToScreenX(
        island.worldX,
        state.distance,
        size.width,
        state.boatScreenXFrac,
      );
      if (sx < -island.width - 120.0 || sx > size.width + island.width + 120.0) {
        continue;
      }

      canvas.save();
      canvas.translate(sx, waterlineY + 8.0);

      // Sandy mound silhouette.
      final halfW = island.width * 0.5;
      final sandPath = Path()
        ..moveTo(-halfW, 0)
        ..quadraticBezierTo(-halfW * 0.55, -island.height * 1.15, 0, -island.height)
        ..quadraticBezierTo(halfW * 0.60, -island.height * 1.12, halfW, 0)
        ..close();
      canvas.drawPath(
        sandPath,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFFFE094), Color(0xFFDFB062)],
          ).createShader(Rect.fromLTWH(-halfW, -island.height, island.width, island.height)),
      );

      // Green grassy crest cap.
      final grassPath = Path()
        ..moveTo(-halfW * 0.56, -island.height * 0.42)
        ..quadraticBezierTo(0, -island.height * 1.24, halfW * 0.56, -island.height * 0.42)
        ..quadraticBezierTo(0, -island.height * 0.58, -halfW * 0.56, -island.height * 0.42)
        ..close();
      canvas.drawPath(grassPath, Paint()..color = const Color(0xFF4EC95E));

      // Palm trees.
      for (int p = 0; p < island.palmCount; p++) {
        final offsetX = island.hasLighthouse
            ? -halfW * 0.34 - p * 22.0
            : (p - (island.palmCount - 1) * 0.5) * 34.0;
        final treeScale = 0.68 + ((island.seed + p * 7) % 3) * 0.12;
        canvas.save();
        canvas.translate(offsetX, -island.height * 0.56);
        canvas.scale(treeScale);
        _drawIslandPalm(canvas, state.elapsedTime, island.seed + p * 3.1);
        canvas.restore();
      }

      // Friendly red-and-white striped lighthouse.
      if (island.hasLighthouse) {
        canvas.save();
        canvas.translate(halfW * 0.24, -island.height * 0.58);
        _drawIslandLighthouse(canvas, state.elapsedTime, state.lanternAmount);
        canvas.restore();
      }

      canvas.restore();
    }
  }

  static void _drawIslandPalm(Canvas canvas, double elapsed, double phase) {
    final sway = math.sin(elapsed * 1.7 + phase) * 5.0;
    final trunk = Path()
      ..moveTo(-6, 0)
      ..quadraticBezierTo(-14, -36, 4 + sway, -76)
      ..lineTo(12 + sway, -76)
      ..quadraticBezierTo(-2, -36, 6, 0)
      ..close();
    canvas.drawPath(trunk, Paint()..color = const Color(0xFFA96E3B));

    final crown = Offset(8 + sway, -76);
    const frondAngles = <double>[-2.65, -2.0, -1.25, -0.5, 0.22];
    final frondPaint = Paint()..color = const Color(0xFF33B957);
    for (final a in frondAngles) {
      canvas.save();
      canvas.translate(crown.dx, crown.dy);
      canvas.rotate(a);
      final frond = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(18, -15, 40, 4)
        ..quadraticBezierTo(18, -2, 0, 5)
        ..close();
      canvas.drawPath(frond, frondPaint);
      canvas.restore();
    }

    final coconut = Paint()..color = const Color(0xFF6B4226);
    canvas.drawCircle(crown.translate(-5, 5), 4.5, coconut);
    canvas.drawCircle(crown.translate(5, 6), 4.5, coconut);
  }

  static void _drawIslandLighthouse(
    Canvas canvas,
    double elapsed,
    double lanternAmount,
  ) {
    if (lanternAmount > 0.1) {
      final sweep = math.sin(elapsed * 1.35) * 0.34;
      final alpha = (0.36 * lanternAmount).clamp(0.05, 0.42);
      canvas.save();
      canvas.translate(0, -76);
      canvas.rotate(sweep);
      final beamLeft = Path()
        ..moveTo(0, -4)
        ..lineTo(-148, -32)
        ..lineTo(-148, 22)
        ..close();
      final beamRight = Path()
        ..moveTo(0, -4)
        ..lineTo(148, -26)
        ..lineTo(148, 26)
        ..close();
      final beamPaint = Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            const Color(0xFFFFF494).withValues(alpha: alpha),
            const Color(0xFFFFF494).withValues(alpha: 0.0),
          ],
        ).createShader(const Rect.fromLTWH(-150, -34, 150, 60));
      canvas.drawPath(beamLeft, beamPaint);
      canvas.drawPath(
        beamRight,
        Paint()
          ..shader = LinearGradient(
            colors: <Color>[
              const Color(0xFFFFF494).withValues(alpha: alpha),
              const Color(0xFFFFF494).withValues(alpha: 0.0),
            ],
          ).createShader(const Rect.fromLTWH(0, -34, 150, 60)),
      );
      canvas.restore();
    }

    for (int s = 0; s < 5; s++) {
      final yBot = -s * 13.5;
      final yTop = yBot - 13.5;
      final wBot = 19.0 - s * 1.9;
      final wTop = 19.0 - (s + 1) * 1.9;
      final stripe = Path()
        ..moveTo(-wBot, yBot)
        ..lineTo(-wTop, yTop)
        ..lineTo(wTop, yTop)
        ..lineTo(wBot, yBot)
        ..close();
      canvas.drawPath(
        stripe,
        Paint()..color = s.isEven ? Colors.white : const Color(0xFFE6483B),
      );
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-13, -69, 26, 4.5),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF2F3E5C),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-9.5, -82, 19, 13),
        const Radius.circular(3),
      ),
      Paint()
        ..color = lanternAmount > 0.1
            ? const Color(0xFFFFF176)
            : const Color(0xFFFFE59D),
    );
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, -82), width: 22, height: 18),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFFE6483B),
    );
    canvas.drawCircle(
      const Offset(0, -93),
      3.0,
      Paint()..color = const Color(0xFFFFD54F),
    );
  }

  static void _paintSeagulls(Canvas canvas, Size size, BoatState state) {
    final wingPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    for (final gull in state.seagulls) {
      final gx = gull.normX * size.width;
      final gy = gull.normY * size.height + math.sin(gull.bobTimer) * 7.0;
      final flap = math.sin(gull.wingPhase) * 8.0;

      canvas.save();
      canvas.translate(gx, gy);
      final leftWing = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-9, -11 + flap, -19, -2 + flap * 0.7);
      final rightWing = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(9, -11 + flap, 19, -2 + flap * 0.7);
      canvas.drawPath(leftWing, wingPaint);
      canvas.drawPath(rightWing, wingPaint);
      canvas.drawCircle(
        Offset.zero,
        2.6,
        Paint()..color = const Color(0xFFFFB74D),
      );
      canvas.restore();
    }
  }

  static void _paintBreachingWhale(
    Canvas canvas,
    Size size,
    BoatState state,
    double waterlineY,
  ) {
    final whale = state.whaleEvent;
    final p = whale.progress.clamp(0.0, 1.0);
    final lift = math.sin(p * math.pi);
    final wx = whale.normX * size.width;
    final wy = waterlineY + 48.0 - lift * 155.0;
    final tilt = math.cos(p * math.pi) * -0.58;

    // Rainbow-heart fountain spout above the breach apex!
    if (lift > 0.25) {
      final spoutX = wx + (whale.facingRight ? 26.0 : -26.0);
      final spoutBaseY = wy - 56.0;
      final spoutHeight = 58.0 * lift;
      final sprayColors = <Color>[
        const Color(0xFF9DF2FF),
        const Color(0xFFFF9DE2),
        const Color(0xFFFFE46B),
        const Color(0xFF8EF5B8),
      ];
      for (int i = 0; i < 12; i++) {
        final side = i.isEven ? 1.0 : -1.0;
        final t = ((whale.spoutPhase * 0.28 + i * 0.17) % 1.0);
        final dx = side * (10.0 + t * 54.0);
        final dy = -spoutHeight * math.sin(t * math.pi * 0.92);
        final pt = Offset(spoutX + dx, spoutBaseY + dy);
        final color = sprayColors[i % sprayColors.length];
        if (i % 3 == 0) {
          _drawHeart(canvas, pt, 8.5 * (1.0 - t * 0.3), Paint()..color = color);
        } else {
          canvas.drawCircle(
            pt,
            5.0 * (1.0 - t * 0.35),
            Paint()..color = color.withValues(alpha: 0.92),
          );
        }
      }
    }

    canvas.save();
    canvas.translate(wx, wy);
    if (!whale.facingRight) canvas.scale(-1.0, 1.0);
    canvas.rotate(tilt);

    // Tail fluke.
    final tail = Path()
      ..moveTo(-88, 12)
      ..quadraticBezierTo(-132, -26, -138, -10)
      ..quadraticBezierTo(-120, 10, -108, 16)
      ..quadraticBezierTo(-128, 30, -132, 46)
      ..quadraticBezierTo(-104, 34, -84, 22)
      ..close();
    canvas.drawPath(tail, Paint()..color = const Color(0xFF2884DE));

    // Big friendly curved whale body.
    final body = Path()
      ..moveTo(-92, 16)
      ..quadraticBezierTo(-42, -62, 54, -46)
      ..quadraticBezierTo(116, -34, 114, 18)
      ..quadraticBezierTo(98, 56, 20, 56)
      ..quadraticBezierTo(-56, 56, -92, 16)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF4CA8FF), Color(0xFF1F72C9)],
        ).createShader(const Rect.fromLTWH(-96, -62, 214, 120)),
    );

    // Cream grooved belly patch.
    final belly = Path()
      ..moveTo(-36, 48)
      ..quadraticBezierTo(28, 62, 106, 24)
      ..quadraticBezierTo(74, 10, 4, 22)
      ..close();
    canvas.drawPath(belly, Paint()..color = const Color(0xFFEAF7FF));

    // Cute side flipper.
    final flipper = Path()
      ..moveTo(16, 16)
      ..quadraticBezierTo(0, 62, -26, 60)
      ..quadraticBezierTo(-14, 32, 2, 16)
      ..close();
    canvas.drawPath(flipper, Paint()..color = const Color(0xFF1C62B0));

    // Bright happy eye, rosy cheek, and wide grin.
    canvas.drawCircle(
      const Offset(68, -6),
      7.5,
      Paint()..color = const Color(0xFF13284A),
    );
    canvas.drawCircle(
      const Offset(65.5, -8.5),
      2.6,
      Paint()..color = Colors.white,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(56, 8), width: 18, height: 10),
      Paint()..color = const Color(0xFFFF9EC4).withValues(alpha: 0.65),
    );
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(78, 12), width: 52, height: 24),
      0.1,
      math.pi * 0.72,
      false,
      Paint()
        ..color = const Color(0xFF13284A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  static void _paintDolphins(
    Canvas canvas,
    Size size,
    BoatState state,
    double waterlineY,
  ) {
    for (final d in state.dolphins) {
      if (d.progress < 0.0 || d.progress > 1.0) continue;
      final p = d.progress;
      final dx = (d.startNormX + d.direction * p * 0.34) * size.width;
      final dy = waterlineY + 12.0 - math.sin(p * math.pi) * (d.arcHeight * size.height);
      final pitch = math.cos(p * math.pi) * -0.68;

      canvas.save();
      canvas.translate(dx, dy);
      if (d.direction < 0) canvas.scale(-1.0, 1.0);
      canvas.rotate(pitch);

      // Sleek curved body.
      final body = Path()
        ..moveTo(-42, 4)
        ..quadraticBezierTo(-10, -24, 30, -8)
        ..quadraticBezierTo(44, -2, 46, 4)
        ..quadraticBezierTo(28, 10, 4, 10)
        ..quadraticBezierTo(-22, 12, -42, 4)
        ..close();
      canvas.drawPath(body, Paint()..color = const Color(0xFF47B8FF));

      // White underside.
      final belly = Path()
        ..moveTo(-24, 8)
        ..quadraticBezierTo(8, 14, 36, 4)
        ..quadraticBezierTo(8, 2, -24, 8)
        ..close();
      canvas.drawPath(belly, Paint()..color = const Color(0xFFEAFBFF));

      // Dorsal fin & tail fluke.
      final fin = Path()
        ..moveTo(-8, -10)
        ..quadraticBezierTo(-14, -28, 2, -16)
        ..close();
      canvas.drawPath(fin, Paint()..color = const Color(0xFF2B8EDB));

      final tail = Path()
        ..moveTo(-40, 4)
        ..lineTo(-56, -8)
        ..lineTo(-50, 4)
        ..lineTo(-58, 14)
        ..close();
      canvas.drawPath(tail, Paint()..color = const Color(0xFF2B8EDB));

      canvas.drawCircle(
        const Offset(26, -3),
        3.0,
        Paint()..color = const Color(0xFF102A43),
      );
      canvas.restore();
    }
  }

  static void _paintBackWaveBand(
    Canvas canvas,
    Size size,
    BoatState state,
    OceanMoodTheme theme,
    double waterlineY,
    double boost,
  ) {
    final backColor =
        Color.lerp(Color(theme.waterSurfaceArgb), Color(theme.waterDeepArgb), 0.36)!;
    final path = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width + 16.0; x += 16.0) {
      final y = waterlineY -
          8.0 +
          waveOffsetAt(
            x + 42.0,
            state.distance * 0.72,
            state.elapsedTime * 0.85,
            bigWaveBoost: boost * 0.65,
          );
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = backColor);
  }

  static void _paintBigSurfWave(
    Canvas canvas,
    Size size,
    BoatState state,
    double waterlineY,
    double boost,
  ) {
    final boatX = size.width * state.boatScreenXFrac;
    final peakHeight = 112.0 * boost;
    final waveHalfW = 195.0;

    final crestPath = Path()
      ..moveTo(boatX - waveHalfW, waterlineY + 34.0)
      ..quadraticBezierTo(
        boatX - waveHalfW * 0.45,
        waterlineY - peakHeight * 0.25,
        boatX - 24.0,
        waterlineY - peakHeight,
      )
      ..quadraticBezierTo(
        boatX + 44.0,
        waterlineY - peakHeight * 1.12,
        boatX + 86.0,
        waterlineY - peakHeight * 0.56,
      )
      ..quadraticBezierTo(
        boatX + 32.0,
        waterlineY - peakHeight * 0.68,
        boatX + 18.0,
        waterlineY + 34.0,
      )
      ..close();

    canvas.drawPath(
      crestPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF42F5E6), Color(0xFF149DC4)],
        ).createShader(
          Rect.fromLTWH(boatX - waveHalfW, waterlineY - peakHeight, waveHalfW * 2, peakHeight + 40),
        ),
    );

    // Frothy white curling surf lip.
    final curlPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.94)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10.0 * (0.4 + 0.6 * boost)
      ..strokeCap = StrokeCap.round;
    final curl = Path()
      ..moveTo(boatX - 28.0, waterlineY - peakHeight * 0.92)
      ..quadraticBezierTo(
        boatX + 40.0,
        waterlineY - peakHeight * 1.10,
        boatX + 78.0,
        waterlineY - peakHeight * 0.54,
      );
    canvas.drawPath(curl, curlPaint);

    // Chunky foam puffs along the crest.
    final puffPaint = Paint()..color = Colors.white.withValues(alpha: 0.88);
    for (int i = 0; i < 6; i++) {
      final t = i / 5.0;
      final px = boatX - 22.0 + t * 98.0;
      final py = waterlineY - peakHeight * (0.86 + math.sin(t * math.pi) * 0.18 - t * 0.28);
      canvas.drawCircle(Offset(px, py), (7.0 + (i % 2) * 4.0) * boost, puffPaint);
    }
  }

  static void _paintFrontWaterBody(
    Canvas canvas,
    Size size,
    BoatState state,
    OceanMoodTheme theme,
    double waterlineY,
    double boost,
  ) {
    final crestPath = Path();
    final fillPath = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width + 16.0; x += 16.0) {
      final y = waterlineY +
          waveOffsetAt(x, state.distance, state.elapsedTime, bigWaveBoost: boost);
      if (x == 0) {
        crestPath.moveTo(x, y);
      } else {
        crestPath.lineTo(x, y);
      }
      fillPath.lineTo(x, y);
    }
    fillPath
      ..lineTo(size.width, size.height)
      ..close();

    final waterRect = Rect.fromLTWH(0, waterlineY - 26.0, size.width, size.height - waterlineY + 26.0);
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(theme.waterSurfaceArgb).withValues(alpha: 0.84),
            Color(theme.waterDeepArgb).withValues(alpha: 0.97),
          ],
        ).createShader(waterRect),
    );

    // Subtle sunlit underwater caustic ribbons.
    final causticPaint = Paint()
      ..color = Colors.white.withValues(alpha: theme.isNight ? 0.08 : 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 6; i++) {
      final yBase = waterlineY + 34.0 + i * 28.0;
      if (yBase > size.height - 52.0) continue;
      final shift = (state.distance * (0.4 + i * 0.08)) % 180.0;
      for (double wx = -shift - 90.0; wx < size.width + 90.0; wx += 180.0) {
        final wave = math.sin(state.elapsedTime * 1.8 + i) * 6.0;
        final cPath = Path()
          ..moveTo(wx, yBase + wave)
          ..quadraticBezierTo(wx + 36.0, yBase - 8.0 + wave, wx + 72.0, yBase + wave);
        canvas.drawPath(cPath, causticPaint);
      }
    }

    // Crisp frothy white highlight along the animated wave crest.
    canvas.drawPath(
      crestPath,
      Paint()
        ..color = Color(theme.waveFoamArgb).withValues(alpha: 0.92)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  static void _paintSeafloorAndFlora(
    Canvas canvas,
    Size size,
    BoatState state,
    OceanMoodTheme theme,
    double waterlineY,
  ) {
    final floorY = size.height - 34.0;
    final sandPath = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width + 24.0; x += 24.0) {
      final wx = x + state.distance;
      final y = floorY + math.sin(wx * 0.011) * 9.0 + math.sin(wx * 0.023) * 4.0;
      sandPath.lineTo(x, y);
    }
    sandPath
      ..lineTo(size.width, size.height)
      ..close();

    final sandTop = theme.isNight
        ? const Color(0xFF28486B)
        : const Color(0xFFEBD08A);
    final sandBot = theme.isNight
        ? const Color(0xFF142740)
        : const Color(0xFFC29B56);
    canvas.drawPath(
      sandPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[sandTop, sandBot],
        ).createShader(Rect.fromLTWH(0, floorY - 14.0, size.width, 54.0)),
    );

    // Repeating kelp ribbons & colorful coral fans scrolling with distance.
    const spacing = 160.0;
    final offset = state.distance % spacing;
    final startIdx = (state.distance / spacing).floor() - 1;
    final count = (size.width / spacing).ceil() + 3;

    for (int i = 0; i < count; i++) {
      final idx = startIdx + i;
      final x = i * spacing - offset;
      final baseY = floorY + 8.0;
      if (idx.isEven) {
        _drawKelpCluster(canvas, Offset(x, baseY), state.elapsedTime, idx.toDouble());
      } else {
        _drawCoralFan(canvas, Offset(x, baseY), idx.abs() % 3);
      }
    }
  }

  static void _drawKelpCluster(
    Canvas canvas,
    Offset base,
    double elapsed,
    double seed,
  ) {
    final leafPaint = Paint()
      ..color = const Color(0xFF27B86A).withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.0
      ..strokeCap = StrokeCap.round;

    for (int k = 0; k < 2; k++) {
      final h = 44.0 + k * 20.0;
      final ox = (k - 0.5) * 14.0;
      final sway = math.sin(elapsed * 2.0 + seed + k * 1.4) * 12.0;
      final path = Path()
        ..moveTo(base.dx + ox, base.dy)
        ..cubicTo(
          base.dx + ox - sway * 0.7,
          base.dy - h * 0.35,
          base.dx + ox + sway * 0.8,
          base.dy - h * 0.72,
          base.dx + ox + sway * 0.5,
          base.dy - h,
        );
      canvas.drawPath(path, leafPaint);
    }
  }

  static void _drawCoralFan(Canvas canvas, Offset base, int variant) {
    const colors = <Color>[
      Color(0xFFFF758F),
      Color(0xFFFF9F4A),
      Color(0xFFB388FF),
    ];
    final paint = Paint()
      ..color = colors[variant]
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.5
      ..strokeCap = StrokeCap.round;

    final angles = <double>[-0.55, -0.18, 0.22, 0.58];
    for (final a in angles) {
      final len = 28.0 + (a.abs() < 0.3 ? 12.0 : 0.0);
      canvas.drawLine(
        base,
        Offset(base.dx + math.sin(a) * len, base.dy - math.cos(a) * len),
        paint,
      );
    }
  }

  static void _paintAmbientBubbles(
    Canvas canvas,
    Size size,
    BoatState state,
    double waterlineY,
  ) {
    final underwaterH = math.max(100.0, size.height - waterlineY - 30.0);
    for (int i = 0; i < 16; i++) {
      final bx = (((i * 97.0) - state.distance * 0.35) % (size.width + 40.0) +
              (size.width + 40.0)) %
          (size.width + 40.0) -
          20.0;
      final t = (state.elapsedTime * (0.14 + (i % 3) * 0.05) + i * 0.23) % 1.0;
      final by = size.height - 26.0 - t * underwaterH;
      final r = 3.2 + (i % 4) * 1.4;
      canvas.drawCircle(
        Offset(bx + math.sin(state.elapsedTime * 2.2 + i) * 6.0, by),
        r,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.24)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
  }

  static void _paintBioluminescence(
    Canvas canvas,
    Size size,
    BoatState state,
    double waterlineY,
  ) {
    final underwaterH = math.max(100.0, size.height - waterlineY - 40.0);
    for (int i = 0; i < 24; i++) {
      final rawX = (i * 83.0 - state.distance * 0.55) % (size.width + 60.0);
      final x = (rawX < -30.0 ? rawX + size.width + 60.0 : rawX) +
          math.sin(state.elapsedTime * 1.6 + i * 1.2) * 12.0;
      final y = waterlineY +
          28.0 +
          ((i * 47.0) % underwaterH) +
          math.cos(state.elapsedTime * 2.0 + i) * 10.0;
      final glow = 0.35 + 0.65 * math.sin(state.elapsedTime * 3.8 + i * 1.7).abs();
      final color = i.isEven ? const Color(0xFF4CFFD8) : const Color(0xFF56D8FF);

      canvas.drawCircle(
        Offset(x, y),
        10.0,
        Paint()
          ..color = color.withValues(alpha: 0.24 * glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
      canvas.drawCircle(
        Offset(x, y),
        2.8,
        Paint()..color = const Color(0xFFD9FFF8).withValues(alpha: 0.85 * glow),
      );
    }
  }

  static void _paintSeaCreatures(
    Canvas canvas,
    Size size,
    BoatState state,
    double waterlineY,
  ) {
    for (final c in state.creatures) {
      final sx = worldToScreenX(
        c.worldX,
        state.distance,
        size.width,
        state.boatScreenXFrac,
      );
      if (sx < -80.0 || sx > size.width + 80.0) continue;
      final sy = underwaterYFor(c.depthFrac, waterlineY, size.height) +
          math.sin(c.phase) * 7.0;

      canvas.save();
      canvas.translate(sx, sy);

      // Joyful sparkle ring & spin when tapped!
      if (c.spinTimer > 0.0) {
        final alpha = (c.spinTimer / 1.2).clamp(0.0, 1.0);
        canvas.drawCircle(
          Offset.zero,
          30.0 * c.size + (1.0 - alpha) * 14.0,
          Paint()
            ..color = const Color(0xFFFFE561).withValues(alpha: alpha * 0.72)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5,
        );
        canvas.rotate((1.2 - c.spinTimer) * math.pi * 4.0);
      }

      if (!c.movingRight) canvas.scale(-1.0, 1.0);
      canvas.scale(c.size);

      switch (c.kind) {
        case SeaCreatureKind.clownfish:
          _drawClownfish(canvas, c.phase);
        case SeaCreatureKind.turtle:
          _drawTurtle(canvas, c.phase);
        case SeaCreatureKind.octopus:
          _drawOctopus(canvas, c.phase);
        case SeaCreatureKind.pufferfish:
          _drawPufferfish(canvas, c.phase);
        case SeaCreatureKind.jellyfish:
          _drawJellyfish(canvas, c.phase);
        case SeaCreatureKind.seahorse:
          _drawSeahorse(canvas, c.phase);
      }

      canvas.restore();
    }
  }

  static void _drawClownfish(Canvas canvas, double phase) {
    final wag = math.sin(phase * 2.2) * 4.0;
    final tail = Path()
      ..moveTo(-14, 0)
      ..lineTo(-27, -11 + wag)
      ..lineTo(-27, 11 + wag)
      ..close();
    canvas.drawPath(tail, Paint()..color = const Color(0xFFFF6D24));

    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 34, height: 22),
      Paint()..color = const Color(0xFFFF7A26),
    );
    // White clownfish stripes.
    final stripe = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-4, -10.5, 7, 21),
        const Radius.circular(3.5),
      ),
      stripe,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-13, -7.5, 4.5, 15),
        const Radius.circular(2.2),
      ),
      stripe,
    );
    canvas.drawCircle(const Offset(10, -3), 3.0, Paint()..color = const Color(0xFF1A202C));
    canvas.drawCircle(const Offset(11, -4), 1.0, Paint()..color = Colors.white);
  }

  static void _drawTurtle(Canvas canvas, double phase) {
    final flap = math.sin(phase * 1.6) * 0.25;
    final flipperPaint = Paint()..color = const Color(0xFF66D17A);

    canvas.save();
    canvas.translate(4, 10);
    canvas.rotate(flap);
    canvas.drawOval(const Rect.fromLTWH(-6, -4, 16, 8), flipperPaint);
    canvas.restore();

    canvas.save();
    canvas.translate(-14, 8);
    canvas.rotate(-flap);
    canvas.drawOval(const Rect.fromLTWH(-6, -4, 13, 7), flipperPaint);
    canvas.restore();

    // Head.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(22, -2), width: 15, height: 12),
      flipperPaint,
    );
    canvas.drawCircle(const Offset(25, -4), 2.3, Paint()..color = const Color(0xFF1B3A24));

    // Rounded shell dome.
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(-2, 4), width: 38, height: 30),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFF28965A),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-2, -3), width: 16, height: 10),
      Paint()..color = const Color(0xFF42C477),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-21, 2, 38, 6),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFFD166),
    );
  }

  static void _drawOctopus(Canvas canvas, double phase) {
    final bodyPaint = Paint()..color = const Color(0xFFA76BFF);
    // 6 curving tentacles.
    for (int i = 0; i < 6; i++) {
      final bx = -13.0 + i * 5.2;
      final sway = math.sin(phase * 1.9 + i * 0.9) * 4.5;
      final tent = Path()
        ..moveTo(bx, 4)
        ..quadraticBezierTo(bx + sway, 14, bx - sway * 0.5, 22);
      canvas.drawPath(
        tent,
        Paint()
          ..color = const Color(0xFF9354F5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.6
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.drawCircle(const Offset(0, -4), 16.0, bodyPaint);
    canvas.drawCircle(const Offset(-5, -6), 2.6, Paint()..color = const Color(0xFF23183A));
    canvas.drawCircle(const Offset(5, -6), 2.6, Paint()..color = const Color(0xFF23183A));
    canvas.drawCircle(const Offset(-4.2, -6.9), 0.9, Paint()..color = Colors.white);
    canvas.drawCircle(const Offset(5.8, -6.9), 0.9, Paint()..color = Colors.white);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-9, -1), width: 5.5, height: 3.5),
      Paint()..color = const Color(0xFFFF9DE2).withValues(alpha: 0.72),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(9, -1), width: 5.5, height: 3.5),
      Paint()..color = const Color(0xFFFF9DE2).withValues(alpha: 0.72),
    );
  }

  static void _drawPufferfish(Canvas canvas, double phase) {
    final puff = 1.0 + math.sin(phase * 1.4) * 0.08;
    canvas.save();
    canvas.scale(puff);

    // Cute soft spikes around the perimeter.
    final spikePaint = Paint()..color = const Color(0xFFE5A424);
    for (int i = 0; i < 8; i++) {
      final a = i * (math.pi * 2.0 / 8.0);
      canvas.drawCircle(Offset(math.cos(a) * 16.0, math.sin(a) * 15.0), 3.4, spikePaint);
    }

    final tail = Path()
      ..moveTo(-14, 0)
      ..lineTo(-24, -7)
      ..lineTo(-24, 7)
      ..close();
    canvas.drawPath(tail, Paint()..color = const Color(0xFFFFBE3D));

    canvas.drawCircle(Offset.zero, 15.5, Paint()..color = const Color(0xFFFFDC4A));
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, 3), width: 26, height: 22),
      0.1,
      math.pi - 0.2,
      true,
      Paint()..color = const Color(0xFFFFF8CC),
    );
    canvas.drawCircle(const Offset(7, -3), 2.8, Paint()..color = const Color(0xFF332914));
    canvas.drawCircle(const Offset(13, 2), 2.6, Paint()..color = const Color(0xFFFF8F66));
    canvas.restore();
  }

  static void _drawJellyfish(Canvas canvas, double phase) {
    final tentPaint = Paint()
      ..color = const Color(0xFFFF9EE2).withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 5; i++) {
      final bx = -10.0 + i * 5.0;
      final sway = math.sin(phase * 1.8 + i * 0.8) * 4.5;
      final p = Path()
        ..moveTo(bx, 2)
        ..quadraticBezierTo(bx + sway, 13, bx - sway * 0.6, 24);
      canvas.drawPath(p, tentPaint);
    }

    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, 2), width: 30, height: 28),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFFFF7BD8).withValues(alpha: 0.88),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-5, -5), width: 9, height: 5),
      Paint()..color = Colors.white.withValues(alpha: 0.65),
    );
  }

  static void _drawSeahorse(Canvas canvas, double phase) {
    final bob = math.sin(phase * 2.0) * 2.0;
    final bodyPaint = Paint()
      ..color = const Color(0xFFFF964F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.0
      ..strokeCap = StrokeCap.round;

    final sCurve = Path()
      ..moveTo(4, -14 + bob)
      ..cubicTo(10, -4 + bob, -6, 4 + bob, 2, 16 + bob)
      ..quadraticBezierTo(5, 24 + bob, -4, 22 + bob);
    canvas.drawPath(sCurve, bodyPaint);

    // Cute head & snout.
    canvas.drawCircle(Offset(4, -15 + bob), 7.5, Paint()..color = const Color(0xFFFF964F));
    canvas.drawLine(
      Offset(9, -15 + bob),
      Offset(17, -14 + bob),
      Paint()
        ..color = const Color(0xFFFF964F)
        ..strokeWidth = 4.6
        ..strokeCap = StrokeCap.round,
    );
    // Tiny fluttering back fin.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(-8, -2 + bob), width: 9, height: 11),
      Paint()..color = const Color(0xFFFFD54F),
    );
    canvas.drawCircle(Offset(7, -17 + bob), 2.2, Paint()..color = const Color(0xFF2B1D0E));
  }

  static void _paintTreasures(
    Canvas canvas,
    Size size,
    BoatState state,
    double waterlineY,
  ) {
    for (final t in state.treasures) {
      if (t.collected) continue;
      final sx = worldToScreenX(
        t.worldX,
        state.distance,
        size.width,
        state.boatScreenXFrac,
      );
      if (sx < -70.0 || sx > size.width + 70.0) continue;
      final sy = underwaterYFor(t.depthFrac, waterlineY, size.height) +
          math.sin(t.bobPhase) * 6.0;
      _drawTreasureItem(canvas, Offset(sx, sy), t.kind, t.shimmerPhase);
    }
  }

  /// Draws a compact miniature treasure illustration without the pulsing glow
  /// halo (used by the HUD Treasure Map checklist pill).
  static void paintTreasureIcon(
    Canvas canvas,
    Offset center,
    TreasureKind kind, {
    double scale = 1.0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    _drawTreasureArt(canvas, kind);
    canvas.restore();
  }

  static void _drawTreasureItem(
    Canvas canvas,
    Offset center,
    TreasureKind kind,
    double shimmerPhase,
  ) {
    final pulse = 0.72 + 0.28 * math.sin(shimmerPhase);

    // Pulsing golden treasure halo so toddlers spot collectibles easily.
    canvas.drawCircle(
      center,
      26.0 * (0.9 + 0.14 * pulse),
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF494).withValues(alpha: 0.56 * pulse),
            const Color(0xFFFFC107).withValues(alpha: 0.16 * pulse),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: 30.0)),
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    _drawTreasureArt(canvas, kind);
    canvas.restore();
  }

  static void _drawTreasureArt(Canvas canvas, TreasureKind kind) {
    switch (kind) {
      case TreasureKind.chest:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-18, -5, 36, 20),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFF9C5B2C),
        );
        canvas.drawArc(
          const Rect.fromLTWH(-18, -16, 36, 22),
          math.pi,
          math.pi,
          true,
          Paint()..color = const Color(0xFFB56E38),
        );
        final gold = Paint()..color = const Color(0xFFFFD54F);
        canvas.drawRect(const Rect.fromLTWH(-18, -6, 36, 4), gold);
        canvas.drawRect(const Rect.fromLTWH(-12, -13, 4, 28), gold);
        canvas.drawRect(const Rect.fromLTWH(8, -13, 4, 28), gold);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-5, -7, 10, 9),
            const Radius.circular(2),
          ),
          Paint()..color = const Color(0xFFFFF176),
        );
      case TreasureKind.pearlClam:
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(0, 6), width: 36, height: 24),
          0,
          math.pi,
          true,
          Paint()..color = const Color(0xFFFF85C0),
        );
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(0, -1), width: 34, height: 24),
          math.pi,
          math.pi,
          true,
          Paint()..color = const Color(0xFFFFB3D9),
        );
        canvas.drawCircle(
          const Offset(0, 1),
          9.5,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.3, -0.35),
              colors: <Color>[Colors.white, Color(0xFFE0ECFF)],
            ).createShader(Rect.fromCircle(center: const Offset(0, 1), radius: 9.5)),
        );
      case TreasureKind.goldenStarfish:
        _drawStar(
          canvas,
          outerR: 20.0,
          innerR: 9.5,
          paint: Paint()..color = const Color(0xFFFFC936),
        );
        canvas.drawCircle(const Offset(-4, -2), 2.0, Paint()..color = const Color(0xFF7A4700));
        canvas.drawCircle(const Offset(4, -2), 2.0, Paint()..color = const Color(0xFF7A4700));
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(0, 2), width: 10, height: 7),
          0.15,
          math.pi - 0.3,
          false,
          Paint()
            ..color = const Color(0xFF7A4700)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
      case TreasureKind.rainbowShell:
        const bands = <Color>[
          Color(0xFFFF6E91),
          Color(0xFFFFC93C),
          Color(0xFF6BE585),
          Color(0xFF56CCF2),
          Color(0xFFB388FF),
        ];
        for (int i = 0; i < bands.length; i++) {
          final w = 36.0 - i * 5.8;
          final h = 28.0 - i * 4.4;
          canvas.drawArc(
            Rect.fromCenter(center: Offset(0, 10.0 - i * 1.0), width: w, height: h),
            math.pi,
            math.pi,
            true,
            Paint()..color = bands[i],
          );
        }
      case TreasureKind.rubberDucky:
        _drawRubberDucky(canvas, scale: 0.96, goldenGlow: true);
    }
  }

  static void _paintSonarAimBeam(
    Canvas canvas,
    Size size,
    BoatState state,
    double waterlineY,
    double boost,
  ) {
    final boatX = size.width * state.boatScreenXFrac;
    final boatWaveY =
        waveOffsetAt(boatX, state.distance, state.elapsedTime, bigWaveBoost: boost);
    final startY = waterlineY + boatWaveY + 20.0 - state.boatSurfOffset;
    final endY = math.max(startY + 40.0, size.height - 28.0);
    final aligned = state.treasureAlignedBelow;
    final alpha = aligned ? 0.55 : 0.16;

    if (aligned) {
      final beamRect = Rect.fromLTRB(boatX - 24.0, startY, boatX + 24.0, endY);
      canvas.drawRect(
        beamRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              const Color(0xFFFFE066).withValues(alpha: 0.18),
              const Color(0xFFFFE066).withValues(alpha: 0.04),
            ],
          ).createShader(beamRect),
      );
    }

    final dotPaint = Paint()..color = const Color(0xFFFFE066).withValues(alpha: alpha);
    final dotRadius = aligned ? 4.0 : 2.8;
    for (double y = startY + 8.0; y < endY; y += 16.0) {
      canvas.drawCircle(Offset(boatX, y), dotRadius, dotPaint);
    }

    if (aligned) {
      final pulse = 0.5 + 0.5 * math.sin(state.elapsedTime * 7.0);
      UnderwaterTreasure? nearest;
      double bestDist = double.infinity;
      for (final t in state.treasures) {
        if (t.collected) continue;
        final d = (t.worldX - state.distance).abs();
        if (d <= 130.0 && d < bestDist) {
          bestDist = d;
          nearest = t;
        }
      }

      final ringCenter = nearest != null
          ? Offset(
              worldToScreenX(
                nearest.worldX,
                state.distance,
                size.width,
                state.boatScreenXFrac,
              ),
              underwaterYFor(nearest.depthFrac, waterlineY, size.height) +
                  math.sin(nearest.bobPhase) * 6.0,
            )
          : Offset(boatX, waterlineY + (endY - waterlineY) * 0.48);

      canvas.drawCircle(
        ringCenter,
        28.0 + pulse * 10.0,
        Paint()
          ..color = const Color(0xFFFFDE59).withValues(alpha: 0.55 - pulse * 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5,
      );
      canvas.drawCircle(
        ringCenter,
        22.0 + pulse * 4.0,
        Paint()
          ..color = const Color(0xFFFFF59D).withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
    }
  }

  static void _paintTreasureScoop(
    Canvas canvas,
    Size size,
    BoatState state,
    double waterlineY,
    double boost,
  ) {
    final scoop = state.scoopLine;
    final boatX = size.width * state.boatScreenXFrac;
    final boatWaveY =
        waveOffsetAt(boatX, state.distance, state.elapsedTime, bigWaveBoost: boost);
    final boatY = waterlineY + boatWaveY - state.boatSurfOffset;
    final anchor = Offset(boatX, boatY + 20.0);

    final targetY = underwaterYFor(scoop.targetDepthFrac, waterlineY, size.height);
    final clawY = anchor.dy + (targetY - anchor.dy) * scoop.depthProgress;
    final clawPos = Offset(boatX + math.sin(scoop.progress * math.pi * 4.0) * 6.0, clawY);

    // Taut golden rope from boat hull down to bubble-claw.
    canvas.drawLine(
      anchor,
      clawPos,
      Paint()
        ..color = const Color(0xFFFFD54F)
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round,
    );

    // Friendly golden bubble-claw / net at the tip.
    final clawOpen = scoop.hasGrabbed ? 0.18 : 0.62;
    final clawPaint = Paint()
      ..color = const Color(0xFFFFCA28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCenter(center: clawPos.translate(-10, 6), width: 24, height: 26),
      math.pi * 0.5 + clawOpen,
      math.pi * 0.72,
      false,
      clawPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(center: clawPos.translate(10, 6), width: 24, height: 26),
      -math.pi * 0.22 - clawOpen,
      math.pi * 0.72,
      false,
      clawPaint,
    );
    canvas.drawCircle(
      clawPos,
      6.5,
      Paint()..color = const Color(0xFFFFF176),
    );

    // Caught treasure or silly catch cradled safely inside a shimmering bubble on ascent!
    if (scoop.hasGrabbed &&
        (scoop.caughtKind != null || scoop.caughtSilly != null)) {
      final heldPos = clawPos.translate(0, 14.0);
      final isSilly = scoop.caughtSilly != null;
      canvas.drawCircle(
        heldPos,
        24.0,
        Paint()
          ..color = (isSilly
                  ? const Color(0xFFFFD8A8)
                  : const Color(0xFFB3F4FF))
              .withValues(alpha: 0.35),
      );
      canvas.drawCircle(
        heldPos,
        24.0,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
      if (scoop.caughtKind != null) {
        _drawTreasureItem(canvas, heldPos, scoop.caughtKind!, state.elapsedTime * 5.0);
      } else {
        _drawSillyCatchItem(canvas, heldPos, scoop.caughtSilly!, state.elapsedTime);
      }
    }
  }

  static void _drawSillyCatchItem(
    Canvas canvas,
    Offset center,
    SillyCatchKind kind,
    double elapsed,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    switch (kind) {
      case SillyCatchKind.rubberBoot:
        // Cute green cartoon rain boot with yellow sole/cuff and dripping drops.
        final bootPath = Path()
          ..moveTo(-11, -15)
          ..lineTo(3, -15)
          ..lineTo(3, 1)
          ..quadraticBezierTo(15, 1, 17, 10)
          ..quadraticBezierTo(17, 14, 12, 14)
          ..lineTo(-10, 14)
          ..quadraticBezierTo(-13, 14, -13, 10)
          ..close();
        canvas.drawPath(bootPath, Paint()..color = const Color(0xFF34C759));
        // Yellow cuff trim and sole.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-12, -16, 16, 5.5),
            const Radius.circular(2.5),
          ),
          Paint()..color = const Color(0xFFFFDC3C),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-13, 11, 30, 5),
            const Radius.circular(2.5),
          ),
          Paint()..color = const Color(0xFFFFDC3C),
        );
        // Gloss highlight along ankle.
        canvas.drawLine(
          const Offset(-7, -8),
          const Offset(-7, 5),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.48)
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round,
        );
        // Dripping animated water droplets.
        final drip = (elapsed * 18.0) % 7.0;
        final dropPaint = Paint()..color = const Color(0xFF7CE8FF);
        canvas.drawCircle(Offset(-6, 18 + drip * 0.6), 2.3, dropPaint);
        canvas.drawCircle(Offset(5, 19 + (7.0 - drip) * 0.5), 2.0, dropPaint);
        canvas.drawCircle(const Offset(13, 18), 1.8, dropPaint);
      case SillyCatchKind.gigglingCrab:
        final wave = math.sin(elapsed * 9.0) * 0.25;
        final legPaint = Paint()
          ..color = const Color(0xFFE53935)
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round;
        // 6 cute little side legs.
        for (int i = 0; i < 3; i++) {
          final dy = -1.0 + i * 5.0;
          canvas.drawLine(Offset(-11, dy), Offset(-19, dy + 4.0), legPaint);
          canvas.drawLine(Offset(11, dy), Offset(19, dy + 4.0), legPaint);
        }
        // Waving raised pincer claws!
        for (final side in <double>[-1.0, 1.0]) {
          canvas.save();
          canvas.translate(side * 12, -5);
          canvas.rotate(side * (-0.35 + wave));
          canvas.drawLine(Offset.zero, Offset(side * 4, -8), legPaint);
          canvas.drawCircle(
            Offset(side * 5, -12),
            6.5,
            Paint()..color = const Color(0xFFFF5252),
          );
          canvas.drawArc(
            Rect.fromCenter(center: Offset(side * 5, -15), width: 9, height: 9),
            -math.pi * 0.8,
            math.pi * 0.7,
            true,
            Paint()..color = const Color(0xFFB71C1C),
          );
          canvas.restore();
        }
        // Smiling red body.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 3), width: 28, height: 19),
          Paint()..color = const Color(0xFFFF5252),
        );
        // Cute eye stalks.
        canvas.drawLine(const Offset(-5, -5), const Offset(-6, -11), legPaint);
        canvas.drawLine(const Offset(5, -5), const Offset(6, -11), legPaint);
        canvas.drawCircle(const Offset(-6, -12), 3.6, Paint()..color = Colors.white);
        canvas.drawCircle(const Offset(6, -12), 3.6, Paint()..color = Colors.white);
        canvas.drawCircle(const Offset(-6, -12), 1.8, Paint()..color = const Color(0xFF212121));
        canvas.drawCircle(const Offset(6, -12), 1.8, Paint()..color = const Color(0xFF212121));
        // Rosy cheeks and big giggle grin.
        canvas.drawCircle(
          const Offset(-7, 4),
          2.6,
          Paint()..color = const Color(0xFFFFB3D9).withValues(alpha: 0.75),
        );
        canvas.drawCircle(
          const Offset(7, 4),
          2.6,
          Paint()..color = const Color(0xFFFFB3D9).withValues(alpha: 0.75),
        );
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(0, 4), width: 12, height: 8),
          0.1,
          math.pi - 0.2,
          false,
          Paint()
            ..color = const Color(0xFF4A0E0E)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round,
        );
      case SillyCatchKind.tinCan:
        canvas.rotate(-0.18 + math.sin(elapsed * 4.5) * 0.08);
        // Popped-open retro lid tilted behind rim.
        canvas.save();
        canvas.translate(0, -12);
        canvas.rotate(-0.35);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(2, -4), width: 22, height: 8),
          Paint()..color = const Color(0xFFE0E7EC),
        );
        canvas.restore();
        // Metallic cylinder body.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-12, -12, 24, 27),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFFB0BEC5),
        );
        // Striped playful retro label band.
        canvas.drawRect(
          const Rect.fromLTWH(-12, -5, 24, 14),
          Paint()..color = const Color(0xFFFF7043),
        );
        canvas.drawRect(
          const Rect.fromLTWH(-12, 0, 24, 4.5),
          Paint()..color = const Color(0xFFFFE066),
        );
        canvas.drawCircle(
          const Offset(0, 2),
          3.4,
          Paint()..color = const Color(0xFF29B6F6),
        );
        // Top and bottom metallic rims + shine stripe.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, -11), width: 24, height: 7),
          Paint()..color = const Color(0xFF546E7A),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, -11), width: 24, height: 7),
          Paint()
            ..color = const Color(0xFFECEFF1)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-8, -10, 4, 22),
            const Radius.circular(2),
          ),
          Paint()..color = Colors.white.withValues(alpha: 0.36),
        );
    }
    canvas.restore();
  }

  static void _paintSurfaceToys(
    Canvas canvas,
    Size size,
    BoatState state,
    double waterlineY,
    double boost,
  ) {
    for (final toy in state.surfaceToys) {
      final sx = worldToScreenX(
        toy.worldX,
        state.distance,
        size.width,
        state.boatScreenXFrac,
      );
      if (sx < -60.0 || sx > size.width + 60.0) continue;

      final waveY =
          waveOffsetAt(sx, state.distance, state.elapsedTime, bigWaveBoost: boost);
      final sy = waterlineY + waveY - toy.bounceOffset - 6.0;
      final rock = math.sin(toy.spinPhase) * 0.14;

      canvas.save();
      canvas.translate(sx, sy);
      canvas.rotate(rock);

      switch (toy.kind) {
        case SurfaceToyKind.rubberDucky:
          _drawRubberDucky(canvas, scale: 0.92, goldenGlow: false);
        case SurfaceToyKind.beachBall:
          _drawBeachBall(canvas, toy.spinPhase);
        case SurfaceToyKind.friendlyBuoy:
          _drawFriendlyBuoy(canvas, state.elapsedTime);
      }

      canvas.restore();
    }
  }

  static void _drawRubberDucky(
    Canvas canvas, {
    required double scale,
    required bool goldenGlow,
  }) {
    canvas.save();
    canvas.scale(scale);
    // Body.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-2, 4), width: 32, height: 20),
      Paint()..color = goldenGlow ? const Color(0xFFFFEA52) : const Color(0xFFFFDC3C),
    );
    // Little upturned tail.
    final tail = Path()
      ..moveTo(-14, 0)
      ..lineTo(-22, -6)
      ..lineTo(-14, 8)
      ..close();
    canvas.drawPath(tail, Paint()..color = const Color(0xFFFFDC3C));
    // Wing curve.
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(-2, 5), width: 16, height: 11),
      0.1,
      math.pi - 0.2,
      false,
      Paint()
        ..color = const Color(0xFFFFB72B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
    // Head + beak + smiling eye.
    canvas.drawCircle(const Offset(10, -8), 10.5, Paint()..color = const Color(0xFFFFE54F));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(20, -6), width: 11, height: 6.5),
      Paint()..color = const Color(0xFFFF7A26),
    );
    canvas.drawCircle(const Offset(12, -10), 2.3, Paint()..color = const Color(0xFF231F20));
    canvas.restore();
  }

  static void _drawBeachBall(Canvas canvas, double spinPhase) {
    canvas.save();
    canvas.rotate(spinPhase * 0.6);
    const r = 16.0;
    const colors = <Color>[
      Color(0xFFFF595E),
      Colors.white,
      Color(0xFF1982C4),
      Colors.white,
      Color(0xFFFFCA3A),
      Colors.white,
    ];
    for (int i = 0; i < 6; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: r),
        i * (math.pi / 3.0),
        math.pi / 3.0,
        true,
        Paint()..color = colors[i],
      );
    }
    canvas.drawCircle(Offset.zero, 4.2, Paint()..color = Colors.white);
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.restore();
  }

  static void _drawFriendlyBuoy(Canvas canvas, double elapsed) {
    // Striped red & white floating bobber buoy.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 6), width: 32, height: 14),
      Paint()..color = const Color(0xFFE6483B),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-12, -12, 24, 18),
        const Radius.circular(6),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(
      const Rect.fromLTWH(-12, -6, 24, 6),
      Paint()..color = const Color(0xFFE6483B),
    );
    // Tiny top blinking lantern dot.
    final blink = 0.5 + 0.5 * math.sin(elapsed * 5.0);
    canvas.drawLine(
      const Offset(0, -12),
      const Offset(0, -22),
      Paint()
        ..color = const Color(0xFF2F3E5C)
        ..strokeWidth = 3.0,
    );
    canvas.drawCircle(
      const Offset(0, -23),
      4.5,
      Paint()..color = Color.lerp(const Color(0xFFFFD54F), Colors.white, blink)!,
    );
  }

  static void _paintWaterDroplets(Canvas canvas, Size size, BoatState state) {
    for (final d in state.waterDroplets) {
      final t = (d.age / d.maxAge).clamp(0.0, 1.0);
      final pt = Offset(d.normX * size.width, d.normY * size.height);
      final r = d.radius * (1.0 - t * 0.35);
      canvas.drawCircle(
        pt,
        r,
        Paint()..color = Color(d.colorArgb).withValues(alpha: (1.0 - t * 0.7).clamp(0.0, 1.0)),
      );
      canvas.drawCircle(
        pt.translate(-r * 0.28, -r * 0.28),
        r * 0.34,
        Paint()..color = Colors.white.withValues(alpha: 0.75 * (1.0 - t)),
      );
    }
  }

  static void _paintPopParticles(Canvas canvas, Size size, BoatState state) {
    for (final p in state.popParticles) {
      final t = (p.age / p.maxAge).clamp(0.0, 1.0);
      final alpha = (1.0 - t).clamp(0.0, 1.0);
      final pt = Offset(p.normX * size.width, p.normY * size.height);
      final paint = Paint()..color = Color(p.colorArgb).withValues(alpha: alpha);

      canvas.save();
      canvas.translate(pt.dx, pt.dy);
      if (p.isStar) {
        _drawStar(
          canvas,
          outerR: p.size * (1.0 - t * 0.25),
          innerR: p.size * 0.45 * (1.0 - t * 0.25),
          paint: paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, p.size * 0.65 * (1.0 - t * 0.25), paint);
      }
      canvas.restore();
    }
  }

  static void _paintMoodFlash(Canvas canvas, Size size, BoatState state) {
    final alpha = ((state.moodFlashTimer / 0.55).clamp(0.0, 1.0)) * 0.36;
    final theme = OceanMoodTheme.of(state.mood);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Color(theme.badgeColorArgb).withValues(alpha: alpha),
    );
  }

  static void _drawCuteFace(
    Canvas canvas,
    Offset center,
    double radius, {
    required Color inkColor,
    required Color cheekColor,
  }) {
    final ink = Paint()..color = inkColor;
    canvas.drawCircle(center.translate(-radius * 0.28, -radius * 0.12), radius * 0.11, ink);
    canvas.drawCircle(center.translate(radius * 0.28, -radius * 0.12), radius * 0.11, ink);
    canvas.drawCircle(center.translate(-radius * 0.32, -radius * 0.16), radius * 0.04, Paint()..color = Colors.white);
    canvas.drawCircle(center.translate(radius * 0.24, -radius * 0.16), radius * 0.04, Paint()..color = Colors.white);

    final cheek = Paint()..color = cheekColor;
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(-radius * 0.46, radius * 0.12),
        width: radius * 0.28,
        height: radius * 0.16,
      ),
      cheek,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(radius * 0.46, radius * 0.12),
        width: radius * 0.28,
        height: radius * 0.16,
      ),
      cheek,
    );

    canvas.drawArc(
      Rect.fromCenter(
        center: center.translate(0, radius * 0.06),
        width: radius * 0.50,
        height: radius * 0.36,
      ),
      0.18,
      math.pi - 0.36,
      false,
      Paint()
        ..color = inkColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = (radius * 0.09).clamp(1.6, 4.5)
        ..strokeCap = StrokeCap.round,
    );
  }

  static void _drawStar(
    Canvas canvas, {
    required double outerR,
    required double innerR,
    required Paint paint,
  }) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final r = i.isEven ? outerR : innerR;
      final a = -math.pi / 2.0 + i * (math.pi / 5.0);
      final pt = Offset(math.cos(a) * r, math.sin(a) * r);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  static void _drawHeart(
    Canvas canvas,
    Offset center,
    double size,
    Paint paint,
  ) {
    final path = Path()
      ..moveTo(center.dx, center.dy + size * 0.42)
      ..cubicTo(
        center.dx - size * 0.9,
        center.dy - size * 0.18,
        center.dx - size * 0.45,
        center.dy - size * 0.78,
        center.dx,
        center.dy - size * 0.28,
      )
      ..cubicTo(
        center.dx + size * 0.45,
        center.dy - size * 0.78,
        center.dx + size * 0.9,
        center.dy - size * 0.18,
        center.dx,
        center.dy + size * 0.42,
      )
      ..close();
    canvas.drawPath(path, paint);
  }
}
