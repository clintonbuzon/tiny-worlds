import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../rocket_adventure/painters/world_objects_painter.dart';
import '../models/train_world.dart';

/// Paints the vibrant multi-biome storybook scenery, parallax hills, trackside
/// props, bridges, tunnels, stations, waiting animals, balloons, boarding leaps,
/// pop confetti, snow, and biome transitions for Choo-Choo Express.
class ChooChooSceneryPainter {
  ChooChooSceneryPainter._();

  static const double pixelsPerWorldUnit = 1.0;
  static const double railYFraction = 0.58;

  static double railYFor(Size size) => size.height * railYFraction;

  static double worldToScreenX(double worldX, double distance, Size size) {
    return size.width * 0.50 + (worldX - distance) * pixelsPerWorldUnit;
  }

  /// Draws sky, celestial bodies, clouds, hills, props, bridges, tunnel back
  /// alcove, continuous railroad track, and the station behind the train.
  static void paintBackground(Canvas canvas, Size size, TrainState state) {
    final theme = TrainBiomeTheme.of(state.biome);
    final railY = railYFor(size);

    _paintSky(canvas, size, theme);
    if (theme.isNight) {
      _paintNightSky(canvas, size, state, railY);
    } else {
      _paintSmilingSun(canvas, size, state, railY);
    }
    _paintClouds(canvas, size, state, theme, railY);
    _paintHillsAndHorizon(canvas, size, state, theme, railY);
    _paintGround(canvas, size, state, theme, railY);
    _paintTrackProps(canvas, size, state, railY);
    _paintBridges(canvas, size, state, theme, railY);
    _paintTunnelBacks(canvas, size, state, theme, railY);
    _paintTrack(canvas, size, state, railY);
    _paintStation(canvas, size, state, railY);
  }

  /// Draws foreground tunnel arches, floating balloons, boarding animal leap,
  /// confetti particles, gentle snowfall, and biome transition flash.
  static void paintForeground(Canvas canvas, Size size, TrainState state) {
    final theme = TrainBiomeTheme.of(state.biome);
    final railY = railYFor(size);

    _paintTunnelFronts(canvas, size, state, theme, railY);
    _paintBalloons(canvas, size, state, railY);
    _paintBoardingAnim(canvas, size, state, railY);
    _paintPopParticles(canvas, size, state);
    if (theme.hasSnow) {
      _paintSnowfall(canvas, size, state);
    }
    if (state.biomeFlashTimer > 0.0) {
      _paintBiomeFlash(canvas, size, state);
    }
  }

  static void _paintSky(Canvas canvas, Size size, TrainBiomeTheme theme) {
    final skyRect = Offset.zero & size;
    canvas.drawRect(
      skyRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const <double>[0.0, 0.50, 1.0],
          colors: <Color>[
            Color(theme.skyTopArgb),
            Color(theme.skyMidArgb),
            Color(theme.skyBottomArgb),
          ],
        ).createShader(skyRect),
    );
  }

  static void _paintSmilingSun(
    Canvas canvas,
    Size size,
    TrainState state,
    double railY,
  ) {
    final center = Offset(size.width * 0.84, math.min(railY * 0.28, 128.0));
    final radius = (size.shortestSide * 0.068).clamp(32.0, 52.0);

    // Warm atmospheric glow halo.
    canvas.drawCircle(
      center,
      radius * 2.25,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF3A1).withValues(alpha: 0.55),
            const Color(0xFFFFD84A).withValues(alpha: 0.18),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 2.25)),
    );

    // Rotating chunky storybook sunbeams.
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(state.elapsedTime * 0.18);
    final rayPaint = Paint()
      ..color = const Color(0xFFFFE55C).withValues(alpha: 0.92)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = radius * 0.22;
    for (int i = 0; i < 10; i++) {
      final angle = i * (math.pi * 2.0 / 10.0);
      final inner = radius * 1.24;
      final outer = radius * (i.isEven ? 1.62 : 1.46);
      canvas.drawLine(
        Offset(math.cos(angle) * inner, math.sin(angle) * inner),
        Offset(math.cos(angle) * outer, math.sin(angle) * outer),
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
          center: Alignment(-0.25, -0.3),
          colors: <Color>[Color(0xFFFFF59D), Color(0xFFFFC93C)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    // Friendly smiling face.
    final facePaint = Paint()..color = const Color(0xFF7A4700);
    canvas.drawCircle(center.translate(-radius * 0.30, -radius * 0.12), radius * 0.11, facePaint);
    canvas.drawCircle(center.translate(radius * 0.30, -radius * 0.12), radius * 0.11, facePaint);
    canvas.drawCircle(
      center.translate(-radius * 0.34, -radius * 0.16),
      radius * 0.04,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      center.translate(radius * 0.26, -radius * 0.16),
      radius * 0.04,
      Paint()..color = Colors.white,
    );
    final cheekPaint = Paint()..color = const Color(0xFFFF8F66).withValues(alpha: 0.60);
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(-radius * 0.48, radius * 0.12),
        width: radius * 0.28,
        height: radius * 0.16,
      ),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(radius * 0.48, radius * 0.12),
        width: radius * 0.28,
        height: radius * 0.16,
      ),
      cheekPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: center.translate(0, radius * 0.06),
        width: radius * 0.50,
        height: radius * 0.38,
      ),
      0.18,
      math.pi - 0.36,
      false,
      Paint()
        ..color = const Color(0xFF7A4700)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.09
        ..strokeCap = StrokeCap.round,
    );
  }

  static void _paintNightSky(
    Canvas canvas,
    Size size,
    TrainState state,
    double railY,
  ) {
    // Twinkling stars.
    for (int i = 0; i < 48; i++) {
      final fx = ((i * 73 + 19) % 100) / 100.0;
      final fy = ((i * 41 + 11) % 72) / 100.0;
      final twinkle = 0.55 + 0.45 * math.sin(state.elapsedTime * 2.4 + i * 1.7);
      final pt = Offset(fx * size.width, fy * railY * 0.92);
      if (i % 7 == 0) {
        canvas.save();
        canvas.translate(pt.dx, pt.dy);
        canvas.rotate(math.sin(state.elapsedTime * 0.8 + i) * 0.18);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 5.5 + twinkle * 2.8,
          innerRadius: 2.5 + twinkle * 1.2,
          paint: Paint()
            ..color = const Color(0xFFFFF2A6).withValues(alpha: 0.72 + twinkle * 0.26),
        );
        canvas.restore();
      } else {
        canvas.drawCircle(
          pt,
          1.4 + (i % 3) * 0.9 * twinkle,
          Paint()
            ..color = (i.isEven ? Colors.white : const Color(0xFFD6E6FF))
                .withValues(alpha: 0.45 + twinkle * 0.5),
        );
      }
    }

    // Glowing smiling Moon.
    final center = Offset(size.width * 0.82, math.min(railY * 0.30, 128.0));
    final radius = (size.shortestSide * 0.068).clamp(30.0, 50.0);
    canvas.drawCircle(
      center,
      radius * 2.4,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF7C2).withValues(alpha: 0.36),
            const Color(0xFF9FB8FF).withValues(alpha: 0.12),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 2.4)),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.25, -0.3),
          colors: <Color>[Color(0xFFFFFBE0), Color(0xFFEBD98E)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    // Soft moon craters.
    final craterPaint = Paint()..color = const Color(0xFFD8C276).withValues(alpha: 0.35);
    canvas.drawCircle(center.translate(-radius * 0.46, -radius * 0.36), radius * 0.17, craterPaint);
    canvas.drawCircle(center.translate(radius * 0.44, -radius * 0.20), radius * 0.11, craterPaint);
    canvas.drawCircle(center.translate(-radius * 0.20, radius * 0.48), radius * 0.14, craterPaint);

    // Cute sleepy-happy face.
    final faceStroke = Paint()
      ..color = const Color(0xFF544727)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.08
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: center.translate(-radius * 0.28, -radius * 0.04),
        width: radius * 0.26,
        height: radius * 0.18,
      ),
      math.pi * 0.1,
      math.pi * 0.8,
      false,
      faceStroke,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: center.translate(radius * 0.28, -radius * 0.04),
        width: radius * 0.26,
        height: radius * 0.18,
      ),
      math.pi * 0.1,
      math.pi * 0.8,
      false,
      faceStroke,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: center.translate(0, radius * 0.16),
        width: radius * 0.38,
        height: radius * 0.26,
      ),
      0.2,
      math.pi - 0.4,
      false,
      faceStroke,
    );
    final cheek = Paint()..color = const Color(0xFFFFA5BA).withValues(alpha: 0.48);
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(-radius * 0.44, radius * 0.15),
        width: radius * 0.22,
        height: radius * 0.13,
      ),
      cheek,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(radius * 0.44, radius * 0.15),
        width: radius * 0.22,
        height: radius * 0.13,
      ),
      cheek,
    );

    // Warm floating fireflies above the hills.
    for (int i = 0; i < 14; i++) {
      final baseX = ((i * 117.0) - state.distance * 0.24) % (size.width + 120.0);
      final wrappedX = baseX < -60.0 ? baseX + size.width + 120.0 : baseX;
      final fx = wrappedX + math.sin(state.elapsedTime * 1.4 + i) * 18.0;
      final fy = railY -
          42.0 -
          (i % 5) * 34.0 +
          math.cos(state.elapsedTime * 1.8 + i * 1.3) * 14.0;
      final glow = 0.35 + 0.65 * math.sin(state.elapsedTime * 3.5 + i * 2.1).abs();
      canvas.drawCircle(
        Offset(fx, fy),
        10.0,
        Paint()
          ..color = const Color(0xFFFFE675).withValues(alpha: 0.24 * glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
      canvas.drawCircle(
        Offset(fx, fy),
        2.8,
        Paint()..color = const Color(0xFFFFF8B8).withValues(alpha: 0.78 * glow),
      );
    }
  }

  static void _paintClouds(
    Canvas canvas,
    Size size,
    TrainState state,
    TrainBiomeTheme theme,
    double railY,
  ) {
    final span = size.width + 320.0;
    final topColor = theme.isNight
        ? const Color(0xFF474E8F).withValues(alpha: 0.45)
        : theme.biome == TrainBiome.beachBoardwalk
            ? const Color(0xFFFFF6EA).withValues(alpha: 0.94)
            : Colors.white.withValues(alpha: 0.94);
    final bottomColor = theme.isNight
        ? const Color(0xFF282D66).withValues(alpha: 0.40)
        : theme.biome == TrainBiome.beachBoardwalk
            ? const Color(0xFFFFE0BE).withValues(alpha: 0.85)
            : const Color(0xFFD9EEFF).withValues(alpha: 0.86);

    for (int i = 0; i < 6; i++) {
      final rawX = (i * 255.0) -
          (state.distance * 0.08 + state.elapsedTime * (8.0 + (i % 3) * 3.0));
      final x = ((rawX % span) + span) % span - 160.0;
      final y = 52.0 + (i % 3) * math.max(38.0, railY * 0.14);
      final scale = 0.78 + (i % 3) * 0.22;

      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scale);
      final shadow = Paint()..color = bottomColor;
      final puff = Paint()..color = topColor;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-46, 4, 92, 22),
          const Radius.circular(12),
        ),
        shadow,
      );
      canvas.drawCircle(const Offset(-28, 3), 20, puff);
      canvas.drawCircle(const Offset(-2, -12), 26, puff);
      canvas.drawCircle(const Offset(24, -4), 21, puff);
      canvas.drawCircle(const Offset(36, 7), 15, puff);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-46, -2, 92, 22),
          const Radius.circular(11),
        ),
        puff,
      );
      canvas.restore();
    }
  }

  static void _paintHillsAndHorizon(
    Canvas canvas,
    Size size,
    TrainState state,
    TrainBiomeTheme theme,
    double railY,
  ) {
    switch (theme.biome) {
      case TrainBiome.snowyMountain:
        _paintAlpinePeaks(canvas, size, state, theme, railY);
        _paintRollingWaveLayer(
          canvas,
          size,
          scroll: state.distance * 0.30,
          baseY: railY - 40.0,
          amplitude: 28.0,
          frequency: 0.0082,
          phase: 1.4,
          color: Color(theme.nearHillArgb),
        );
      case TrainBiome.beachBoardwalk:
        // Sparkling turquoise ocean strip.
        final oceanTop = railY - 92.0;
        canvas.drawRect(
          Rect.fromLTWH(0, oceanTop, size.width, 98.0),
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Color(theme.farHillArgb),
                Color(theme.nearHillArgb),
              ],
            ).createShader(Rect.fromLTWH(0, oceanTop, size.width, 98.0)),
        );
        // Rolling sparkling wave crests.
        final crestPaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round;
        for (int row = 0; row < 3; row++) {
          final wy = oceanTop + 18.0 + row * 24.0;
          final scroll = state.distance * (0.14 + row * 0.08) +
              state.elapsedTime * (18.0 + row * 8.0);
          for (double wx = -(scroll % 90.0) - 90.0;
              wx < size.width + 90.0;
              wx += 90.0) {
            final path = Path()
              ..moveTo(wx, wy)
              ..quadraticBezierTo(wx + 22.0, wy - 6.0, wx + 44.0, wy);
            canvas.drawPath(path, crestPaint);
          }
        }
        // Soft sandy shore mound.
        _paintRollingWaveLayer(
          canvas,
          size,
          scroll: state.distance * 0.36,
          baseY: railY - 20.0,
          amplitude: 14.0,
          frequency: 0.009,
          phase: 0.5,
          color: const Color(0xFFFFE5A3),
        );
      case TrainBiome.sunnyMeadow:
      case TrainBiome.starryNight:
        _paintRollingWaveLayer(
          canvas,
          size,
          scroll: state.distance * 0.16,
          baseY: railY - 82.0,
          amplitude: 42.0,
          frequency: 0.0056,
          phase: 0.0,
          color: Color(theme.farHillArgb),
        );
        _paintRollingWaveLayer(
          canvas,
          size,
          scroll: state.distance * 0.34,
          baseY: railY - 40.0,
          amplitude: 30.0,
          frequency: 0.0078,
          phase: 2.1,
          color: Color(theme.nearHillArgb),
        );
        if (theme.isNight) {
          // Soft dreamy rim shimmer along near violet candy hills.
          final rimPath = Path();
          for (double x = 0; x <= size.width + 20.0; x += 20.0) {
            final worldX = x + state.distance * 0.34;
            final y = (railY - 40.0) -
                math.sin(worldX * 0.0078 + 2.1) * 30.0 -
                math.sin(worldX * 0.0039) * 10.0;
            if (x == 0) {
              rimPath.moveTo(x, y);
            } else {
              rimPath.lineTo(x, y);
            }
          }
          canvas.drawPath(
            rimPath,
            Paint()
              ..color = const Color(0xFFA78BFF).withValues(alpha: 0.45)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.5,
          );
        }
    }
  }

  static void _paintAlpinePeaks(
    Canvas canvas,
    Size size,
    TrainState state,
    TrainBiomeTheme theme,
    double railY,
  ) {
    const peakSpacing = 240.0;
    final scroll = state.distance * 0.18;
    final offset = scroll % peakSpacing;
    final startIdx = (scroll / peakSpacing).floor() - 1;

    for (int i = 0; i <= (size.width / peakSpacing).ceil() + 3; i++) {
      final peakIdx = startIdx + i;
      final cx = i * peakSpacing - offset;
      final height = 115.0 + ((peakIdx * 37).abs() % 55);
      final halfW = 148.0 + ((peakIdx * 19).abs() % 42);
      final baseY = railY - 10.0;
      final topY = baseY - height;

      final mountain = Path()
        ..moveTo(cx - halfW, baseY)
        ..lineTo(cx, topY)
        ..lineTo(cx + halfW, baseY)
        ..close();
      canvas.drawPath(mountain, Paint()..color = Color(theme.farHillArgb));

      // Shaded right facet for crisp depth.
      final shade = Path()
        ..moveTo(cx, topY)
        ..lineTo(cx + halfW, baseY)
        ..lineTo(cx + halfW * 0.12, baseY)
        ..close();
      canvas.drawPath(
        shade,
        Paint()..color = const Color(0xFF91B6D9).withValues(alpha: 0.55),
      );

      // Rounded scalloped snow cap.
      final capH = height * 0.36;
      final capW = halfW * 0.36;
      final capPath = Path()
        ..moveTo(cx, topY)
        ..lineTo(cx - capW, topY + capH)
        ..quadraticBezierTo(cx - capW * 0.45, topY + capH - 12.0, cx - 2.0, topY + capH + 6.0)
        ..quadraticBezierTo(cx + capW * 0.52, topY + capH - 10.0, cx + capW, topY + capH)
        ..close();
      canvas.drawPath(capPath, Paint()..color = Colors.white);
    }
  }

  static void _paintRollingWaveLayer(
    Canvas canvas,
    Size size, {
    required double scroll,
    required double baseY,
    required double amplitude,
    required double frequency,
    required double phase,
    required Color color,
  }) {
    final path = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width + 20.0; x += 20.0) {
      final wx = x + scroll;
      final y = baseY -
          math.sin(wx * frequency + phase) * amplitude -
          math.sin(wx * frequency * 0.5) * (amplitude * 0.33);
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  static void _paintGround(
    Canvas canvas,
    Size size,
    TrainState state,
    TrainBiomeTheme theme,
    double railY,
  ) {
    final groundTop = railY - 6.0;
    final rect = Rect.fromLTWH(0, groundTop, size.width, size.height - groundTop);
    final baseColor = Color(theme.groundArgb);
    final darkColor = Color.lerp(baseColor, const Color(0xFF182230), 0.22)!;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[baseColor, darkColor],
        ).createShader(rect),
    );

    // Subtle scrolling ground details below the tracks.
    final detailSpacing = 120.0;
    final scroll = state.distance;
    final offset = scroll % detailSpacing;
    final startIdx = (scroll / detailSpacing).floor();

    for (int i = 0; i <= (size.width / detailSpacing).ceil() + 2; i++) {
      final idx = startIdx + i;
      final x = i * detailSpacing - offset;
      final y = railY + 46.0 + ((idx * 29).abs() % 56);
      if (y > size.height - 16.0) continue;

      switch (theme.biome) {
        case TrainBiome.sunnyMeadow:
          // Tiny meadow wildflowers.
          final stem = Paint()
            ..color = const Color(0xFF3A9446)
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round;
          canvas.drawLine(Offset(x, y), Offset(x, y + 10.0), stem);
          final petalColor = idx.isEven
              ? const Color(0xFFFFF176)
              : const Color(0xFFFF9EC4);
          canvas.drawCircle(Offset(x, y), 4.8, Paint()..color = petalColor);
          canvas.drawCircle(Offset(x, y), 2.1, Paint()..color = const Color(0xFFFFA726));
        case TrainBiome.beachBoardwalk:
          // Cute pastel seashells & pebbles.
          canvas.drawOval(
            Rect.fromCenter(center: Offset(x, y), width: 12.0, height: 8.0),
            Paint()
              ..color = idx.isEven
                  ? const Color(0xFFFFCCBC)
                  : const Color(0xFFFFF3E0),
          );
        case TrainBiome.snowyMountain:
          // Soft icy sparkle mounds.
          canvas.drawOval(
            Rect.fromCenter(center: Offset(x, y), width: 42.0, height: 11.0),
            Paint()..color = const Color(0xFFCDE6FA).withValues(alpha: 0.65),
          );
        case TrainBiome.starryNight:
          // Tiny glowing candy dots.
          canvas.drawCircle(
            Offset(x, y),
            3.5,
            Paint()
              ..color = (idx.isEven
                      ? const Color(0xFFB388FF)
                      : const Color(0xFFFF80AB))
                  .withValues(alpha: 0.42),
          );
      }
    }
  }

  static void _paintTrackProps(
    Canvas canvas,
    Size size,
    TrainState state,
    double railY,
  ) {
    for (final prop in state.props) {
      final sx = worldToScreenX(prop.worldX, state.distance, size);
      if (sx < -160.0 || sx > size.width + 160.0) continue;

      final wiggleAngle = prop.wiggleTimer > 0.0
          ? math.sin(prop.wiggleTimer * 28.0) *
              0.14 *
              (prop.wiggleTimer / 0.9).clamp(0.0, 1.0)
          : 0.0;
      final wiggleBounce = prop.wiggleTimer > 0.0
          ? 1.0 + math.sin(prop.wiggleTimer * 22.0) * 0.07
          : 1.0;

      canvas.save();
      canvas.translate(sx, railY - 4.0);
      canvas.rotate(wiggleAngle);
      canvas.scale(prop.scale * wiggleBounce, prop.scale);

      switch (prop.kind) {
        case TrackPropKind.tree:
          _drawMeadowTree(canvas);
        case TrackPropKind.windmill:
          _drawWindmill(canvas, state.elapsedTime);
        case TrackPropKind.palm:
          _drawPalmTree(canvas, state.elapsedTime, prop.worldX);
        case TrackPropKind.lighthouse:
          _drawLighthouse(canvas, state.elapsedTime);
        case TrackPropKind.pine:
          _drawFrostedPine(canvas);
        case TrackPropKind.snowman:
          _drawSnowman(canvas, state.elapsedTime, prop.worldX);
        case TrackPropKind.lollipop:
          _drawLollipopTree(canvas, prop.worldX);
        case TrackPropKind.lamp:
          _drawGlowLamp(canvas, state.elapsedTime);
        case TrackPropKind.flowerPatch:
          _drawFlowerPatch(canvas, state.elapsedTime, prop.worldX);
      }

      canvas.restore();
    }
  }

  static void _drawMeadowTree(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-10, -56, 20, 58),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF8C5A34),
    );
    canvas.drawCircle(const Offset(-22, -64), 26, Paint()..color = const Color(0xFF39A84F));
    canvas.drawCircle(const Offset(22, -62), 25, Paint()..color = const Color(0xFF3EA852));
    canvas.drawCircle(const Offset(0, -86), 31, Paint()..color = const Color(0xFF56CC64));
    canvas.drawCircle(const Offset(-10, -96), 14, Paint()..color = const Color(0xFF86E884));
    // Cute bright red apples.
    final apple = Paint()..color = const Color(0xFFFF595E);
    canvas.drawCircle(const Offset(-18, -68), 4.5, apple);
    canvas.drawCircle(const Offset(16, -70), 4.5, apple);
    canvas.drawCircle(const Offset(4, -92), 4.5, apple);
  }

  static void _drawWindmill(Canvas canvas, double elapsed) {
    final tower = Path()
      ..moveTo(-24, 0)
      ..lineTo(-14, -76)
      ..lineTo(14, -76)
      ..lineTo(24, 0)
      ..close();
    canvas.drawPath(tower, Paint()..color = const Color(0xFFFFF5E1));
    // Cute roof dome.
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, -76), width: 32, height: 28),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFFE65C4B),
    );
    // Little arched door & window.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -24, 14, 24),
        const Radius.circular(7),
      ),
      Paint()..color = const Color(0xFF7D4B28),
    );
    canvas.drawCircle(const Offset(0, -48), 5.5, Paint()..color = const Color(0xFF6CC8F5));

    // Spinning wooden sails.
    canvas.save();
    canvas.translate(0, -72);
    canvas.rotate(elapsed * 1.6);
    for (int i = 0; i < 4; i++) {
      canvas.rotate(math.pi / 2.0);
      canvas.drawLine(
        Offset.zero,
        const Offset(0, -46),
        Paint()
          ..color = const Color(0xFF6D4424)
          ..strokeWidth = 3.5,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(2, -44, 12, 32),
          const Radius.circular(2.5),
        ),
        Paint()..color = const Color(0xFFFFD8A6),
      );
    }
    canvas.drawCircle(Offset.zero, 6, Paint()..color = const Color(0xFFE65C4B));
    canvas.restore();
  }

  static void _drawPalmTree(Canvas canvas, double elapsed, double worldX) {
    final sway = math.sin(elapsed * 1.8 + worldX * 0.02) * 4.0;
    final trunk = Path()
      ..moveTo(-8, 0)
      ..quadraticBezierTo(-18, -48, 4 + sway, -96)
      ..lineTo(14 + sway, -96)
      ..quadraticBezierTo(-4, -48, 8, 0)
      ..close();
    canvas.drawPath(trunk, Paint()..color = const Color(0xFFB37842));

    // Palm fronds radiating from top.
    final crown = Offset(9 + sway, -96);
    final frondPaint = Paint()
      ..color = const Color(0xFF34BD59)
      ..style = PaintingStyle.fill;
    final angles = <double>[-2.7, -2.1, -1.2, -0.5, 0.25];
    for (final a in angles) {
      canvas.save();
      canvas.translate(crown.dx, crown.dy);
      canvas.rotate(a);
      final frond = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(24, -18, 48, 4)
        ..quadraticBezierTo(24, -2, 0, 6)
        ..close();
      canvas.drawPath(frond, frondPaint);
      canvas.restore();
    }
    // Coconuts.
    final coconut = Paint()..color = const Color(0xFF6B4226);
    canvas.drawCircle(crown.translate(-6, 5), 5.5, coconut);
    canvas.drawCircle(crown.translate(5, 7), 5.5, coconut);
  }

  static void _drawLighthouse(Canvas canvas, double elapsed) {
    // Rocky base mound.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -2), width: 64, height: 22),
      Paint()..color = const Color(0xFF8C949E),
    );
    // Rotating warm beam cone behind lantern.
    final beamSweep = math.sin(elapsed * 1.4) * 0.28;
    canvas.save();
    canvas.translate(0, -96);
    canvas.rotate(beamSweep);
    final beam = Path()
      ..moveTo(0, -4)
      ..lineTo(-105, -24)
      ..lineTo(-105, 18)
      ..close();
    canvas.drawPath(
      beam,
      Paint()..color = const Color(0xFFFFF176).withValues(alpha: 0.28),
    );
    canvas.restore();

    // Red-and-white striped tower.
    for (int s = 0; s < 5; s++) {
      final yBot = -4.0 - s * 17.0;
      final yTop = yBot - 17.0;
      final wBot = 24.0 - s * 2.4;
      final wTop = 24.0 - (s + 1) * 2.4;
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
    // Lantern room + dome roof.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-12, -104, 24, 15),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFFF176),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-16, -90, 32, 5),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF2F3E5C),
    );
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, -104), width: 26, height: 22),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFFE6483B),
    );
  }

  static void _drawFrostedPine(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -24, 14, 26),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF7A4D2B),
    );
    final green = Paint()..color = const Color(0xFF2E7D5E);
    final snow = Paint()..color = Colors.white;
    for (int t = 0; t < 3; t++) {
      final yBase = -20.0 - t * 24.0;
      final halfW = 36.0 - t * 8.0;
      final h = 38.0 - t * 4.0;
      final tier = Path()
        ..moveTo(-halfW, yBase)
        ..lineTo(0, yBase - h)
        ..lineTo(halfW, yBase)
        ..close();
      canvas.drawPath(tier, green);
      final cap = Path()
        ..moveTo(-halfW * 0.56, yBase - h * 0.44)
        ..lineTo(0, yBase - h)
        ..lineTo(halfW * 0.56, yBase - h * 0.44)
        ..quadraticBezierTo(0, yBase - h * 0.34, -halfW * 0.56, yBase - h * 0.44)
        ..close();
      canvas.drawPath(cap, snow);
    }
  }

  static void _drawSnowman(Canvas canvas, double elapsed, double worldX) {
    final snow = Paint()..color = Colors.white;
    final rim = Paint()
      ..color = const Color(0xFFCDE3F5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Waving twig arms.
    final wave = math.sin(elapsed * 4.2 + worldX * 0.05) * 10.0;
    final twig = Paint()
      ..color = const Color(0xFF6B4226)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-18, -42), Offset(-36, -56 - wave * 0.5), twig);
    canvas.drawLine(const Offset(18, -42), Offset(38, -56 + wave), twig);

    // Bottom, middle, and head snowballs.
    canvas.drawCircle(const Offset(0, -18), 22, snow);
    canvas.drawCircle(const Offset(0, -18), 22, rim);
    canvas.drawCircle(const Offset(0, -45), 17, snow);
    canvas.drawCircle(const Offset(0, -45), 17, rim);
    canvas.drawCircle(const Offset(0, -68), 13, snow);
    canvas.drawCircle(const Offset(0, -68), 13, rim);

    // Coal buttons.
    final coal = Paint()..color = const Color(0xFF283044);
    canvas.drawCircle(const Offset(0, -48), 2.4, coal);
    canvas.drawCircle(const Offset(0, -39), 2.4, coal);
    canvas.drawCircle(const Offset(0, -20), 2.6, coal);

    // Cozy fluttering red scarf.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-15, -58, 30, 8),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFF5252),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(6, -52, 8, 18 + wave * 0.2),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFF5252),
    );

    // Eyes, carrot nose & rosy cheeks.
    canvas.drawCircle(const Offset(-4.5, -71), 2.0, coal);
    canvas.drawCircle(const Offset(4.5, -71), 2.0, coal);
    final carrot = Path()
      ..moveTo(0, -68)
      ..lineTo(13, -65)
      ..lineTo(0, -63.5)
      ..close();
    canvas.drawPath(carrot, Paint()..color = const Color(0xFFFF8F24));
    canvas.drawCircle(
      const Offset(-7, -65),
      2.5,
      Paint()..color = const Color(0xFFFF9EC4).withValues(alpha: 0.7),
    );

    // Cute top hat with gold ribbon.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-16, -80, 32, 5),
        const Radius.circular(2.5),
      ),
      coal,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-10, -96, 20, 17),
        const Radius.circular(3),
      ),
      coal,
    );
    canvas.drawRect(
      const Rect.fromLTWH(-10, -84, 20, 4),
      Paint()..color = const Color(0xFFFFCA3A),
    );
  }

  static void _drawLollipopTree(Canvas canvas, double worldX) {
    final palette = <Color>[
      const Color(0xFFFF78B4),
      const Color(0xFF7BE8FF),
      const Color(0xFFB388FF),
      const Color(0xFFFFE156),
    ];
    final color = palette[(worldX.abs().floor() ~/ 100) % palette.length];

    // Striped candy stick.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-5, -62, 10, 64),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFFFF5FA),
    );
    // Soft glowing candy halo.
    canvas.drawCircle(
      const Offset(0, -76),
      44,
      Paint()
        ..color = color.withValues(alpha: 0.30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    // Lollipop circle + swirl rings.
    canvas.drawCircle(const Offset(0, -76), 28, Paint()..color = color);
    final swirl = Paint()
      ..color = Colors.white.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(0, -76), radius: 20),
      0.2,
      math.pi * 1.45,
      false,
      swirl,
    );
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(0, -76), radius: 11),
      math.pi * 0.8,
      math.pi * 1.4,
      false,
      swirl,
    );
    canvas.drawCircle(const Offset(0, -76), 3.5, Paint()..color = Colors.white);
  }

  static void _drawGlowLamp(Canvas canvas, double elapsed) {
    final pulse = 0.88 + 0.12 * math.sin(elapsed * 3.2);
    // Warm golden ambient halo.
    canvas.drawCircle(
      const Offset(0, -84),
      48 * pulse,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFE57F).withValues(alpha: 0.55),
            const Color(0xFFFFB74D).withValues(alpha: 0.18),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: const Offset(0, -84), radius: 48 * pulse)),
    );
    // Ornate iron post.
    final post = Paint()
      ..color = const Color(0xFF1F2740)
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(0, 0), const Offset(0, -76), post);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-11, -10, 22, 10),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF283254),
    );
    // Glowing amber glass lantern.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-10, -96, 20, 22),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFFFEA85),
    );
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, -95), width: 26, height: 14),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFF1F2740),
    );
  }

  static void _drawFlowerPatch(Canvas canvas, double elapsed, double worldX) {
    final sway = math.sin(elapsed * 2.5 + worldX * 0.04) * 3.0;
    const xs = <double>[-20, 0, 20];
    const colors = <Color>[
      Color(0xFFFF70A6),
      Color(0xFFFFD54F),
      Color(0xFF9C5CFF),
    ];
    for (int i = 0; i < 3; i++) {
      final h = 24.0 + (i == 1 ? 8.0 : 0.0);
      canvas.drawLine(
        Offset(xs[i], 0),
        Offset(xs[i] + sway, -h),
        Paint()
          ..color = const Color(0xFF3E9C4D)
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        Offset(xs[i] + sway, -h),
        8.5,
        Paint()..color = colors[i],
      );
      canvas.drawCircle(
        Offset(xs[i] + sway, -h),
        3.8,
        Paint()..color = const Color(0xFFFFF59D),
      );
    }
  }

  static void _paintBridges(
    Canvas canvas,
    Size size,
    TrainState state,
    TrainBiomeTheme theme,
    double railY,
  ) {
    for (final bridge in state.bridges) {
      final startX = worldToScreenX(bridge.startX, state.distance, size);
      final endX = worldToScreenX(bridge.endX, state.distance, size);
      if (endX < -80.0 || startX > size.width + 80.0) continue;

      final spanW = endX - startX;
      // Shimmering blue river channel cutting across the lower ground.
      final riverTop = railY + 26.0;
      final riverRect = Rect.fromLTWH(startX - 18.0, riverTop, spanW + 36.0, size.height - riverTop);
      canvas.drawRect(
        riverRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: theme.isNight
                ? const <Color>[Color(0xFF1F4D8C), Color(0xFF122C5C)]
                : const <Color>[Color(0xFF35B8F2), Color(0xFF167BB8)],
          ).createShader(riverRect),
      );

      // Animated shimmering river ripples.
      final ripplePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round;
      for (int row = 0; row < 4; row++) {
        final ry = riverTop + 18.0 + row * 28.0;
        if (ry > size.height - 10.0) break;
        final drift = (state.elapsedTime * (28.0 + row * 6.0)) % 72.0;
        for (double rx = startX + drift - 36.0; rx < endX - 10.0; rx += 72.0) {
          if (rx < startX - 8.0) continue;
          canvas.drawLine(Offset(rx, ry), Offset(rx + 28.0, ry), ripplePaint);
        }
      }

      // Wooden trestle pilings & diagonal cross-bracing.
      final woodDark = Paint()
        ..color = const Color(0xFF6B4124)
        ..strokeWidth = 8.0
        ..strokeCap = StrokeCap.round;
      final woodBrace = Paint()
        ..color = const Color(0xFF945E37)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      const pilingSpacing = 62.0;
      for (double px = startX + 20.0; px <= endX - 16.0; px += pilingSpacing) {
        canvas.drawLine(Offset(px, railY + 12.0), Offset(px, size.height), woodDark);
        // Tiny foam splash where piling enters water.
        canvas.drawOval(
          Rect.fromCenter(center: Offset(px, riverTop + 4.0), width: 20.0, height: 6.0),
          Paint()..color = Colors.white.withValues(alpha: 0.55),
        );
        if (px + pilingSpacing <= endX - 12.0) {
          canvas.drawLine(
            Offset(px, railY + 16.0),
            Offset(px + pilingSpacing, railY + 62.0),
            woodBrace,
          );
          canvas.drawLine(
            Offset(px + pilingSpacing, railY + 16.0),
            Offset(px, railY + 62.0),
            woodBrace,
          );
        }
      }

      // Horizontal deck beam & safety railing behind the rails.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(startX - 8.0, railY + 8.0, spanW + 16.0, 14.0),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFF8C5630),
      );
      canvas.drawLine(
        Offset(startX - 6.0, railY - 22.0),
        Offset(endX + 6.0, railY - 22.0),
        Paint()
          ..color = const Color(0xFFA86A3D)
          ..strokeWidth = 4.0,
      );
      for (double rx = startX; rx <= endX; rx += 32.0) {
        canvas.drawLine(
          Offset(rx, railY - 22.0),
          Offset(rx, railY + 8.0),
          Paint()
            ..color = const Color(0xFF7D4C2A)
            ..strokeWidth = 3.0,
        );
      }
    }
  }

  static void _paintTunnelBacks(
    Canvas canvas,
    Size size,
    TrainState state,
    TrainBiomeTheme theme,
    double railY,
  ) {
    for (final tunnel in state.tunnels) {
      final startX = worldToScreenX(tunnel.startX, state.distance, size);
      final endX = worldToScreenX(tunnel.endX, state.distance, size);
      if (endX < -100.0 || startX > size.width + 100.0) continue;

      final midX = (startX + endX) * 0.5;
      final width = endX - startX;
      // Dark rounded interior arch visible behind the entering/exiting train.
      final darkRect = Rect.fromLTWH(startX, railY - 122.0, width, 128.0);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          darkRect,
          topLeft: const Radius.circular(56),
          topRight: const Radius.circular(56),
        ),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFF0E111F), Color(0xFF20263D)],
          ).createShader(darkRect),
      );

      // Background rounded hill crest silhouette peeking behind the tunnel.
      final hillColor = theme.biome == TrainBiome.snowyMountain
          ? const Color(0xFFD5E9FA)
          : theme.biome == TrainBiome.beachBoardwalk
              ? const Color(0xFFCC9958)
              : theme.isNight
                  ? const Color(0xFF2A2454)
                  : const Color(0xFF47A654);
      final mound = Path()
        ..moveTo(startX - 44.0, railY + 2.0)
        ..quadraticBezierTo(midX, railY - 210.0, endX + 44.0, railY + 2.0)
        ..close();
      canvas.drawPath(mound, Paint()..color = hillColor.withValues(alpha: 0.40));
    }
  }

  static void _paintTunnelFronts(
    Canvas canvas,
    Size size,
    TrainState state,
    TrainBiomeTheme theme,
    double railY,
  ) {
    for (final tunnel in state.tunnels) {
      final startX = worldToScreenX(tunnel.startX, state.distance, size);
      final endX = worldToScreenX(tunnel.endX, state.distance, size);
      if (endX < -100.0 || startX > size.width + 100.0) continue;

      final midX = (startX + endX) * 0.5;
      final hillColor = theme.biome == TrainBiome.snowyMountain
          ? const Color(0xFFEAF5FF)
          : theme.biome == TrainBiome.beachBoardwalk
              ? const Color(0xFFD9A35F)
              : theme.isNight
                  ? const Color(0xFF392F73)
                  : const Color(0xFF4BB85B);
      final stoneColor = theme.isNight
          ? const Color(0xFF514B75)
          : const Color(0xFF8C929C);
      final stoneRim = theme.isNight
          ? const Color(0xFF7B73A8)
          : const Color(0xFFB5BBC4);

      // Front rounded hill shell cleanly covering the train while inside.
      final shell = Path()
        ..moveTo(startX + 4.0, railY + 4.0)
        ..lineTo(startX + 4.0, railY - 122.0)
        ..quadraticBezierTo(midX, railY - 230.0, endX - 4.0, railY - 122.0)
        ..lineTo(endX - 4.0, railY + 4.0)
        ..close();
      canvas.drawPath(shell, Paint()..color = hillColor);

      // Thick stone facade band along the bottom of the tunnel shell.
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(startX + 4.0, railY - 134.0, endX - startX - 8.0, 138.0),
          topLeft: const Radius.circular(36),
          topRight: const Radius.circular(36),
        ),
        Paint()..color = stoneColor,
      );

      // Subtle stone block pattern on the tunnel front face.
      final mortar = Paint()
        ..color = Colors.black.withValues(alpha: 0.14)
        ..strokeWidth = 2.0;
      for (int row = 0; row < 4; row++) {
        final y = railY - 16.0 - row * 28.0;
        canvas.drawLine(Offset(startX + 10.0, y), Offset(endX - 10.0, y), mortar);
      }

      // Highlighted stone arch frames at left entrance & right exit.
      final archPaint = Paint()
        ..color = stoneRim
        ..strokeWidth = 10.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(startX + 4.0, railY + 2.0), Offset(startX + 4.0, railY - 118.0), archPaint);
      canvas.drawLine(Offset(endX - 4.0, railY + 2.0), Offset(endX - 4.0, railY - 118.0), archPaint);

      // Warm fairy lights twinkling along the tunnel top trim!
      for (int i = 0; i < 6; i++) {
        final t = (i + 0.5) / 6.0;
        final lx = startX + 24.0 + (endX - startX - 48.0) * t;
        final ly = railY - 118.0;
        final glow = 0.65 + 0.35 * math.sin(state.elapsedTime * 4.0 + i * 1.1);
        canvas.drawCircle(
          Offset(lx, ly),
          9.0,
          Paint()
            ..color = const Color(0xFFFFE57F).withValues(alpha: 0.42 * glow)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );
        canvas.drawCircle(
          Offset(lx, ly),
          3.8,
          Paint()..color = const Color(0xFFFFF59D),
        );
      }

      // Snow cap or lush turf crowning the tunnel top.
      final cap = Path()
        ..moveTo(startX + 16.0, railY - 134.0)
        ..quadraticBezierTo(midX, railY - 224.0, endX - 16.0, railY - 134.0)
        ..quadraticBezierTo(midX, railY - 148.0, startX + 16.0, railY - 134.0)
        ..close();
      canvas.drawPath(
        cap,
        Paint()
          ..color = theme.hasSnow
              ? Colors.white
              : theme.isNight
                  ? const Color(0xFF564A9E)
                  : const Color(0xFF66D172),
      );

      // Warm headlight beam shining out the right exit when train is inside!
      if (state.inTunnel &&
          state.headlightAmount > 0.10 &&
          state.distance + 80.0 >= tunnel.startX &&
          state.distance - 80.0 <= tunnel.endX) {
        final alpha = 0.36 * state.headlightAmount;
        final beam = Path()
          ..moveTo(endX, railY - 58.0)
          ..lineTo(endX + 190.0, railY - 108.0)
          ..lineTo(endX + 190.0, railY + 2.0)
          ..lineTo(endX, railY - 36.0)
          ..close();
        canvas.drawPath(
          beam,
          Paint()
            ..shader = LinearGradient(
              colors: <Color>[
                const Color(0xFFFFF394).withValues(alpha: alpha),
                Colors.transparent,
              ],
            ).createShader(Rect.fromLTWH(endX, railY - 108.0, 190.0, 110.0)),
        );
      }
    }
  }

  static void _paintTrack(
    Canvas canvas,
    Size size,
    TrainState state,
    double railY,
  ) {
    // Warm gravel ballast bed.
    canvas.drawRect(
      Rect.fromLTWH(0, railY - 4.0, size.width, 28.0),
      Paint()..color = const Color(0xFF7D6B5E),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, railY - 4.0, size.width, 5.0),
      Paint()..color = const Color(0xFF9C8778),
    );

    // Scrolling pebble speckles on ballast.
    const pebbleSpacing = 44.0;
    final pOff = state.distance % pebbleSpacing;
    for (double px = -pOff; px < size.width + pebbleSpacing; px += pebbleSpacing) {
      canvas.drawCircle(
        Offset(px + 8.0, railY + 14.0),
        2.5,
        Paint()..color = const Color(0xFF615044),
      );
      canvas.drawCircle(
        Offset(px + 26.0, railY + 18.0),
        2.0,
        Paint()..color = const Color(0xFFA89688),
      );
    }

    // Wooden sleepers/ties scrolling smoothly by state.distance.
    const tieSpacing = 34.0;
    final tieOffset = state.distance % tieSpacing;
    for (double tx = -tieOffset - tieSpacing;
        tx < size.width + tieSpacing;
        tx += tieSpacing) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(tx, railY + 1.0, 16.0, 12.0),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF6B4226),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(tx + 2.0, railY + 2.0, 12.0, 4.0),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFF945E37),
      );
    }

    // Dual gleaming steel rails.
    canvas.drawRect(
      Rect.fromLTWH(0, railY + 5.0, size.width, 4.5),
      Paint()..color = const Color(0xFF8C99AD),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, railY - 1.5, size.width, 5.5),
      Paint()..color = const Color(0xFFC5D0DE),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, railY - 1.5, size.width, 2.0),
      Paint()..color = Colors.white.withValues(alpha: 0.78),
    );
  }

  static void _paintStation(
    Canvas canvas,
    Size size,
    TrainState state,
    double railY,
  ) {
    final station = state.nextStation;
    if (station == null) return;

    final sx = worldToScreenX(station.worldX, state.distance, size);
    if (sx < -220.0 || sx > size.width + 220.0) return;

    canvas.save();
    canvas.translate(sx, railY);

    // Cozy raised station platform.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-120, -14, 240, 16),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFC48F5A),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-120, -14, 240, 5),
      Paint()..color = const Color(0xFFE0B07B),
    );

    // Cream awning support posts.
    final postPaint = Paint()..color = const Color(0xFFFFF5E1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-98, -118, 12, 106),
        const Radius.circular(4),
      ),
      postPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(86, -118, 12, 106),
        const Radius.circular(4),
      ),
      postPaint,
    );

    // Cute wooden bench.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-76, -34, 48, 8),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF9E6637),
    );
    canvas.drawLine(
      const Offset(-70, -26),
      const Offset(-70, -14),
      Paint()
        ..color = const Color(0xFF6B4226)
        ..strokeWidth = 4.0,
    );
    canvas.drawLine(
      const Offset(-34, -26),
      const Offset(-34, -14),
      Paint()
        ..color = const Color(0xFF6B4226)
        ..strokeWidth = 4.0,
    );

    // Striped awning roof with scalloped bottom valance.
    final roofColor = Color(station.roofColorArgb);
    const roofW = 246.0;
    const stripeCount = 9;
    const stripeW = roofW / stripeCount;
    for (int i = 0; i < stripeCount; i++) {
      final lx = -roofW * 0.5 + i * stripeW;
      final c = i.isEven ? roofColor : const Color(0xFFFFF8EB);
      canvas.drawRect(
        Rect.fromLTWH(lx, -144, stripeW + 0.5, 32),
        Paint()..color = c,
      );
      canvas.drawCircle(
        Offset(lx + stripeW * 0.5, -112),
        stripeW * 0.52,
        Paint()..color = c,
      );
    }

    // Little "STATION" wooden plaque.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-52, -162, 104, 24),
        const Radius.circular(9),
      ),
      Paint()..color = const Color(0xFF2D3E5E),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-52, -162, 104, 24),
        const Radius.circular(9),
      ),
      Paint()
        ..color = const Color(0xFFFFD54F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    _drawCenteredText(
      canvas,
      text: 'STATION',
      center: const Offset(0, -150),
      color: const Color(0xFFFFF6C8),
      fontSize: 12.0,
    );

    // Hanging golden station bell (swings happily when rung!).
    final bellSwing = station.bellRung
        ? math.sin(state.elapsedTime * 16.0) * 0.25
        : 0.0;
    canvas.save();
    canvas.translate(72, -108);
    canvas.rotate(bellSwing);
    final bellPath = Path()
      ..moveTo(-9, 14)
      ..quadraticBezierTo(-8, 0, 0, 0)
      ..quadraticBezierTo(8, 0, 9, 14)
      ..close();
    canvas.drawPath(bellPath, Paint()..color = const Color(0xFFFFCA3A));
    canvas.drawCircle(const Offset(0, 15), 3.0, Paint()..color = const Color(0xFFD68D18));
    canvas.restore();

    // Cute waiting animal bouncing cheerfully on the platform!
    if (!station.boarded) {
      final bounce = math.sin(state.elapsedTime * 5.2).abs() * 10.0;
      canvas.save();
      canvas.translate(6.0, -40.0 - bounce);
      paintAnimalFriend(
        canvas,
        station.waitingAnimal,
        scale: 1.05,
        wavePhase: state.elapsedTime * 7.0,
      );
      canvas.restore();

      // Subtle floating "HOP ON!" prompt pill above the waiting friend.
      final pillBob = math.sin(state.elapsedTime * 4.0) * 4.0;
      final pillCenter = Offset(6.0, -96.0 + pillBob);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: pillCenter, width: 76.0, height: 24.0),
          const Radius.circular(12),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.94),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: pillCenter, width: 76.0, height: 24.0),
          const Radius.circular(12),
        ),
        Paint()
          ..color = roofColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
      _drawCenteredText(
        canvas,
        text: 'HOP ON!',
        center: pillCenter,
        color: roofColor,
        fontSize: 11.5,
      );
    }

    canvas.restore();
  }

  static void _paintBalloons(
    Canvas canvas,
    Size size,
    TrainState state,
    double railY,
  ) {
    for (final balloon in state.balloons) {
      if (balloon.popped) continue;
      final x = worldToScreenX(balloon.worldX, state.distance, size);
      if (x < -80.0 || x > size.width + 80.0) continue;

      final y = railY - balloon.heightAboveRail + math.sin(balloon.bobPhase) * 8.0;
      final color = Color(balloon.colorArgb);

      canvas.save();
      canvas.translate(x, y);

      // Curly dangling string.
      final sway = math.sin(balloon.bobPhase * 1.4) * 6.0;
      final stringPath = Path()
        ..moveTo(0, 22)
        ..quadraticBezierTo(-8 + sway, 38, sway * 0.6, 52)
        ..quadraticBezierTo(8 + sway, 64, -sway * 0.4, 76);
      canvas.drawPath(
        stringPath,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );

      if (balloon.isStar) {
        canvas.drawCircle(
          Offset.zero,
          30.0,
          Paint()
            ..color = color.withValues(alpha: 0.34)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
        );
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 24.0,
          innerRadius: 11.5,
          paint: Paint()..color = color,
        );
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 14.0,
          innerRadius: 6.5,
          paint: Paint()..color = Colors.white.withValues(alpha: 0.55),
        );
      } else {
        // Tied knot.
        final knot = Path()
          ..moveTo(-5, 22)
          ..lineTo(5, 22)
          ..lineTo(0, 27)
          ..close();
        canvas.drawPath(knot, Paint()..color = color);

        // Glossy balloon body.
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 42.0, height: 48.0),
          Paint()..color = color,
        );
        // Cute specular shine oval.
        canvas.save();
        canvas.translate(-9.0, -10.0);
        canvas.rotate(-0.45);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 9.0, height: 15.0),
          Paint()..color = Colors.white.withValues(alpha: 0.55),
        );
        canvas.restore();
      }

      canvas.restore();
    }
  }

  static void _paintBoardingAnim(
    Canvas canvas,
    Size size,
    TrainState state,
    double railY,
  ) {
    final anim = state.boardingAnim;
    if (anim == null) return;

    final t = anim.progress.clamp(0.0, 1.0);
    final startX = worldToScreenX(anim.startWorldX, state.distance, size);
    final startY = railY - 46.0;
    final endX = size.width * 0.50 - 38.0;
    final endY = railY - 56.0;

    final x = startX + (endX - startX) * t;
    final y = startY + (endY - startY) * t - math.sin(t * math.pi) * 140.0;

    // Sparkle trail behind the leaping animal.
    for (int i = 1; i <= 3; i++) {
      final pt = (t - i * 0.08).clamp(0.0, 1.0);
      final tx = startX + (endX - startX) * pt;
      final ty = startY + (endY - startY) * pt - math.sin(pt * math.pi) * 140.0;
      canvas.save();
      canvas.translate(tx, ty);
      WorldObjectsPainter.drawStarShape(
        canvas,
        outerRadius: 9.0 - i * 1.5,
        innerRadius: 4.0 - i * 0.5,
        paint: Paint()
          ..color = const Color(0xFFFFE156).withValues(alpha: 0.8 - i * 0.2),
      );
      canvas.restore();
    }

    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(math.sin(t * math.pi * 2.0) * 0.18);
    paintAnimalFriend(
      canvas,
      anim.animal,
      scale: 1.08 + math.sin(t * math.pi) * 0.12,
      wavePhase: state.elapsedTime * 12.0,
    );
    canvas.restore();
  }

  static void _paintPopParticles(
    Canvas canvas,
    Size size,
    TrainState state,
  ) {
    for (final p in state.popParticles) {
      final alpha = (1.0 - p.progress * 0.9).clamp(0.0, 1.0);
      final x = p.screenXFrac * size.width;
      final y = p.screenYFrac * size.height;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rotation);
      final paint = Paint()..color = Color(p.colorArgb).withValues(alpha: alpha);
      if (p.isStar) {
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: p.size,
          innerRadius: p.size * 0.45,
          paint: paint,
        );
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size * 1.2,
              height: p.size * 0.72,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  static void _paintSnowfall(Canvas canvas, Size size, TrainState state) {
    for (int i = 0; i < 48; i++) {
      final speedY = 38.0 + (i % 5) * 14.0;
      final sway = math.sin(state.elapsedTime * 1.6 + i * 0.9) * 18.0;
      final rawX = (i * 97.0) - state.distance * 0.16 + sway;
      final x = ((rawX % (size.width + 40.0)) + size.width + 40.0) %
              (size.width + 40.0) -
          20.0;
      final rawY = (i * 61.0) + state.elapsedTime * speedY;
      final y = rawY % (size.height + 20.0) - 10.0;
      final radius = 2.0 + (i % 3) * 1.4;
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()..color = Colors.white.withValues(alpha: 0.72),
      );
    }
  }

  static void _paintBiomeFlash(Canvas canvas, Size size, TrainState state) {
    final strength = (state.biomeFlashTimer / 0.65).clamp(0.0, 1.0);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.white.withValues(alpha: strength * 0.34),
    );
  }

  /// Draws an adorable rounded storybook character for any [AnimalFriend].
  static void paintAnimalFriend(
    Canvas canvas,
    AnimalFriend animal, {
    double scale = 1.0,
    double wavePhase = 0.0,
  }) {
    canvas.save();
    canvas.scale(scale);

    final Color headColor;
    final Color bellyOrMuzzleColor;
    switch (animal) {
      case AnimalFriend.bear:
        headColor = const Color(0xFF9C6644);
        bellyOrMuzzleColor = const Color(0xFFE6CCB2);
      case AnimalFriend.bunny:
        headColor = const Color(0xFFFFF5F7);
        bellyOrMuzzleColor = const Color(0xFFFFC2D4);
      case AnimalFriend.fox:
        headColor = const Color(0xFFFF7A30);
        bellyOrMuzzleColor = const Color(0xFFFFF8F0);
      case AnimalFriend.panda:
        headColor = Colors.white;
        bellyOrMuzzleColor = const Color(0xFF282E3A);
      case AnimalFriend.lion:
        headColor = const Color(0xFFFFC94A);
        bellyOrMuzzleColor = const Color(0xFFFFEAB0);
      case AnimalFriend.frog:
        headColor = const Color(0xFF56C958);
        bellyOrMuzzleColor = const Color(0xFFBDF2B8);
      case AnimalFriend.penguin:
        headColor = const Color(0xFF283552);
        bellyOrMuzzleColor = Colors.white;
      case AnimalFriend.kitty:
        headColor = const Color(0xFFFFD1A6);
        bellyOrMuzzleColor = const Color(0xFFFFF2E6);
    }

    // Little waving paw right beside the body.
    final wave = math.sin(wavePhase) * 8.0;
    canvas.drawLine(
      const Offset(13, 8),
      Offset(22, -2 + wave * 0.5),
      Paint()
        ..color = headColor
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round,
    );

    // Chubby rounded torso.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 14), width: 32, height: 24),
      Paint()..color = headColor,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 16), width: 20, height: 15),
      Paint()..color = animal == AnimalFriend.panda ? Colors.white : bellyOrMuzzleColor,
    );

    // Species-specific ears / mane behind the head.
    switch (animal) {
      case AnimalFriend.bear:
        canvas.drawCircle(const Offset(-14, -18), 7.5, Paint()..color = headColor);
        canvas.drawCircle(const Offset(14, -18), 7.5, Paint()..color = headColor);
        canvas.drawCircle(const Offset(-14, -18), 4.0, Paint()..color = bellyOrMuzzleColor);
        canvas.drawCircle(const Offset(14, -18), 4.0, Paint()..color = bellyOrMuzzleColor);
      case AnimalFriend.bunny:
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-8, -28), width: 9.5, height: 24.0),
          Paint()..color = headColor,
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-8, -28), width: 5.0, height: 16.0),
          Paint()..color = bellyOrMuzzleColor,
        );
        canvas.save();
        canvas.translate(9, -20);
        canvas.rotate(0.28);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, -8), width: 9.5, height: 23.0),
          Paint()..color = headColor,
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, -8), width: 5.0, height: 15.0),
          Paint()..color = bellyOrMuzzleColor,
        );
        canvas.restore();
      case AnimalFriend.fox:
      case AnimalFriend.kitty:
        final earColor = animal == AnimalFriend.fox ? const Color(0xFF42281D) : const Color(0xFFFF9EC4);
        for (final side in const <double>[-1.0, 1.0]) {
          final ear = Path()
            ..moveTo(side * 6, -16)
            ..lineTo(side * 16, -30)
            ..lineTo(side * 18, -10)
            ..close();
          canvas.drawPath(ear, Paint()..color = headColor);
          final inner = Path()
            ..moveTo(side * 9, -17)
            ..lineTo(side * 15, -26)
            ..lineTo(side * 15, -13)
            ..close();
          canvas.drawPath(inner, Paint()..color = earColor);
        }
      case AnimalFriend.panda:
        canvas.drawCircle(const Offset(-14, -18), 8.0, Paint()..color = bellyOrMuzzleColor);
        canvas.drawCircle(const Offset(14, -18), 8.0, Paint()..color = bellyOrMuzzleColor);
      case AnimalFriend.lion:
        for (int i = 0; i < 10; i++) {
          final a = i * (math.pi * 2.0 / 10.0);
          canvas.drawCircle(
            Offset(math.cos(a) * 19.0, -4.0 + math.sin(a) * 19.0),
            9.0,
            Paint()..color = const Color(0xFFD97224),
          );
        }
      case AnimalFriend.frog:
        canvas.drawCircle(const Offset(-10, -18), 8.0, Paint()..color = headColor);
        canvas.drawCircle(const Offset(10, -18), 8.0, Paint()..color = headColor);
      case AnimalFriend.penguin:
        break;
    }

    // Main rounded head.
    canvas.drawCircle(const Offset(0, -4), 19.0, Paint()..color = headColor);

    // Inner face patch for fox, penguin, panda eyes, etc.
    if (animal == AnimalFriend.penguin) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, -2), width: 27.0, height: 24.0),
        Paint()..color = Colors.white,
      );
    } else if (animal == AnimalFriend.fox) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 2), width: 28.0, height: 15.0),
        Paint()..color = bellyOrMuzzleColor,
      );
    } else if (animal == AnimalFriend.panda) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(-7, -6), width: 10.5, height: 12.0),
        Paint()..color = bellyOrMuzzleColor,
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(7, -6), width: 10.5, height: 12.0),
        Paint()..color = bellyOrMuzzleColor,
      );
    } else if (animal != AnimalFriend.frog) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 3), width: 17.0, height: 12.0),
        Paint()..color = bellyOrMuzzleColor,
      );
    }

    // Sparkling dark eyes.
    final eyeY = animal == AnimalFriend.frog ? -18.0 : -6.5;
    final eyeX = animal == AnimalFriend.frog ? 10.0 : 7.0;
    final eyeColor = const Color(0xFF1F2433);
    canvas.drawCircle(Offset(-eyeX, eyeY), 2.8, Paint()..color = eyeColor);
    canvas.drawCircle(Offset(eyeX, eyeY), 2.8, Paint()..color = eyeColor);
    canvas.drawCircle(Offset(-eyeX - 0.8, eyeY - 0.9), 1.0, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(eyeX - 0.8, eyeY - 0.9), 1.0, Paint()..color = Colors.white);

    // Rosy cheeks.
    final cheek = Paint()..color = const Color(0xFFFF8FAB).withValues(alpha: 0.55);
    canvas.drawCircle(const Offset(-11, 1), 3.4, cheek);
    canvas.drawCircle(const Offset(11, 1), 3.4, cheek);

    // Cute nose / beak & smile.
    if (animal == AnimalFriend.penguin) {
      final beak = Path()
        ..moveTo(-4.5, -1.5)
        ..lineTo(4.5, -1.5)
        ..lineTo(0, 5.0)
        ..close();
      canvas.drawPath(beak, Paint()..color = const Color(0xFFFF962E));
    } else if (animal != AnimalFriend.frog) {
      final noseColor = animal == AnimalFriend.bunny || animal == AnimalFriend.kitty
          ? const Color(0xFFFF78A8)
          : const Color(0xFF2F2522);
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 0.5), width: 6.5, height: 4.5),
        Paint()..color = noseColor,
      );
      canvas.drawArc(
        Rect.fromCenter(center: const Offset(0, 3.0), width: 11.0, height: 7.0),
        0.15,
        math.pi - 0.3,
        false,
        Paint()
          ..color = const Color(0xFF2F2522)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    } else {
      canvas.drawArc(
        Rect.fromCenter(center: const Offset(0, -1.0), width: 20.0, height: 12.0),
        0.1,
        math.pi - 0.2,
        false,
        Paint()
          ..color = const Color(0xFF1F5420)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.1
          ..strokeCap = StrokeCap.round,
      );
    }

    // Kitty whiskers.
    if (animal == AnimalFriend.kitty) {
      final whisker = Paint()
        ..color = const Color(0xFF6B4C38)
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(-11, 1), const Offset(-20, -1), whisker);
      canvas.drawLine(const Offset(-11, 4), const Offset(-20, 5), whisker);
      canvas.drawLine(const Offset(11, 1), const Offset(20, -1), whisker);
      canvas.drawLine(const Offset(11, 4), const Offset(20, 5), whisker);
    }

    canvas.restore();
  }

  static void _drawCenteredText(
    Canvas canvas, {
    required String text,
    required Offset center,
    required Color color,
    required double fontSize,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.6,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(center.dx - painter.width * 0.5, center.dy - painter.height * 0.5),
    );
  }
}
