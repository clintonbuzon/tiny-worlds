import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/plane_world.dart';

/// Paints the rich storybook sky world for Sky Pilots:
/// multi-mood sky gradients, smiling sun/crescent moon, rainbow storm,
/// shimmering northern lights aurora, parallax patchwork hills, twinkling
/// night valley lights, 5 distinct storybook delivery landmarks with golden
/// mission beacons, dotted drop-aim guide arc, puffy interactive clouds,
/// striped hot-air balloons, 3D split Golden Sky Hoops (back & front halves),
/// falling parachute gift parcels & giggling silly balloons, celebration
/// confetti/stars, Rainbow Airshow Banner, and crisp miniature landmark icons.
class SkySceneryPainter {
  SkySceneryPainter._();

  /// Horizontal screen fraction where the airplane cruises (matches `PlaneSimEngine`).
  static const double planeScreenXFraction = 0.32;

  /// Vertical screen fraction for the valley ground line (matches `PlaneSimEngine`).
  static const double groundYFraction = 0.78;

  /// Converts a world X coordinate into screen X so `distance` equals the plane's world X.
  static double worldToScreenX(double worldX, double distance, double width) {
    return (worldX - distance) + width * planeScreenXFraction;
  }

  /// Vertical bob offset in pixels for a hot-air balloon (matches `PlaneSimEngine`).
  static double balloonBobOffset(double bobPhase) => math.sin(bobPhase) * 9.0;

  /// Horizontal sway offset in pixels for a parachute/balloon parcel (matches `PlaneSimEngine`).
  static double parcelSwayOffset(double swayPhase) => math.sin(swayPhase) * 10.0;

  /// Paints sky, mood celestial features, parallax rolling valleys & patchwork
  /// hills, scrolling delivery landmark houses, drop-aim guide arc, clouds,
  /// hot-air balloons, and the back half of each Golden Sky Hoop.
  static void paintBackground(Canvas canvas, Size size, PlaneState state) {
    final theme = SkyMoodTheme.of(state.mood);
    final groundY = size.height * groundYFraction;

    _paintSky(canvas, size, theme);
    _paintMoodSkyDetails(canvas, size, state, theme, groundY);
    _paintRollingValleysAndHills(canvas, size, state, theme, groundY);
    _paintHouses(canvas, size, state, groundY);
    _paintDropAimGuideArc(canvas, size, state, groundY);
    _paintClouds(canvas, size, state, theme);
    _paintBalloons(canvas, size, state);
    _paintHoopsHalf(canvas, size, state, frontHalf: false);
  }

  /// Paints the front half of each Golden Sky Hoop (so the airplane threads
  /// cleanly inside the ring), falling parachute gift parcels & giggling silly
  /// balloons, celebration pop stars/confetti, Rainbow Airshow Banner, and
  /// gentle mood-switch sparkle wash.
  static void paintForeground(Canvas canvas, Size size, PlaneState state) {
    _paintHoopsHalf(canvas, size, state, frontHalf: true);
    _paintParcels(canvas, size, state);
    _paintPopParticles(canvas, size, state);

    if (state.flightCompleted) {
      _paintRainbowAirshowBanner(canvas, size, state.elapsedTime);
    }

    if (state.moodFlashTimer > 0.0) {
      _paintMoodFlash(canvas, size, state);
    }
  }

  /// Paints a crisp miniature icon for [kind] fitted cleanly inside [size]
  /// (reused by the HUD 3-delivery checklist pill).
  static void paintHouseIcon(Canvas canvas, Size size, DropTargetKind kind) {
    if (size.width <= 0 || size.height <= 0) return;

    canvas.save();
    final scale = (math.min(size.width, size.height) / 76.0).clamp(0.18, 2.5);
    canvas.translate(size.width * 0.5, size.height * 0.88);
    canvas.scale(scale);
    _drawLandmarkBuilding(
      canvas,
      kind,
      elapsedTime: 0.0,
      headlightAmount: 0.0,
      isIcon: true,
    );
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // Sky & Mood Details
  // ---------------------------------------------------------------------------

  static void _paintSky(Canvas canvas, Size size, SkyMoodTheme theme) {
    final skyRect = Offset.zero & size;
    canvas.drawRect(
      skyRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const <double>[0.0, 0.56, 1.0],
          colors: <Color>[
            Color(theme.skyTopArgb),
            Color(theme.skyMidArgb),
            Color(theme.skyBottomArgb),
          ],
        ).createShader(skyRect),
    );
  }

  static void _paintMoodSkyDetails(
    Canvas canvas,
    Size size,
    PlaneState state,
    SkyMoodTheme theme,
    double groundY,
  ) {
    switch (state.mood) {
      case SkyMood.sunnySkies:
        _paintSmilingSun(canvas, size, state.elapsedTime);
      case SkyMood.sunsetClouds:
        _paintSunsetSunAndHaze(canvas, size, state.elapsedTime, groundY);
      case SkyMood.rainbowStorm:
        _paintRainbowArc(canvas, size, groundY);
        _paintSparklingRain(canvas, size, state.elapsedTime, groundY);
      case SkyMood.starryAurora:
        _paintStars(canvas, size, state.elapsedTime, groundY);
        _paintAuroraRibbon(canvas, size, state.elapsedTime, groundY);
        _paintCrescentMoon(canvas, size, state.elapsedTime);
    }
  }

  static void _paintSmilingSun(Canvas canvas, Size size, double elapsed) {
    final center = Offset(size.width * 0.84, size.height * 0.16);
    final radius = (size.shortestSide * 0.072).clamp(28.0, 50.0);

    // Warm golden outer aura.
    canvas.drawCircle(
      center,
      radius * 2.4,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF59D).withValues(alpha: 0.58),
            const Color(0xFFFFD54F).withValues(alpha: 0.18),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 2.4)),
    );

    // Gentle rotating sunbeams.
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(elapsed * 0.24);
    final rayPaint = Paint()
      ..color = const Color(0xFFFFE761).withValues(alpha: 0.94)
      ..strokeWidth = radius * 0.20
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 12; i++) {
      final a = i * (math.pi * 2.0 / 12.0);
      final inner = radius * 1.22;
      final outer = radius * (i.isEven ? 1.66 : 1.44);
      canvas.drawLine(
        Offset(math.cos(a) * inner, math.sin(a) * inner),
        Offset(math.cos(a) * outer, math.sin(a) * outer),
        rayPaint,
      );
    }
    canvas.restore();

    // Sun body.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.25, -0.30),
          colors: <Color>[Color(0xFFFFF7B2), Color(0xFFFFC130)],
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

  static void _paintSunsetSunAndHaze(
    Canvas canvas,
    Size size,
    double elapsed,
    double groundY,
  ) {
    final center = Offset(size.width * 0.76, groundY - 46.0);
    final radius = (size.shortestSide * 0.115).clamp(44.0, 78.0);

    // Warm peach horizon haze band.
    final hazeRect = Rect.fromLTWH(0, groundY - 140.0, size.width, 160.0);
    canvas.drawRect(
      hazeRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Colors.transparent,
            const Color(0xFFFFB78B).withValues(alpha: 0.36),
            const Color(0xFFFFE0A3).withValues(alpha: 0.54),
          ],
        ).createShader(hazeRect),
    );

    // Wide coral-gold radial glow.
    canvas.drawCircle(
      center,
      radius * 2.9,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFE58F).withValues(alpha: 0.70),
            const Color(0xFFFF8A65).withValues(alpha: 0.30),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 2.9)),
    );

    // Setting coral-gold sun disc.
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

    // Gentle glowing peach cloud wisps gliding across the setting sun.
    for (int i = 0; i < 3; i++) {
      final wobble = math.sin(elapsed * 0.9 + i * 1.7) * 14.0;
      final y = center.dy - radius * 0.18 + i * (radius * 0.34);
      final w = radius * (1.7 - i * 0.25);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(center.dx + wobble, y), width: w, height: 6.5),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFFFFE4C4).withValues(alpha: 0.42),
      );
    }
  }

  static void _paintRainbowArc(Canvas canvas, Size size, double groundY) {
    const colors = <Color>[
      Color(0xFFFF595E),
      Color(0xFFFF924C),
      Color(0xFFFFCA3A),
      Color(0xFF8AC926),
      Color(0xFF1982C4),
      Color(0xFF7B4CE2),
    ];
    final center = Offset(size.width * 0.54, groundY + 12.0);
    final outerR = math.min(size.width * 0.48, groundY * 0.96);
    final bandWidth = (outerR * 0.068).clamp(8.0, 15.0);

    for (int i = 0; i < colors.length; i++) {
      final r = outerR - i * bandWidth;
      if (r <= 8.0) continue;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = colors[i].withValues(alpha: 0.74)
          ..style = PaintingStyle.stroke
          ..strokeWidth = bandWidth + 0.8
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  static void _paintSparklingRain(
    Canvas canvas,
    Size size,
    double elapsed,
    double groundY,
  ) {
    final streakPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.52)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 36; i++) {
      final fallSpeed = 205.0 + (i % 4) * 42.0;
      final rawX = ((i * 89.0) - elapsed * 68.0) % (size.width + 60.0);
      final x = rawX < -30.0 ? rawX + size.width + 60.0 : rawX;
      final y = ((i * 53.0) + elapsed * fallSpeed) % (groundY + 18.0);
      canvas.drawLine(Offset(x, y), Offset(x - 6.0, y + 18.0), streakPaint);

      if (i % 4 == 0) {
        canvas.drawCircle(
          Offset(x - 3.0, y + 9.0),
          2.0,
          Paint()..color = const Color(0xFFBDF7FF).withValues(alpha: 0.78),
        );
      }
    }
  }

  static void _paintStars(
    Canvas canvas,
    Size size,
    double elapsed,
    double groundY,
  ) {
    for (int i = 0; i < 52; i++) {
      final fx = ((i * 73 + 17) % 100) / 100.0;
      final fy = ((i * 39 + 7) % 72) / 100.0;
      final twinkle = 0.55 + 0.45 * math.sin(elapsed * 2.6 + i * 1.5);
      final pt = Offset(fx * size.width, fy * groundY * 0.92);

      if (i % 6 == 0) {
        canvas.save();
        canvas.translate(pt.dx, pt.dy);
        canvas.rotate(math.sin(elapsed * 0.9 + i) * 0.22);
        _drawStar(
          canvas,
          outerR: 5.5 + twinkle * 2.6,
          innerR: 2.2 + twinkle * 1.1,
          paint: Paint()
            ..color = const Color(0xFFFFF4A8)
                .withValues(alpha: 0.72 + twinkle * 0.26),
        );
        canvas.restore();
      } else {
        canvas.drawCircle(
          pt,
          1.3 + (i % 3) * 0.75 * twinkle,
          Paint()
            ..color = (i.isEven ? Colors.white : const Color(0xFFCCF2FF))
                .withValues(alpha: 0.46 + twinkle * 0.50),
        );
      }
    }
  }

  static void _paintAuroraRibbon(
    Canvas canvas,
    Size size,
    double elapsed,
    double groundY,
  ) {
    final bands = <Color>[
      const Color(0xFF3FFFD2).withValues(alpha: 0.30),
      const Color(0xFF4ADEDE).withValues(alpha: 0.22),
      const Color(0xFFA975FF).withValues(alpha: 0.24),
    ];

    for (int b = 0; b < bands.length; b++) {
      final baseY = groundY * (0.24 + b * 0.11);
      final path = Path();
      for (double x = -20.0; x <= size.width + 20.0; x += 24.0) {
        final y = baseY +
            math.sin(x * 0.0075 + elapsed * (0.95 + b * 0.24) + b * 1.5) * 24.0 +
            math.sin(x * 0.016 - elapsed * 0.65) * 10.0;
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
          ..strokeWidth = 28.0 - b * 4.0
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11),
      );
    }
  }

  static void _paintCrescentMoon(Canvas canvas, Size size, double elapsed) {
    final center = Offset(size.width * 0.84, size.height * 0.16);
    final radius = (size.shortestSide * 0.068).clamp(28.0, 46.0);

    canvas.drawCircle(
      center,
      radius * 2.4,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF8C4).withValues(alpha: 0.42),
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
    canvas.drawCircle(
      center.translate(radius * 0.44, radius * 0.02),
      radius * 0.08,
      ink,
    );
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

    final sparklePulse = 0.75 + 0.25 * math.sin(elapsed * 3.0);
    canvas.save();
    canvas.translate(center.dx - radius * 0.52, center.dy + radius * 0.34);
    _drawStar(
      canvas,
      outerR: 6.8 * sparklePulse,
      innerR: 2.7 * sparklePulse,
      paint: Paint()..color = const Color(0xFFFFF6B3),
    );
    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // Parallax Rolling Valleys & Patchwork Hills
  // ---------------------------------------------------------------------------

  static void _paintRollingValleysAndHills(
    Canvas canvas,
    Size size,
    PlaneState state,
    SkyMoodTheme theme,
    double groundY,
  ) {
    // 1. Far distant rolling hills (parallax 0.18).
    final farPath = Path()..moveTo(0, size.height);
    final farOffset = state.distance * 0.18;
    for (double x = 0; x <= size.width + 24.0; x += 24.0) {
      final wx = x + farOffset;
      final h = 42.0 +
          math.sin(wx * 0.0055) * 26.0 +
          math.cos(wx * 0.0115 + 0.9) * 14.0;
      farPath.lineTo(x, groundY - h);
    }
    farPath
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(farPath, Paint()..color = Color(theme.farHillArgb));

    // 2. Near patchwork rolling hills (parallax 0.42).
    final nearPath = Path()..moveTo(0, size.height);
    final nearOffset = state.distance * 0.42;
    for (double x = 0; x <= size.width + 20.0; x += 20.0) {
      final wx = x + nearOffset;
      final h = 18.0 +
          math.sin(wx * 0.009 + 1.4) * 17.0 +
          math.cos(wx * 0.017) * 9.0;
      nearPath.lineTo(x, groundY - h);
    }
    nearPath
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(nearPath, Paint()..color = Color(theme.nearHillArgb));

    // Subtle sunny patchwork stripes along near hills.
    final patchHighlight = Color.lerp(
      Color(theme.nearHillArgb),
      theme.isNight ? const Color(0xFF425996) : const Color(0xFFA8F088),
      0.28,
    )!
        .withValues(alpha: 0.34);
    const patchSpan = 160.0;
    final firstPatch = ((nearOffset / patchSpan).floor() - 1) * patchSpan;
    for (double wx = firstPatch;
        wx < nearOffset + size.width + patchSpan;
        wx += patchSpan) {
      final sx = wx - nearOffset;
      final hillPeak = groundY -
          (18.0 +
              math.sin(wx * 0.009 + 1.4) * 17.0 +
              math.cos(wx * 0.017) * 9.0);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(sx + 48.0, hillPeak + 24.0),
          width: 112.0,
          height: 30.0,
        ),
        Paint()..color = patchHighlight,
      );
    }

    // 3. Foreground valley meadow floor below groundY.
    final groundRect =
        Rect.fromLTWH(0, groundY - 4.0, size.width, size.height - groundY + 8.0);
    canvas.drawRect(
      groundRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(theme.groundArgb),
            Color.lerp(Color(theme.groundArgb), const Color(0xFF0A1424), 0.25)!,
          ],
        ).createShader(groundRect),
    );

    // Soft bright meadow horizon highlight edge.
    canvas.drawLine(
      Offset(0, groundY - 2.0),
      Offset(size.width, groundY - 2.0),
      Paint()
        ..color = Colors.white.withValues(alpha: theme.isNight ? 0.14 : 0.24)
        ..strokeWidth = 3.0,
    );

    // 4. Cozy twinkling tiny valley lights in Starry Aurora night mode!
    if (theme.isNight) {
      const lightSpacing = 88.0;
      final firstLight = ((nearOffset / lightSpacing).floor() - 1) * lightSpacing;
      for (double wx = firstLight;
          wx < nearOffset + size.width + lightSpacing;
          wx += lightSpacing) {
        final idx = (wx / lightSpacing).round();
        final sx = wx - nearOffset;
        final sy = groundY - 6.0 + ((idx * 17) % 24) - 8.0;
        final twinkle = 0.55 + 0.45 * math.sin(state.elapsedTime * 3.2 + idx * 1.3);
        final color = idx.isEven
            ? const Color(0xFFFFE57F)
            : const Color(0xFFFFB74D);

        canvas.drawCircle(
          Offset(sx, sy),
          6.0 * twinkle,
          Paint()..color = color.withValues(alpha: 0.26 * twinkle),
        );
        canvas.drawCircle(
          Offset(sx, sy),
          2.2,
          Paint()..color = color.withValues(alpha: 0.85),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Scrolling Delivery Landmark Houses
  // ---------------------------------------------------------------------------

  static void _paintHouses(
    Canvas canvas,
    Size size,
    PlaneState state,
    double groundY,
  ) {
    final unfoundMissionKinds = <DropTargetKind>{};
    for (int i = 0;
        i < state.missionTargets.length && i < state.missionFound.length;
        i++) {
      if (!state.missionFound[i]) {
        unfoundMissionKinds.add(state.missionTargets[i]);
      }
    }

    for (final house in state.houses) {
      final sx = worldToScreenX(house.worldX, state.distance, size.width);
      if (sx < -110.0 || sx > size.width + 110.0) continue;

      final isMissionTarget =
          !house.delivered && unfoundMissionKinds.contains(house.kind);

      // Springy joyful bounce offset when freshly delivered!
      final bounceProgress = (house.bounceTimer / 1.1).clamp(0.0, 1.0);
      final bounceY = house.bounceTimer > 0.0
          ? math.sin(house.bounceTimer * math.pi * 4.5).abs() *
              14.0 *
              bounceProgress
          : 0.0;
      final squashScaleY = house.bounceTimer > 0.0
          ? 1.0 + math.sin(house.bounceTimer * math.pi * 9.0) * 0.06 * bounceProgress
          : 1.0;

      // Ground contact shadow beneath house.
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(sx, groundY + 4.0),
          width: 78.0,
          height: 14.0,
        ),
        Paint()..color = Colors.black.withValues(alpha: 0.18),
      );

      // Pulsing golden target beacon halo behind unfound mission houses!
      if (isMissionTarget) {
        final pulse = 0.5 + 0.5 * math.sin(state.elapsedTime * 4.6 + house.id);
        final haloCenter = Offset(sx, groundY - 34.0);
        canvas.drawCircle(
          haloCenter,
          50.0 + pulse * 10.0,
          Paint()
            ..shader = RadialGradient(
              colors: <Color>[
                const Color(0xFFFFE55C).withValues(alpha: 0.42 + pulse * 0.18),
                const Color(0xFFFFC107).withValues(alpha: 0.12),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCircle(center: haloCenter, radius: 50.0 + pulse * 10.0),
            ),
        );
        canvas.drawCircle(
          haloCenter,
          42.0 + pulse * 7.0,
          Paint()
            ..color = const Color(0xFFFFDE59).withValues(alpha: 0.58 - pulse * 0.22)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.0,
        );
      }

      canvas.save();
      canvas.translate(sx, groundY - bounceY);
      canvas.scale(1.0 / math.sqrt(squashScaleY), squashScaleY);
      _drawLandmarkBuilding(
        canvas,
        house.kind,
        elapsedTime: state.elapsedTime,
        headlightAmount: state.headlightAmount,
        isIcon: false,
      );

      // Cute delivered wrapped gift box resting by the front door!
      if (house.delivered) {
        _drawMiniDeliveredGift(canvas, const Offset(28.0, -7.0));
      }
      canvas.restore();

      // Tiny floating golden gift-arrow bobbing above unfound mission roof!
      if (isMissionTarget) {
        final arrowBob = math.sin(state.elapsedTime * 5.2 + house.id) * 6.0;
        _drawFloatingGiftArrow(
          canvas,
          Offset(sx, groundY - 94.0 + arrowBob),
        );
      }

      // Joyful floating hearts rising when house bounces!
      if (house.bounceTimer > 0.0) {
        final t = 1.0 - bounceProgress;
        for (int h = 0; h < 3; h++) {
          final hx = sx + (h - 1) * 20.0 + math.sin(t * 6.0 + h) * 4.0;
          final hy = groundY - 76.0 - t * 38.0 - (h == 1 ? 10.0 : 0.0);
          _drawHeart(
            canvas,
            Offset(hx, hy),
            12.0 * (1.0 - t * 0.25),
            Paint()
              ..color = (h == 1
                      ? const Color(0xFFFFD54F)
                      : const Color(0xFFFF5E8E))
                  .withValues(alpha: bounceProgress.clamp(0.0, 1.0)),
          );
        }
      }
    }
  }

  static void _drawFloatingGiftArrow(Canvas canvas, Offset center) {
    // Glowing miniature parcel icon above downward arrow.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center.translate(0, -14), width: 16, height: 14),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFF5E7E),
    );
    canvas.drawRect(
      Rect.fromCenter(center: center.translate(0, -14), width: 3.5, height: 14),
      Paint()..color = const Color(0xFFFFE156),
    );
    canvas.drawRect(
      Rect.fromCenter(center: center.translate(0, -14), width: 16, height: 3.5),
      Paint()..color = const Color(0xFFFFE156),
    );

    // Golden downward arrow chevron.
    final arrow = Path()
      ..moveTo(center.dx - 10, center.dy - 2)
      ..lineTo(center.dx + 10, center.dy - 2)
      ..lineTo(center.dx, center.dy + 11)
      ..close();
    canvas.drawPath(arrow, Paint()..color = const Color(0xFFFFDE59));
    canvas.drawPath(
      arrow,
      Paint()
        ..color = const Color(0xFF9B5A00)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  static void _drawMiniDeliveredGift(Canvas canvas, Offset center) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: 16, height: 14),
        const Radius.circular(2.5),
      ),
      Paint()..color = const Color(0xFF39B5FF),
    );
    canvas.drawRect(
      Rect.fromCenter(center: center, width: 3.5, height: 14),
      Paint()..color = const Color(0xFFFFE156),
    );
    canvas.drawRect(
      Rect.fromCenter(center: center, width: 16, height: 3.5),
      Paint()..color = const Color(0xFFFFE156),
    );
    canvas.drawCircle(
      center.translate(-3, -8),
      3.0,
      Paint()..color = const Color(0xFFFFE156),
    );
    canvas.drawCircle(
      center.translate(3, -8),
      3.0,
      Paint()..color = const Color(0xFFFFE156),
    );
  }

  /// Draws each of the 5 distinct storybook landmarks anchored with its base at `(0, 0)`.
  static void _drawLandmarkBuilding(
    Canvas canvas,
    DropTargetKind kind, {
    required double elapsedTime,
    required double headlightAmount,
    required bool isIcon,
  }) {
    switch (kind) {
      case DropTargetKind.redBarn:
        _drawRedBarn(canvas);
      case DropTargetKind.lighthouse:
        _drawLighthouse(
          canvas,
          elapsedTime: elapsedTime,
          headlightAmount: headlightAmount,
          isIcon: isIcon,
        );
      case DropTargetKind.castleTower:
        _drawCastleTower(canvas, elapsedTime: elapsedTime);
      case DropTargetKind.circusTent:
        _drawCircusTent(canvas, elapsedTime: elapsedTime);
      case DropTargetKind.treehouse:
        _drawTreehouse(canvas);
    }
  }

  static void _drawRedBarn(Canvas canvas) {
    // Cozy silo tucked on the right side.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(16, -46, 16, 46),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFEAE2D6),
    );
    canvas.drawArc(
      const Rect.fromLTWH(15, -55, 18, 18),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFFB72E28),
    );

    // Classic curved gambrel barn body.
    final barnPath = Path()
      ..moveTo(-28, 0)
      ..lineTo(-28, -32)
      ..lineTo(-18, -52)
      ..lineTo(0, -62)
      ..lineTo(18, -52)
      ..lineTo(28, -32)
      ..lineTo(28, 0)
      ..close();
    canvas.drawPath(barnPath, Paint()..color = const Color(0xFFD9382E));

    // Crisp white gambrel roof trim.
    final roofTrim = Path()
      ..moveTo(-31, -30)
      ..lineTo(-19, -53)
      ..lineTo(0, -64)
      ..lineTo(19, -53)
      ..lineTo(31, -30);
    canvas.drawPath(
      roofTrim,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Double white X-brace barn door.
    const doorRect = Rect.fromLTWH(-14, -26, 28, 26);
    canvas.drawRect(doorRect, Paint()..color = const Color(0xFF9C201B));
    final trimPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;
    canvas.drawRect(doorRect, trimPaint);
    canvas.drawLine(const Offset(-14, -26), const Offset(14, 0), trimPaint);
    canvas.drawLine(const Offset(14, -26), const Offset(-14, 0), trimPaint);

    // Upper loft hay window.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -48, 14, 12),
        const Radius.circular(2.5),
      ),
      Paint()..color = const Color(0xFFFFD86B),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -48, 14, 12),
        const Radius.circular(2.5),
      ),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  static void _drawLighthouse(
    Canvas canvas, {
    required double elapsedTime,
    required double headlightAmount,
    required bool isIcon,
  }) {
    // Sweeping golden lantern light beam (especially bright in night/aurora!).
    if (!isIcon && headlightAmount > 0.08) {
      final sweep = math.sin(elapsedTime * 1.4) * 0.25;
      final alpha = (0.34 * headlightAmount).clamp(0.06, 0.38);
      canvas.save();
      canvas.translate(0, -58);
      canvas.rotate(sweep);
      final beam = Path()
        ..moveTo(0, -4)
        ..lineTo(-100, -24)
        ..lineTo(-100, 18)
        ..close();
      canvas.drawPath(
        beam,
        Paint()
          ..shader = LinearGradient(
            colors: <Color>[
              const Color(0xFFFFF59D).withValues(alpha: alpha),
              const Color(0xFFFFF59D).withValues(alpha: 0.0),
            ],
          ).createShader(const Rect.fromLTWH(-100, -26, 100, 48)),
      );
      canvas.restore();
    }

    // Little rocky base plinth.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-26, -6, 52, 8),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF7D8FA3),
    );

    // Red-and-white striped tapered tower.
    for (int s = 0; s < 5; s++) {
      final yBot = -4.0 - s * 10.2;
      final yTop = yBot - 10.2;
      final wBot = 17.0 - s * 1.5;
      final wTop = 17.0 - (s + 1) * 1.5;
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

    // Gallery deck balcony.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-14, -56, 28, 4.5),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF2F3E5C),
    );

    // Glowing lantern glass room.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-9, -67, 18, 11),
        const Radius.circular(2.5),
      ),
      Paint()..color = const Color(0xFFFFF176),
    );

    // Red cupola dome + golden finial.
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, -67), width: 20, height: 15),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFFE6483B),
    );
    canvas.drawCircle(
      const Offset(0, -76),
      2.8,
      Paint()..color = const Color(0xFFFFD54F),
    );

    // Cute rounded navy door at base.
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(-5, -16, 10, 12),
        topLeft: const Radius.circular(5),
        topRight: const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF284166),
    );
  }

  static void _drawCastleTower(Canvas canvas, {required double elapsedTime}) {
    final stonePaint = Paint()..color = const Color(0xFFDCD6EC);
    final shadowStone = Paint()..color = const Color(0xFFC3B8DE);
    final spirePaint = Paint()..color = const Color(0xFF4263EB);

    // Left & right flanking turrets.
    canvas.drawRect(const Rect.fromLTWH(-28, -42, 16, 42), shadowStone);
    canvas.drawRect(const Rect.fromLTWH(12, -42, 16, 42), shadowStone);

    // Central keep body.
    canvas.drawRect(const Rect.fromLTWH(-16, -54, 32, 54), stonePaint);

    // Crenellated battlements on central keep.
    for (int i = 0; i < 3; i++) {
      canvas.drawRect(
        Rect.fromLTWH(-16.0 + i * 12.0, -60, 8, 6),
        stonePaint,
      );
    }

    // Pointed royal-blue spire roofs.
    void drawSpire(double cx, double baseY, double halfW, double h) {
      final spire = Path()
        ..moveTo(cx - halfW, baseY)
        ..lineTo(cx, baseY - h)
        ..lineTo(cx + halfW, baseY)
        ..close();
      canvas.drawPath(spire, spirePaint);
    }

    drawSpire(-20, -42, 11, 18);
    drawSpire(20, -42, 11, 18);
    drawSpire(0, -58, 15, 22);

    // Waving pink pennant flag on center spire.
    final flutter = math.sin(elapsedTime * 5.0) * 2.5;
    canvas.drawLine(
      const Offset(0, -80),
      const Offset(0, -90),
      Paint()
        ..color = const Color(0xFFFFD54F)
        ..strokeWidth = 2.0,
    );
    final flag = Path()
      ..moveTo(0, -90)
      ..lineTo(14, -86 + flutter)
      ..lineTo(0, -81)
      ..close();
    canvas.drawPath(flag, Paint()..color = const Color(0xFFFF5E9C));

    // Arched wooden drawbridge door.
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(-9, -22, 18, 22),
        topLeft: const Radius.circular(9),
        topRight: const Radius.circular(9),
      ),
      Paint()..color = const Color(0xFF8C532B),
    );
    // Warm golden tower windows.
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(-4.5, -44, 9, 12),
        topLeft: const Radius.circular(4.5),
        topRight: const Radius.circular(4.5),
      ),
      Paint()..color = const Color(0xFFFFE57F),
    );
  }

  static void _drawCircusTent(Canvas canvas, {required double elapsedTime}) {
    // Festive red-and-cream striped conical big-top canopy.
    final canopy = Path()
      ..moveTo(-32, -26)
      ..quadraticBezierTo(-16, -42, 0, -64)
      ..quadraticBezierTo(16, -42, 32, -26)
      ..close();
    canvas.drawPath(canopy, Paint()..color = const Color(0xFFFFF6E5));

    // Red alternating stripes on canopy.
    final redPaint = Paint()..color = const Color(0xFFFF4B5C);
    final leftStripe = Path()
      ..moveTo(-32, -26)
      ..quadraticBezierTo(-16, -42, 0, -64)
      ..lineTo(-10, -26)
      ..close();
    final rightStripe = Path()
      ..moveTo(32, -26)
      ..quadraticBezierTo(16, -42, 0, -64)
      ..lineTo(10, -26)
      ..close();
    canvas.drawPath(leftStripe, redPaint);
    canvas.drawPath(rightStripe, redPaint);

    // Striped tent walls.
    canvas.drawRect(
      const Rect.fromLTWH(-28, -26, 56, 26),
      Paint()..color = const Color(0xFFFFF6E5),
    );
    for (int i = 0; i < 4; i++) {
      if (i.isEven) {
        canvas.drawRect(
          Rect.fromLTWH(-28.0 + i * 14.0, -26, 14, 26),
          redPaint,
        );
      }
    }

    // Welcoming dark-navy arched curtain entrance with golden tie-backs.
    final entrance = Path()
      ..moveTo(-10, 0)
      ..quadraticBezierTo(-8, -18, 0, -22)
      ..quadraticBezierTo(8, -18, 10, 0)
      ..close();
    canvas.drawPath(entrance, Paint()..color = const Color(0xFF282B4A));

    // Golden scalloped valance bunting along eaves.
    final goldPaint = Paint()..color = const Color(0xFFFFD54F);
    for (int i = 0; i < 6; i++) {
      canvas.drawCircle(Offset(-25.0 + i * 10.0, -25.0), 5.2, goldPaint);
    }

    // Fluttering celebratory top flag.
    final flutter = math.sin(elapsedTime * 5.6) * 2.5;
    canvas.drawLine(
      const Offset(0, -64),
      const Offset(0, -76),
      Paint()
        ..color = const Color(0xFFFFD54F)
        ..strokeWidth = 2.4,
    );
    final flag = Path()
      ..moveTo(0, -76)
      ..lineTo(15, -72 + flutter)
      ..lineTo(0, -67)
      ..close();
    canvas.drawPath(flag, Paint()..color = const Color(0xFF39B5FF));
  }

  static void _drawTreehouse(Canvas canvas) {
    // Sturdy storybook oak trunk.
    final trunk = Path()
      ..moveTo(-11, 0)
      ..quadraticBezierTo(-8, -18, -7, -36)
      ..lineTo(7, -36)
      ..quadraticBezierTo(8, -18, 11, 0)
      ..close();
    canvas.drawPath(trunk, Paint()..color = const Color(0xFF8C5630));

    // Lush layered green leaf canopy cradling the treehouse.
    final darkLeaf = Paint()..color = const Color(0xFF2A9D48);
    final brightLeaf = Paint()..color = const Color(0xFF4CD168);
    canvas.drawCircle(const Offset(-22, -44), 17, darkLeaf);
    canvas.drawCircle(const Offset(22, -44), 17, darkLeaf);
    canvas.drawCircle(const Offset(0, -58), 22, darkLeaf);
    canvas.drawCircle(const Offset(-16, -50), 15, brightLeaf);
    canvas.drawCircle(const Offset(16, -50), 15, brightLeaf);
    canvas.drawCircle(const Offset(0, -62), 18, brightLeaf);

    // Cozy wooden plank cabin perched in the branches.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-16, -50, 32, 22),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFD9954E),
    );
    // Wooden deck railing.
    canvas.drawRect(
      const Rect.fromLTWH(-20, -30, 40, 4),
      Paint()..color = const Color(0xFFA6662E),
    );
    // Warm pitched shingle roof.
    final roof = Path()
      ..moveTo(-20, -49)
      ..lineTo(0, -64)
      ..lineTo(20, -49)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFBF4E30));

    // Round glowing porthole window.
    canvas.drawCircle(
      const Offset(0, -39),
      5.5,
      Paint()..color = const Color(0xFFFFF176),
    );
    canvas.drawCircle(
      const Offset(0, -39),
      5.5,
      Paint()
        ..color = const Color(0xFF7A451D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Tiny rope ladder hanging down on the right side!
    final ropePaint = Paint()
      ..color = const Color(0xFFF3D5A5)
      ..strokeWidth = 1.6;
    canvas.drawLine(const Offset(11, -28), const Offset(11, -2), ropePaint);
    canvas.drawLine(const Offset(18, -28), const Offset(18, -2), ropePaint);
    for (int r = 0; r < 4; r++) {
      final ry = -23.0 + r * 6.0;
      canvas.drawLine(Offset(11, ry), Offset(18, ry), ropePaint);
    }
  }

  // ---------------------------------------------------------------------------
  // Golden Drop-Aim Guide Arc
  // ---------------------------------------------------------------------------

  static void _paintDropAimGuideArc(
    Canvas canvas,
    Size size,
    PlaneState state,
    double groundY,
  ) {
    final startX = size.width * planeScreenXFraction + 10.0;
    final startY = size.height * state.altitudeFrac + 18.0;
    final endY = groundY - 6.0;
    if (endY <= startY + 12.0) return;

    // Predict forward landing X matching parachute physics (vx = speed*0.42, vy = 0.24).
    final fallFrac =
        ((groundYFraction - 0.04) - (state.altitudeFrac + 0.04)).clamp(0.05, 0.70);
    final fallTime = fallFrac / 0.24;
    final forwardTravel = 18.0 + state.speed * 0.42 * fallTime;
    final endX = (startX + forwardTravel).clamp(startX + 24.0, size.width - 24.0);

    final aligned = state.dropAlignedBelow;
    final dotColor = aligned
        ? const Color(0xFF56F0A8).withValues(alpha: 0.62)
        : const Color(0xFFFFE156).withValues(alpha: 0.16);
    final coreColor = aligned
        ? const Color(0xFFFFF59D).withValues(alpha: 0.62)
        : const Color(0xFFFFF59D).withValues(alpha: 0.16);

    const steps = 10;
    for (int i = 1; i <= steps; i++) {
      final t = i / steps;
      // Gentle forward-curving arc as the parachute opens and glides down.
      final x = startX + (endX - startX) * math.pow(t, 0.85);
      final y = startY + (endY - startY) * t;
      final r = aligned ? 4.4 : 3.2;

      if (aligned) {
        canvas.drawCircle(
          Offset(x, y),
          r + 3.0,
          Paint()..color = dotColor.withValues(alpha: 0.26),
        );
      }
      canvas.drawCircle(Offset(x, y), r, Paint()..color = dotColor);
      canvas.drawCircle(Offset(x, y), r * 0.45, Paint()..color = coreColor);
    }

    // Pulsing emerald-gold ground target ring when a house is aligned below!
    if (aligned) {
      double ringX = endX;
      double bestDist = double.infinity;
      for (final house in state.houses) {
        if (house.delivered) continue;
        final dx = house.worldX - state.distance;
        if (dx >= 40.0 && dx <= 240.0) {
          final delta = (dx - forwardTravel).abs();
          if (delta < bestDist) {
            bestDist = delta;
            ringX = worldToScreenX(house.worldX, state.distance, size.width);
          }
        }
      }

      final pulse = 0.5 + 0.5 * math.sin(state.elapsedTime * 7.0);
      final ringCenter = Offset(ringX, groundY + 2.0);
      canvas.drawOval(
        Rect.fromCenter(
          center: ringCenter,
          width: 82.0 + pulse * 18.0,
          height: 20.0 + pulse * 5.0,
        ),
        Paint()
          ..color = const Color(0xFF56F0A8).withValues(alpha: 0.62 - pulse * 0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.6,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: ringCenter,
          width: 64.0 + pulse * 8.0,
          height: 14.0 + pulse * 2.5,
        ),
        Paint()
          ..color = const Color(0xFFFFE55C).withValues(alpha: 0.62)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Fluffy Interactive Clouds
  // ---------------------------------------------------------------------------

  static void _paintClouds(
    Canvas canvas,
    Size size,
    PlaneState state,
    SkyMoodTheme theme,
  ) {
    final Color topColor;
    final Color bottomColor;
    switch (state.mood) {
      case SkyMood.sunnySkies:
        topColor = Colors.white.withValues(alpha: 0.96);
        bottomColor = const Color(0xFFD6EEFF).withValues(alpha: 0.88);
      case SkyMood.sunsetClouds:
        topColor = const Color(0xFFFFEFE0).withValues(alpha: 0.94);
        bottomColor = const Color(0xFFFFBE98).withValues(alpha: 0.86);
      case SkyMood.rainbowStorm:
        topColor = Colors.white.withValues(alpha: 0.96);
        bottomColor = const Color(0xFFCDE9FF).withValues(alpha: 0.90);
      case SkyMood.starryAurora:
        topColor = const Color(0xFF9FB4E8).withValues(alpha: 0.52);
        bottomColor = const Color(0xFF5E73B3).withValues(alpha: 0.44);
    }

    for (final cloud in state.clouds) {
      final sx = worldToScreenX(cloud.worldX, state.distance, size.width);
      if (sx < -120.0 || sx > size.width + 120.0) continue;
      final sy = cloud.altitudeFrac * size.height;

      final puffT = (cloud.puffTimer / 0.8).clamp(0.0, 1.0);
      final puffScale =
          cloud.scale * (1.0 + math.sin(puffT * math.pi) * 0.22);

      canvas.save();
      canvas.translate(sx, sy);
      canvas.scale(puffScale);

      final curTop = puffT > 0.0
          ? Color.lerp(topColor, Colors.white, 0.75 * puffT)!
          : topColor;
      final curBottom = puffT > 0.0
          ? Color.lerp(bottomColor, const Color(0xFFFFF8D6), 0.55 * puffT)!
          : bottomColor;

      if (puffT > 0.0) {
        canvas.drawCircle(
          Offset.zero,
          56.0,
          Paint()
            ..color = const Color(0xFFFFF59D).withValues(alpha: 0.34 * puffT),
        );
      }

      final bottomPaint = Paint()..color = curBottom;
      final topPaint = Paint()..color = curTop;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-44, 5, 88, 21),
          const Radius.circular(11),
        ),
        bottomPaint,
      );
      canvas.drawCircle(const Offset(-26, 2), 19, topPaint);
      canvas.drawCircle(const Offset(-2, -13), 25, topPaint);
      canvas.drawCircle(const Offset(23, -4), 20, topPaint);
      canvas.drawCircle(const Offset(35, 7), 14, topPaint);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-44, -2, 88, 21),
          const Radius.circular(10),
        ),
        topPaint,
      );

      if (puffT > 0.0) {
        for (int i = 0; i < 4; i++) {
          final a = i * (math.pi * 0.5) + puffT * 2.2;
          canvas.save();
          canvas.translate(math.cos(a) * 44.0, math.sin(a) * 26.0);
          _drawStar(
            canvas,
            outerR: 6.5 * puffT,
            innerR: 2.8 * puffT,
            paint: Paint()..color = const Color(0xFFFFF176),
          );
          canvas.restore();
        }
      }
      canvas.restore();
    }
  }

  // ---------------------------------------------------------------------------
  // Cheerful Floating Hot-Air Balloons
  // ---------------------------------------------------------------------------

  static void _paintBalloons(Canvas canvas, Size size, PlaneState state) {
    for (final balloon in state.balloons) {
      if (balloon.popped) continue;
      final sx = worldToScreenX(balloon.worldX, state.distance, size.width);
      if (sx < -70.0 || sx > size.width + 70.0) continue;

      final sy = balloon.altitudeFrac * size.height +
          balloonBobOffset(balloon.bobPhase);

      canvas.save();
      canvas.translate(sx, sy);

      // Suspension ropes.
      final ropePaint = Paint()
        ..color = const Color(0xFF7A5230)
        ..strokeWidth = 1.6;
      canvas.drawLine(const Offset(-7, 17), const Offset(-6, 29), ropePaint);
      canvas.drawLine(const Offset(7, 17), const Offset(6, 29), ropePaint);

      // Woven wicker basket.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-9, 28, 18, 12),
          const Radius.circular(3.5),
        ),
        Paint()..color = const Color(0xFFC58940),
      );
      canvas.drawLine(
        const Offset(-9, 34),
        const Offset(9, 34),
        Paint()
          ..color = const Color(0xFF8C5A24)
          ..strokeWidth = 1.6,
      );

      // Balloon envelope teardrop silhouette.
      final envelope = Path()
        ..moveTo(0, -28)
        ..cubicTo(28, -28, 28, 2, 10, 19)
        ..lineTo(-10, 19)
        ..cubicTo(-28, 2, -28, -28, 0, -28)
        ..close();

      canvas.drawPath(envelope, Paint()..color = Color(balloon.primaryColorArgb));

      // Cheerful center vertical stripe panel clipped cleanly to envelope!
      canvas.save();
      canvas.clipPath(envelope);
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, -4), width: 22, height: 56),
        Paint()..color = Color(balloon.stripeColorArgb),
      );
      canvas.drawRect(
        const Rect.fromLTWH(-26, -6, 52, 6),
        Paint()..color = const Color(0xFFFFE55C).withValues(alpha: 0.72),
      );
      // Soft glossy sky highlight.
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(-10, -13), width: 10, height: 18),
        Paint()..color = Colors.white.withValues(alpha: 0.34),
      );
      canvas.restore();

      // Subtle rim outline.
      canvas.drawPath(
        envelope,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );

      canvas.restore();
    }
  }

  // ---------------------------------------------------------------------------
  // 3D Split Golden Sky Hoops (Back Half in Background, Front Half in Foreground)
  // ---------------------------------------------------------------------------

  static void _paintHoopsHalf(
    Canvas canvas,
    Size size,
    PlaneState state, {
    required bool frontHalf,
  }) {
    const hoopWidth = 24.0;
    const hoopHeight = 86.0;

    for (final hoop in state.hoops) {
      if (hoop.cleared) continue;
      final sx = worldToScreenX(hoop.worldX, state.distance, size.width);
      if (sx < -60.0 || sx > size.width + 60.0) continue;

      final sy = hoop.altitudeFrac * size.height;
      final pulse = 0.5 + 0.5 * math.sin(hoop.phase);
      final ovalRect = Rect.fromCenter(
        center: Offset(sx, sy),
        width: hoopWidth,
        height: hoopHeight,
      );

      // Back half = right arc (-pi/2..+pi/2), Front half = left arc (+pi/2..3pi/2)
      // so the left-to-right airplane threads cleanly INSIDE the vertical ring!
      final startAngle = frontHalf ? math.pi / 2.0 : -math.pi / 2.0;
      const sweepAngle = math.pi;

      // Warm golden outer glow.
      canvas.drawArc(
        ovalRect,
        startAngle,
        sweepAngle,
        false,
        Paint()
          ..color = Color(hoop.colorArgb).withValues(alpha: 0.34 + pulse * 0.16)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 13.0
          ..strokeCap = StrokeCap.round,
      );

      // Deep gold rim shadow.
      canvas.drawArc(
        ovalRect,
        startAngle,
        sweepAngle,
        false,
        Paint()
          ..color = const Color(0xFFE09100)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7.4
          ..strokeCap = StrokeCap.round,
      );

      // Bright golden hoop body.
      canvas.drawArc(
        ovalRect,
        startAngle,
        sweepAngle,
        false,
        Paint()
          ..color = Color(hoop.colorArgb)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5.0
          ..strokeCap = StrokeCap.round,
      );

      // Shimmering white-gold specular edge.
      canvas.drawArc(
        ovalRect,
        startAngle,
        sweepAngle,
        false,
        Paint()
          ..color = const Color(0xFFFFFDE0).withValues(alpha: 0.78)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round,
      );

      // Twinkling top & bottom star glints on the front half.
      if (frontHalf) {
        final starScale = 0.75 + pulse * 0.35;
        canvas.save();
        canvas.translate(sx, sy - hoopHeight * 0.5);
        _drawStar(
          canvas,
          outerR: 6.2 * starScale,
          innerR: 2.6 * starScale,
          paint: Paint()..color = const Color(0xFFFFF8B8),
        );
        canvas.restore();
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Parachute Parcels & Giggling Silly Floating Balloons
  // ---------------------------------------------------------------------------

  static void _paintParcels(Canvas canvas, Size size, PlaneState state) {
    for (final parcel in state.parcels) {
      if (parcel.popped) continue;
      final sx = worldToScreenX(parcel.worldX, state.distance, size.width) +
          parcelSwayOffset(parcel.swayPhase);
      final sy = parcel.screenYFrac * size.height;
      if (sx < -60.0 || sx > size.width + 60.0) continue;

      if (parcel.turnedIntoBalloon) {
        _paintSillyParcelBalloon(canvas, Offset(sx, sy), parcel);
      } else {
        _paintParachuteGift(canvas, Offset(sx, sy), parcel);
      }
    }
  }

  static void _paintParachuteGift(
    Canvas canvas,
    Offset center,
    ParachuteParcel parcel,
  ) {
    final tilt = math.cos(parcel.swayPhase) * 0.14;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tilt);

    // Shroud strings connecting canopy to gift box.
    final stringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.88)
      ..strokeWidth = 1.5;
    canvas.drawLine(const Offset(-16, -24), const Offset(-7, -2), stringPaint);
    canvas.drawLine(const Offset(0, -24), const Offset(0, -2), stringPaint);
    canvas.drawLine(const Offset(16, -24), const Offset(7, -2), stringPaint);

    // Striped domed mini parachute canopy.
    final canopyRect = Rect.fromCenter(
      center: const Offset(0, -24),
      width: 38,
      height: 30,
    );
    canvas.drawArc(
      canopyRect,
      math.pi,
      math.pi,
      true,
      Paint()..color = Colors.white,
    );
    canvas.drawArc(
      canopyRect,
      math.pi,
      math.pi / 3.0,
      true,
      Paint()..color = Color(parcel.colorArgb),
    );
    canvas.drawArc(
      canopyRect,
      math.pi + (math.pi * 2.0 / 3.0),
      math.pi / 3.0,
      true,
      Paint()..color = Color(parcel.colorArgb),
    );
    canvas.drawArc(
      canopyRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFFFFE55C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Colorful wrapped gift box.
    const boxRect = Rect.fromLTWH(-11, -3, 22, 20);
    canvas.drawRRect(
      RRect.fromRectAndRadius(boxRect, const Radius.circular(4)),
      Paint()..color = Color(parcel.colorArgb),
    );
    // Golden ribbon cross.
    final ribbonPaint = Paint()..color = const Color(0xFFFFE156);
    canvas.drawRect(const Rect.fromLTWH(-2.5, -3, 5, 20), ribbonPaint);
    canvas.drawRect(const Rect.fromLTWH(-11, 4.5, 22, 5), ribbonPaint);
    // Little gift bow loops on top.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-4.5, -5.5), width: 7, height: 5),
      ribbonPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(4.5, -5.5), width: 7, height: 5),
      ribbonPaint,
    );

    canvas.restore();
  }

  static void _paintSillyParcelBalloon(
    Canvas canvas,
    Offset center,
    ParachuteParcel parcel,
  ) {
    final wiggle = math.sin(parcel.swayPhase * 1.4) * 0.16;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(wiggle);

    // Curly trailing ribbon string.
    final stringPath = Path()
      ..moveTo(0, 20)
      ..quadraticBezierTo(
        -8,
        30,
        math.sin(parcel.swayPhase * 2.0) * 6.0,
        40,
      )
      ..quadraticBezierTo(
        8,
        48,
        -math.sin(parcel.swayPhase * 2.0) * 5.0,
        56,
      );
    canvas.drawPath(
      stringPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.90)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // Little balloon knot.
    final knot = Path()
      ..moveTo(-4, 21)
      ..lineTo(4, 21)
      ..lineTo(0, 16)
      ..close();
    canvas.drawPath(knot, Paint()..color = Color(parcel.colorArgb));

    // Glossy giggling balloon body.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -2), width: 34, height: 40),
      Paint()..color = Color(parcel.colorArgb),
    );
    // Shine highlight.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-8, -11), width: 8, height: 13),
      Paint()..color = Colors.white.withValues(alpha: 0.42),
    );

    // Hilarious giggling face (^ ^ happy eyes, rosy cheeks, wide open grin!).
    final faceInk = Paint()
      ..color = const Color(0xFF2B2240)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    // Happy squinty ^ ^ eyes.
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(-6.5, -5), width: 7, height: 6),
      math.pi * 1.1,
      math.pi * 0.8,
      false,
      faceInk,
    );
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(6.5, -5), width: 7, height: 6),
      math.pi * 1.1,
      math.pi * 0.8,
      false,
      faceInk,
    );

    // Rosy giggling cheeks.
    final cheekPaint = Paint()
      ..color = const Color(0xFFFFB3D9).withValues(alpha: 0.72);
    canvas.drawCircle(const Offset(-10.5, 0), 3.2, cheekPaint);
    canvas.drawCircle(const Offset(10.5, 0), 3.2, cheekPaint);

    // Big laughing D-shaped mouth!
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, 1.5), width: 13, height: 11),
      0.0,
      math.pi,
      true,
      Paint()..color = const Color(0xFF2B2240),
    );
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, 4.5), width: 7, height: 5),
      0.0,
      math.pi,
      true,
      Paint()..color = const Color(0xFFFF6E91),
    );

    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // Celebration Pop Particles, Rainbow Airshow Banner & Mood Flash
  // ---------------------------------------------------------------------------

  static void _paintPopParticles(Canvas canvas, Size size, PlaneState state) {
    for (final p in state.popParticles) {
      final t = (p.age / p.maxAge).clamp(0.0, 1.0);
      final alpha = (1.0 - t).clamp(0.0, 1.0);
      final pt = Offset(p.normX * size.width, p.normY * size.height);
      final paint = Paint()..color = Color(p.colorArgb).withValues(alpha: alpha);

      canvas.save();
      canvas.translate(pt.dx, pt.dy);
      if (p.isStar) {
        canvas.rotate(p.age * 3.0);
        _drawStar(
          canvas,
          outerR: p.size * (1.0 - t * 0.25),
          innerR: p.size * 0.45 * (1.0 - t * 0.25),
          paint: paint,
        );
      } else {
        canvas.rotate(p.age * 5.0 + p.normX * 10.0);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size * 1.1 * (1.0 - t * 0.2),
              height: p.size * 0.65 * (1.0 - t * 0.2),
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  static void _paintRainbowAirshowBanner(
    Canvas canvas,
    Size size,
    double elapsed,
  ) {
    const colors = <Color>[
      Color(0xFFFF595E),
      Color(0xFFFF924C),
      Color(0xFFFFCA3A),
      Color(0xFF8AC926),
      Color(0xFF1982C4),
      Color(0xFF8C52FF),
    ];

    final baseY = size.height * 0.14;
    for (int b = 0; b < colors.length; b++) {
      final path = Path();
      final yOffset = b * 5.5;
      for (double x = -16.0; x <= size.width + 16.0; x += 20.0) {
        final wave =
            math.sin(x * 0.014 - elapsed * 3.6 + b * 0.12) * 14.0 +
            math.cos(x * 0.007 + elapsed * 1.8) * 6.0;
        final y = baseY + yOffset + wave;
        if (x == -16.0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = colors[b].withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5.8
          ..strokeCap = StrokeCap.round,
      );
    }

    // Shimmering celebration stars gliding along the airshow ribbon!
    for (int i = 0; i < 8; i++) {
      final frac = ((i / 8.0) + elapsed * 0.09) % 1.0;
      final sx = frac * size.width;
      final sy = baseY +
          14.0 +
          math.sin(sx * 0.014 - elapsed * 3.6) * 14.0 +
          math.cos(sx * 0.007 + elapsed * 1.8) * 6.0;
      final pulse = 0.75 + 0.25 * math.sin(elapsed * 5.0 + i * 1.1);
      canvas.save();
      canvas.translate(sx, sy);
      _drawStar(
        canvas,
        outerR: 7.5 * pulse,
        innerR: 3.2 * pulse,
        paint: Paint()..color = const Color(0xFFFFF59D),
      );
      canvas.restore();
    }
  }

  static void _paintMoodFlash(Canvas canvas, Size size, PlaneState state) {
    final t = (state.moodFlashTimer / 0.55).clamp(0.0, 1.0);
    final theme = SkyMoodTheme.of(state.mood);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Color(theme.badgeColorArgb).withValues(alpha: t * 0.30),
    );

    // Gentle mood-switch sparkle glints across the sky.
    for (int i = 0; i < 10; i++) {
      final fx = ((i * 37 + 13) % 92 + 4) / 100.0;
      final fy = ((i * 29 + 11) % 68 + 8) / 100.0;
      canvas.save();
      canvas.translate(fx * size.width, fy * size.height);
      _drawStar(
        canvas,
        outerR: 9.0 * t,
        innerR: 3.8 * t,
        paint: Paint()..color = Colors.white.withValues(alpha: t * 0.85),
      );
      canvas.restore();
    }
  }

  // ---------------------------------------------------------------------------
  // Shared Primitive Helpers
  // ---------------------------------------------------------------------------

  static void _drawCuteFace(
    Canvas canvas,
    Offset center,
    double radius, {
    required Color inkColor,
    required Color cheekColor,
  }) {
    final ink = Paint()..color = inkColor;
    canvas.drawCircle(
      center.translate(-radius * 0.28, -radius * 0.12),
      radius * 0.11,
      ink,
    );
    canvas.drawCircle(
      center.translate(radius * 0.28, -radius * 0.12),
      radius * 0.11,
      ink,
    );
    canvas.drawCircle(
      center.translate(-radius * 0.32, -radius * 0.16),
      radius * 0.04,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      center.translate(radius * 0.24, -radius * 0.16),
      radius * 0.04,
      Paint()..color = Colors.white,
    );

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
