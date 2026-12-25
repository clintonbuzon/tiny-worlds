import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/planet_world.dart';
import '../models/rocket_state.dart';

/// Paints planet-aware clouds, flapping birds, striped hot-air balloons,
/// satellites, the friendly waving alien UFO, golden collectible stars, horn
/// sound rings, rainbow bubbles, star fireworks, celebratory confetti, and
/// floating music notes.
class WorldObjectsPainter {
  static void paintBackgroundLayer(Canvas canvas, Size size, RocketState state) {
    final theme = PlanetTheme.of(state.currentPlanet);
    if (theme.hasClouds) {
      _paintClouds(canvas, size, state, theme);
    }
    if (state.currentPlanet == PlanetId.earth) {
      _paintBalloons(canvas, size, state);
    }
    if (theme.hasBirds) {
      _paintBirds(canvas, size, state);
    }
    _paintSatellites(canvas, size, state);
    _paintUfo(canvas, size, state);
    _paintCollectibleStars(canvas, size, state);
  }

  static void paintForegroundParticles(
    Canvas canvas,
    Size size,
    RocketState state,
  ) {
    _paintSoundRings(canvas, size, state);
    _paintBubbles(canvas, size, state);
    _paintFireworks(canvas, size, state);
    _paintConfetti(canvas, size, state);
    _paintMusicNotes(canvas, size, state);
  }

  static double _screenX(double normX, Size size) =>
      size.width * (0.5 + normX * 0.5);

  static void _paintClouds(
    Canvas canvas,
    Size size,
    RocketState state,
    PlanetTheme theme,
  ) {
    for (int i = 0; i < state.clouds.length; i++) {
      final c = state.clouds[i];
      final y = RocketState.worldToScreenY(
        objectAltitude: c.altitude,
        cameraAltitude: state.altitude,
        viewportHeight: size.height,
      );
      if (y < -90 || y > size.height + 90) continue;

      final x = _screenX(c.x, size);
      final puffBoost =
          c.puffTimer > 0 ? 1.0 + math.sin(c.puffTimer * 12) * 0.14 : 1.0;
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(c.scale * puffBoost);

      final Color topColor;
      final Color bottomColor;
      switch (theme.id) {
        case PlanetId.venus:
          topColor = const Color(0xFFFFEFC7).withValues(alpha: 0.90);
          bottomColor = const Color(0xFFF2B66D).withValues(alpha: 0.82);
        case PlanetId.mars:
          topColor = const Color(0xFFFFDFC7).withValues(alpha: 0.86);
          bottomColor = const Color(0xFFEBAC8A).withValues(alpha: 0.78);
        case PlanetId.jupiter:
          topColor = (i.isEven
                  ? const Color(0xFFFFE6CC)
                  : const Color(0xFFFFD3AE))
              .withValues(alpha: 0.90);
          bottomColor = (i.isEven
                  ? const Color(0xFFD98B62)
                  : const Color(0xFFC46D5E))
              .withValues(alpha: 0.82);
        case PlanetId.saturn:
          topColor = (i.isEven
                  ? const Color(0xFFFFE6F0)
                  : const Color(0xFFFFEBD2))
              .withValues(alpha: 0.90);
          bottomColor = (i.isEven
                  ? const Color(0xFFDAB8FF)
                  : const Color(0xFFFFC8A2))
              .withValues(alpha: 0.82);
        case PlanetId.uranus:
          topColor = (i.isEven
                  ? const Color(0xFFE6FFFF)
                  : const Color(0xFFCFFAF8))
              .withValues(alpha: 0.88);
          bottomColor = const Color(0xFF83DCE3).withValues(alpha: 0.78);
        case PlanetId.neptune:
          topColor = (i.isEven
                  ? const Color(0xFFB8E1FF)
                  : const Color(0xFF9AC5FF))
              .withValues(alpha: 0.86);
          bottomColor = const Color(0xFF3E78E8).withValues(alpha: 0.80);
        case PlanetId.mercury:
        case PlanetId.earth:
        case PlanetId.moon:
          topColor = Colors.white.withValues(alpha: 0.96);
          bottomColor = const Color(0xFFD6EEFF).withValues(alpha: 0.9);
      }

      // Soft bottom cloud tint.
      final shadow = Paint()..color = bottomColor;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-46, 2, 92, 24),
          const Radius.circular(14),
        ),
        shadow,
      );
      final puff = Paint()..color = topColor;
      canvas.drawCircle(const Offset(-28, 4), 20, puff);
      canvas.drawCircle(const Offset(-4, -10), 26, puff);
      canvas.drawCircle(const Offset(24, -4), 22, puff);
      canvas.drawCircle(const Offset(36, 7), 16, puff);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-46, -2, 92, 24),
          const Radius.circular(12),
        ),
        puff,
      );
      canvas.restore();
    }
  }

  static void _paintBalloons(Canvas canvas, Size size, RocketState state) {
    for (final bal in state.balloons) {
      final y = RocketState.worldToScreenY(
            objectAltitude: bal.altitude,
            cameraAltitude: state.altitude,
            viewportHeight: size.height,
          ) +
          math.sin(bal.bobPhase) * 8.0;
      if (y < -120 || y > size.height + 120) continue;

      final x = _screenX(bal.x, size);
      canvas.save();
      canvas.translate(x, y);

      // Ropes.
      final rope = Paint()
        ..color = const Color(0xFF8D6E63)
        ..strokeWidth = 1.6;
      canvas.drawLine(const Offset(-10, 24), const Offset(-7, 40), rope);
      canvas.drawLine(const Offset(10, 24), const Offset(7, 40), rope);

      // Wicker basket.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-10, 38, 20, 14),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFFC28E56),
      );

      // Balloon envelope.
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, -4), width: 52, height: 58),
        Paint()..color = Color(bal.primaryColorArgb),
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, -4), width: 24, height: 56),
        Paint()..color = Color(bal.stripeColorArgb),
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(-12, -16), width: 12, height: 18),
        Paint()..color = Colors.white.withValues(alpha: 0.35),
      );
      canvas.restore();
    }
  }

  static void _paintBirds(Canvas canvas, Size size, RocketState state) {
    for (final b in state.birds) {
      final y = RocketState.worldToScreenY(
            objectAltitude: b.altitude,
            cameraAltitude: state.altitude,
            viewportHeight: size.height,
          ) +
          (b.wiggleTimer > 0 ? math.sin(b.wiggleTimer * 35) * 6 : 0);
      if (y < -60 || y > size.height + 60) continue;

      final x = _screenX(b.x, size);
      final flap = math.sin(b.wingPhase) * 9.0;
      final facingRight = b.speed >= 0;

      canvas.save();
      canvas.translate(x, y);
      if (!facingRight) canvas.scale(-1, 1);

      final wingPaint = Paint()
        ..color = Color(b.colorArgb)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final wings = Path()
        ..moveTo(-16, -flap)
        ..quadraticBezierTo(-8, -8 - flap * 0.4, 0, 2)
        ..quadraticBezierTo(8, -8 - flap * 0.4, 16, -flap);
      canvas.drawPath(wings, wingPaint);
      canvas.drawCircle(Offset.zero, 5, Paint()..color = Color(b.colorArgb));
      canvas.restore();
    }
  }

  static void _paintSatellites(Canvas canvas, Size size, RocketState state) {
    for (final sat in state.satellites) {
      final y = RocketState.worldToScreenY(
        objectAltitude: sat.altitude,
        cameraAltitude: state.altitude,
        viewportHeight: size.height,
      );
      if (y < -80 || y > size.height + 80) continue;

      final x = _screenX(sat.x, size);
      final wobble = math.sin(sat.phase) * 0.14 +
          (sat.flashTimer > 0 ? math.sin(sat.flashTimer * 28) * 0.28 : 0);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(wobble);

      // Solar panel wings.
      final panelPaint = Paint()..color = const Color(0xFF2B6EF2);
      final framePaint = Paint()
        ..color = const Color(0xFFD6E6FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      for (final side in [-1.0, 1.0]) {
        final rect =
            Rect.fromCenter(center: Offset(side * 34, 0), width: 34, height: 18);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(3)),
          panelPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(3)),
          framePaint,
        );
        canvas.drawLine(
          Offset(side * 28, -9),
          Offset(side * 28, 9),
          framePaint,
        );
        canvas.drawLine(
          Offset(side * 40, -9),
          Offset(side * 40, 9),
          framePaint,
        );
      }

      // Central golden satellite cube.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 26, height: 22),
          const Radius.circular(6),
        ),
        Paint()..color = const Color(0xFFFFD54F),
      );
      // Cute antenna & blinking light.
      canvas.drawLine(
        const Offset(0, -11),
        const Offset(0, -24),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2.5,
      );
      final glow = sat.flashTimer > 0 || math.sin(sat.phase * 2) > 0.2;
      canvas.drawCircle(
        const Offset(0, -26),
        glow ? 5.5 : 3.5,
        Paint()
          ..color = glow ? const Color(0xFF7BFFCA) : const Color(0xFFFF6E61),
      );
      canvas.restore();
    }
  }

  static void _paintUfo(Canvas canvas, Size size, RocketState state) {
    final ufo = state.ufo;
    final y = RocketState.worldToScreenY(
          objectAltitude: ufo.altitude,
          cameraAltitude: state.altitude,
          viewportHeight: size.height,
        ) +
        math.sin(ufo.bobPhase) * 9.0;
    if (y < -120 || y > size.height + 120) return;

    final x = _screenX(ufo.x, size);
    canvas.save();
    canvas.translate(x, y);

    // Rainbow tractor beam when tapped or honked!
    if (ufo.beamTimer > 0) {
      final beamAlpha = (ufo.beamTimer.clamp(0.0, 1.0)) * 0.45;
      final beamPath = Path()
        ..moveTo(-22, 12)
        ..lineTo(22, 12)
        ..lineTo(54, 125)
        ..lineTo(-54, 125)
        ..close();
      canvas.drawPath(
        beamPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF80FFD4).withValues(alpha: beamAlpha),
              const Color(0xFFFFE156).withValues(alpha: beamAlpha * 0.7),
              Colors.transparent,
            ],
          ).createShader(const Rect.fromLTWH(-54, 12, 108, 113)),
      );
    }

    final spinWobble = ufo.spinTimer > 0
        ? math.sin(ufo.spinTimer * 18) * 0.25
        : math.sin(ufo.bobPhase * 0.8) * 0.05;
    canvas.rotate(spinWobble);

    // Glass dome.
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, -4), width: 46, height: 42),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFF9DF2FF).withValues(alpha: 0.85),
    );

    // Cute waving green alien inside dome.
    canvas.drawCircle(
      const Offset(0, -10),
      11,
      Paint()..color = const Color(0xFF69F069),
    );
    // Alien antennae.
    final ant = Paint()
      ..color = const Color(0xFF69F069)
      ..strokeWidth = 2.2;
    canvas.drawLine(const Offset(-5, -18), const Offset(-8, -26), ant);
    canvas.drawLine(const Offset(5, -18), const Offset(8, -26), ant);
    canvas.drawCircle(
      const Offset(-8, -26),
      2.5,
      Paint()..color = const Color(0xFF69F069),
    );
    canvas.drawCircle(
      const Offset(8, -26),
      2.5,
      Paint()..color = const Color(0xFF69F069),
    );
    // Waving little arm.
    final wave = math.sin(state.elapsedTime * 8.0) * 6.0;
    canvas.drawLine(
      const Offset(9, -8),
      Offset(17, -14 + wave),
      Paint()
        ..color = const Color(0xFF69F069)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    // Alien eyes & smile.
    canvas.drawCircle(
      const Offset(-4, -11),
      2.2,
      Paint()..color = const Color(0xFF1A2A1A),
    );
    canvas.drawCircle(
      const Offset(4, -11),
      2.2,
      Paint()..color = const Color(0xFF1A2A1A),
    );
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, -7), width: 8, height: 5),
      0.1,
      math.pi - 0.2,
      false,
      Paint()
        ..color = const Color(0xFF1A2A1A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Saucer body.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 4), width: 84, height: 26),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB8C7E0), Color(0xFF6B7C9E)],
        ).createShader(const Rect.fromLTWH(-42, -9, 84, 26)),
    );

    // Colorful blinking rim lights.
    const lightColors = <Color>[
      Color(0xFFFF6E61),
      Color(0xFFFFE156),
      Color(0xFF69F0AE),
      Color(0xFF64D8FF),
      Color(0xFFE08BFF),
    ];
    for (int i = 0; i < 5; i++) {
      final lx = -26.0 + i * 13.0;
      final pulse =
          math.sin(state.elapsedTime * 7.0 + i * 1.1) > -0.2 ? 1.0 : 0.45;
      canvas.drawCircle(
        Offset(lx, 6),
        3.6,
        Paint()..color = lightColors[i].withValues(alpha: pulse),
      );
    }

    canvas.restore();
  }

  static void _paintCollectibleStars(
    Canvas canvas,
    Size size,
    RocketState state,
  ) {
    for (final star in state.collectibleStars) {
      if (star.collected && star.collectAnim >= 1.0) continue;

      final y = RocketState.worldToScreenY(
        objectAltitude: star.altitude,
        cameraAltitude: state.altitude,
        viewportHeight: size.height,
      );
      if (y < -60 || y > size.height + 60) continue;

      final x = _screenX(star.x, size);
      final twinkle = 0.92 + 0.14 * math.sin(star.twinklePhase);
      final scale = star.collected
          ? (1.0 + star.collectAnim * 0.9) * twinkle
          : twinkle;
      final alpha =
          star.collected ? (1.0 - star.collectAnim).clamp(0.0, 1.0) : 1.0;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(math.sin(star.twinklePhase * 0.6) * 0.18);
      canvas.scale(scale);

      // Golden glow halo.
      canvas.drawCircle(
        Offset.zero,
        22,
        Paint()
          ..color = const Color(0xFFFFE156).withValues(alpha: 0.36 * alpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );

      drawStarShape(
        canvas,
        outerRadius: 17,
        innerRadius: 8,
        paint: Paint()..color = const Color(0xFFFFDC4A).withValues(alpha: alpha),
      );
      drawStarShape(
        canvas,
        outerRadius: 10,
        innerRadius: 4.8,
        paint: Paint()..color = const Color(0xFFFFF8C4).withValues(alpha: alpha),
      );
      canvas.restore();
    }
  }

  static void _paintSoundRings(Canvas canvas, Size size, RocketState state) {
    for (final ring in state.soundRings) {
      if (ring.age < 0) continue;
      final x = _screenX(ring.x, size);
      final y = RocketState.worldToScreenY(
        objectAltitude: ring.altitude,
        cameraAltitude: state.altitude,
        viewportHeight: size.height,
      );
      final r = 24.0 + ring.progress * 115.0;
      final alpha = (1.0 - ring.progress).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()
          ..color = Color(ring.colorArgb).withValues(alpha: alpha * 0.78)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6.0 * alpha + 1.5,
      );
    }
  }

  static void _paintBubbles(Canvas canvas, Size size, RocketState state) {
    for (final b in state.bubbles) {
      final x = _screenX(b.x, size);
      final y = RocketState.worldToScreenY(
        objectAltitude: b.altitude,
        cameraAltitude: state.altitude,
        viewportHeight: size.height,
      );
      final alpha = (1.0 - b.progress).clamp(0.0, 1.0);
      final p = Offset(x, y);
      canvas.drawCircle(
        p,
        b.radius,
        Paint()..color = Color(b.colorArgb).withValues(alpha: 0.32 * alpha),
      );
      canvas.drawCircle(
        p,
        b.radius,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.75 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      canvas.drawCircle(
        p.translate(-b.radius * 0.32, -b.radius * 0.32),
        b.radius * 0.25,
        Paint()..color = Colors.white.withValues(alpha: 0.85 * alpha),
      );
    }
  }

  static void _paintFireworks(Canvas canvas, Size size, RocketState state) {
    for (final fw in state.fireworkParticles) {
      final x = _screenX(fw.x, size);
      final y = fw.yFraction * size.height;
      final fade = (1.0 - fw.progress).clamp(0.0, 1.0);
      final color = Color(fw.colorArgb);

      canvas.save();
      canvas.translate(x, y);

      // Soft halo glow behind burst particle.
      canvas.drawCircle(
        Offset.zero,
        fw.size * 1.9,
        Paint()
          ..color = color.withValues(alpha: 0.44 * fade)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );

      // Tiny sparkling trail dot behind motion.
      canvas.drawCircle(
        Offset(-fw.vx * 18.0, -fw.vy * 18.0),
        fw.size * 0.32 * fade,
        Paint()..color = color.withValues(alpha: 0.55 * fade),
      );

      if (fw.isStar) {
        canvas.rotate(fw.age * 4.5);
        drawStarShape(
          canvas,
          outerRadius: fw.size * 1.15,
          innerRadius: fw.size * 0.52,
          paint: Paint()..color = color.withValues(alpha: fade),
        );
        drawStarShape(
          canvas,
          outerRadius: fw.size * 0.55,
          innerRadius: fw.size * 0.24,
          paint: Paint()..color = Colors.white.withValues(alpha: 0.9 * fade),
        );
      } else {
        canvas.drawCircle(
          Offset.zero,
          fw.size * 0.68,
          Paint()..color = color.withValues(alpha: fade),
        );
        canvas.drawCircle(
          Offset.zero,
          fw.size * 0.30,
          Paint()..color = Colors.white.withValues(alpha: 0.92 * fade),
        );
      }

      canvas.restore();
    }
  }

  static void _paintConfetti(Canvas canvas, Size size, RocketState state) {
    for (final c in state.confetti) {
      final x = _screenX(c.x, size);
      final y = c.yFraction * size.height;
      final alpha = (1.0 - c.progress * 0.85).clamp(0.0, 1.0);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(c.rotation);
      final paint = Paint()..color = Color(c.colorArgb).withValues(alpha: alpha);
      if (c.isStar) {
        drawStarShape(
          canvas,
          outerRadius: c.width * 0.85,
          innerRadius: c.width * 0.4,
          paint: paint,
        );
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: c.width,
              height: c.height,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  static void _paintMusicNotes(Canvas canvas, Size size, RocketState state) {
    for (final n in state.musicNotes) {
      final x = _screenX(n.x, size);
      final y = n.yFraction * size.height;
      final alpha = (1.0 - n.progress * 0.88).clamp(0.0, 1.0);
      final popScale = n.age < 0.14
          ? 0.5 + (n.age / 0.14) * 0.6
          : 1.0 + math.sin(n.age * 6.0 + n.wavePhase) * 0.08;
      final tilt = math.sin(n.age * 5.0 + n.wavePhase) * 0.16;
      final noteColor = Color(n.colorArgb).withValues(alpha: alpha);
      final outlineColor = Colors.white.withValues(alpha: 0.95 * alpha);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(tilt);
      canvas.scale(popScale);

      // Soft bright glow halo so notes pop against bright sky or dark space.
      canvas.drawCircle(
        Offset.zero,
        16,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.30 * alpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );

      if (n.doubleNote) {
        // White outline pass for double beamed eighth notes.
        _drawDoubleNote(
          canvas,
          color: outlineColor,
          extraRadius: 3.0,
          extraStroke: 5.2,
        );
        // Colorful inner note pass.
        _drawDoubleNote(
          canvas,
          color: noteColor,
          extraRadius: 0.0,
          extraStroke: 0.0,
        );
      } else {
        // White outline pass for single eighth note.
        _drawSingleNote(
          canvas,
          color: outlineColor,
          extraRadius: 3.0,
          extraStroke: 5.2,
        );
        // Colorful inner note pass.
        _drawSingleNote(
          canvas,
          color: noteColor,
          extraRadius: 0.0,
          extraStroke: 0.0,
        );
      }

      canvas.restore();
    }
  }

  static void _drawSingleNote(
    Canvas canvas, {
    required Color color,
    required double extraRadius,
    required double extraStroke,
  }) {
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6 + extraStroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Oval tilted note head.
    canvas.save();
    canvas.translate(-4, 7);
    canvas.rotate(-0.35);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: 12.5 + extraRadius * 2,
        height: 9.2 + extraRadius * 2,
      ),
      fill,
    );
    canvas.restore();

    // Stem + bouncy curved flag.
    final stemPath = Path()
      ..moveTo(1.5, 5.5)
      ..lineTo(1.5, -13.0)
      ..quadraticBezierTo(11.5, -9.0, 9.5, 0.5);
    canvas.drawPath(stemPath, stroke);
  }

  static void _drawDoubleNote(
    Canvas canvas, {
    required Color color,
    required double extraRadius,
    required double extraStroke,
  }) {
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4 + extraStroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Left and right tilted note heads.
    for (final center in const <Offset>[Offset(-9.5, 8.5), Offset(6.5, 6.0)]) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(-0.35);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: 11.2 + extraRadius * 2,
          height: 8.4 + extraRadius * 2,
        ),
        fill,
      );
      canvas.restore();
    }

    // Dual stems + bold top beam.
    canvas.drawLine(const Offset(-4.5, 7.0), const Offset(-4.5, -10.5), stroke);
    canvas.drawLine(const Offset(11.5, 4.5), const Offset(11.5, -13.0), stroke);

    final beam = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.4 + extraStroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-4.5, -10.5), const Offset(11.5, -13.0), beam);
  }

  /// Helper to draw a crisp 5-point cartoon star centered at origin.
  static void drawStarShape(
    Canvas canvas, {
    required double outerRadius,
    required double innerRadius,
    required Paint paint,
  }) {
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
    canvas.drawPath(path, paint);
  }
}
