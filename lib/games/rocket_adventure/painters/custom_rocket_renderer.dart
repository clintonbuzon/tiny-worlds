import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/rocket_design.dart';
import '../models/rocket_phase.dart';
import 'world_objects_painter.dart';

/// Shared storybook vector renderer for customizable rockets across the Hangar
/// creator, thumbnail grid, and in-flight Rocket Adventure canvas.
///
/// Follows the canonical rocket coordinate frame around `(0, 0)`:
/// nose tip `~ -68`, fuselage `-68..+50`, half-width `~ ±32`, nozzle bottom
/// `~ +56`, and astronaut porthole at `Offset(0, -4)` with radius `21`.
class CustomRocketRenderer {
  const CustomRocketRenderer._();

  static const Offset _portholeCenter = Offset(0, -4);

  static const List<Color> _rainbowColors = <Color>[
    Color(0xFFFF595E),
    Color(0xFFFF924C),
    Color(0xFFFFCA3A),
    Color(0xFF8AC926),
    Color(0xFF1982C4),
    Color(0xFF9B5DE5),
  ];

  static const List<Color> _auraPalette = <Color>[
    Color(0xFF64E3FF),
    Color(0xFFFF85C0),
    Color(0xFFFFE156),
    Color(0xFF69F0AE),
    Color(0xFFC38BFF),
  ];

  static Path _fuselagePath() {
    return Path()
      ..moveTo(0, -68)
      ..cubicTo(24, -46, 34, -8, 32, 34)
      ..quadraticBezierTo(30, 50, 16, 50)
      ..lineTo(-16, 50)
      ..quadraticBezierTo(-30, 50, -32, 34)
      ..cubicTo(-34, -8, -24, -46, 0, -68)
      ..close();
  }

  /// Paints the complete custom rocket centered at `(0, 0)` on [canvas].
  static void paintRocket(
    Canvas canvas, {
    required RocketDesign design,
    required AstronautMood mood,
    required double elapsedTime,
    bool showFlame = true,
    bool turbo = false,
    bool gentleFlame = false,
    int magicAuraIndex = 0,
    double colorFlashTimer = 0.0,
  }) {
    final noseIdx = design.noseIndex.clamp(0, 9);
    final bodyIdx = design.bodyIndex.clamp(0, 9);
    final finsIdx = design.finsIndex.clamp(0, 9);
    final fireIdx = design.fireIndex.clamp(0, 9);

    // 1. Optional shimmering bubble-shield halo behind the rocket.
    if (magicAuraIndex > 0) {
      _paintMagicAuraBack(canvas, magicAuraIndex, elapsedTime);
    }

    // 2. Animated exhaust / fire effect behind the nozzle.
    if (showFlame) {
      _paintFireEffect(
        canvas,
        fireIdx,
        elapsedTime,
        turbo: turbo,
        gentleFlame: gentleFlame,
      );
    }

    // 3. Back layer of selected fins / wings / pods / ring.
    _paintFinsBack(canvas, finsIdx, elapsedTime);

    // 4. Metallic thruster nozzle.
    _paintNozzle(canvas);

    // 5. Rounded fuselage body pattern + nose base clipped cleanly to bodyPath.
    final bodyPath = _fuselagePath();
    canvas.save();
    canvas.clipPath(bodyPath);
    _paintBodyPattern(canvas, bodyIdx, elapsedTime);
    _paintNoseClippedBase(canvas, noseIdx);
    // Subtle universal 3D cylindrical rim shadow on right & highlight on left.
    canvas.drawRect(
      const Rect.fromLTWH(-36, -72, 72, 126),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.white.withValues(alpha: 0.22),
            Colors.transparent,
            Colors.transparent,
            const Color(0xFF101935).withValues(alpha: 0.22),
          ],
          stops: const [0.0, 0.28, 0.72, 1.0],
        ).createShader(const Rect.fromLTWH(-36, -72, 72, 126)),
    );
    canvas.restore();

    // Soft crisp fuselage outline.
    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = const Color(0xFF1F2B44).withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // 6. Front fin overlaps (classic center fin or Saturn ring front arc).
    _paintFinsFront(canvas, finsIdx, elapsedTime);

    // 7. Outer nose topper elements (crown, unicorn horn, shark fin, dome, etc.).
    _paintNoseTopper(canvas, noseIdx, elapsedTime);

    // 8. Gloss specular highlight pill along upper-left fuselage.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-17, -30), width: 6, height: 18),
      Paint()..color = Colors.white.withValues(alpha: 0.42),
    );

    // 9. Big glass porthole with expressive smiling astronaut.
    _paintPortholeAndAstronaut(canvas, mood, elapsedTime);

    // 10. Subtle front glint for active bubble shield aura.
    if (magicAuraIndex > 0) {
      _paintMagicAuraFront(canvas, magicAuraIndex, elapsedTime);
    }

    // 11. Expanding sparkle ring when changing parts or pressing Surprise.
    if (colorFlashTimer > 0) {
      _paintColorFlashBurst(canvas, colorFlashTimer);
    }
  }

  /// Paints a bold, unmistakable mini icon of a single part option inside [size].
  static void paintPartThumbnail(
    Canvas canvas,
    Size size, {
    required RocketPartArea area,
    required int index,
    required double elapsedTime,
  }) {
    final safeIdx = index.clamp(0, 9);
    final side = math.min(size.width, size.height);
    if (side <= 0) return;

    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.5);

    switch (area) {
      case RocketPartArea.nose:
        final s = side / 82.0;
        canvas.scale(s);
        canvas.translate(0, 50);
        // Compact fuselage collar preview underneath so toppers feel anchored.
        final stub = Path()
          ..moveTo(0, -68)
          ..cubicTo(24, -46, 30, -24, 30, -20)
          ..lineTo(-30, -20)
          ..cubicTo(-30, -24, -24, -46, 0, -68)
          ..close();
        canvas.save();
        canvas.clipPath(stub);
        canvas.drawRect(
          const Rect.fromLTWH(-34, -70, 68, 52),
          Paint()..color = const Color(0xFFFFF4DC),
        );
        _paintNoseClippedBase(canvas, safeIdx);
        canvas.restore();
        canvas.drawPath(
          stub,
          Paint()
            ..color = const Color(0xFF1F2B44).withValues(alpha: 0.28)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        _paintNoseTopper(canvas, safeIdx, elapsedTime);
        break;

      case RocketPartArea.body:
        final s = side / 122.0;
        canvas.scale(s);
        canvas.translate(0, 6);
        final oval = _fuselagePath();
        canvas.save();
        canvas.clipPath(oval);
        _paintBodyPattern(canvas, safeIdx, elapsedTime);
        canvas.drawRect(
          const Rect.fromLTWH(-36, -72, 72, 126),
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Colors.white.withValues(alpha: 0.22),
                Colors.transparent,
                const Color(0xFF101935).withValues(alpha: 0.20),
              ],
            ).createShader(const Rect.fromLTWH(-36, -72, 72, 126)),
        );
        canvas.restore();
        canvas.drawPath(
          oval,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
        break;

      case RocketPartArea.fins:
        final s = side / 138.0;
        canvas.scale(s);
        canvas.translate(0, -14);
        _paintFinsBack(canvas, safeIdx, elapsedTime);
        // Subtle neutral silhouette body so the colorful fins pop.
        final silhouette = _fuselagePath();
        canvas.drawPath(
          silhouette,
          Paint()..color = const Color(0xFF47587A),
        );
        canvas.drawPath(
          silhouette,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        _paintFinsFront(canvas, safeIdx, elapsedTime);
        break;

      case RocketPartArea.fire:
        final s = side / 106.0;
        canvas.scale(s);
        canvas.translate(0, -82);
        // Compact nozzle stub at top edge.
        final stubNozzle = Path()
          ..moveTo(-14, 42)
          ..lineTo(14, 42)
          ..lineTo(20, 56)
          ..lineTo(-20, 56)
          ..close();
        _paintFireEffect(
          canvas,
          safeIdx,
          elapsedTime,
          turbo: false,
          gentleFlame: false,
        );
        canvas.drawPath(stubNozzle, Paint()..color = const Color(0xFF7B8CA8));
        canvas.drawLine(
          const Offset(-16, 52),
          const Offset(16, 52),
          Paint()
            ..color = const Color(0xFFB8C7E0)
            ..strokeWidth = 2.5,
        );
        break;
    }

    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // Magic aura shield & selection sparkle burst
  // ---------------------------------------------------------------------------

  static void _paintMagicAuraBack(Canvas canvas, int auraIndex, double t) {
    final color = _auraPalette[(auraIndex - 1) % _auraPalette.length];
    final pulse = 1.0 + math.sin(t * 5.0) * 0.045;
    final radius = 84.0 * pulse;

    canvas.drawCircle(
      const Offset(0, 0),
      radius,
      Paint()
        ..color = color.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.drawCircle(
      const Offset(0, 0),
      radius * 0.88,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: 0.04),
            color.withValues(alpha: 0.24),
          ],
          stops: const [0.55, 1.0],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius * 0.88)),
    );
    canvas.drawCircle(
      const Offset(0, 0),
      radius * 0.88,
      Paint()
        ..color = color.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );

    // 4 tiny orbiting star sparkles along the aura rim.
    for (int i = 0; i < 4; i++) {
      final angle = t * 1.4 + i * (math.pi / 2);
      final sx = math.cos(angle) * radius * 0.90;
      final sy = math.sin(angle) * radius * 0.90;
      canvas.save();
      canvas.translate(sx, sy);
      canvas.rotate(t * 3.0 + i);
      WorldObjectsPainter.drawStarShape(
        canvas,
        outerRadius: 6.5,
        innerRadius: 2.8,
        paint: Paint()..color = Colors.white.withValues(alpha: 0.9),
      );
      canvas.restore();
    }
  }

  static void _paintMagicAuraFront(Canvas canvas, int auraIndex, double t) {
    final color = _auraPalette[(auraIndex - 1) % _auraPalette.length];
    final pulse = 1.0 + math.sin(t * 5.0) * 0.045;
    final radius = 74.0 * pulse;
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: radius * 0.94),
      math.pi * 1.08,
      math.pi * 0.36,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: radius * 0.98),
      math.pi * 0.15,
      math.pi * 0.25,
      false,
      Paint()
        ..color = color.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  static void _paintColorFlashBurst(Canvas canvas, double timer) {
    final progress = (1.0 - (timer / 0.55)).clamp(0.0, 1.0);
    final alpha = (1.0 - progress).clamp(0.0, 1.0);
    final ringRadius = 36.0 + progress * 86.0;

    canvas.drawCircle(
      Offset.zero,
      ringRadius,
      Paint()
        ..color = const Color(0xFFFFE156).withValues(alpha: alpha * 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.0 * alpha + 1.5,
    );

    const sparkCount = 8;
    for (int i = 0; i < sparkCount; i++) {
      final angle = i * (math.pi * 2 / sparkCount) + progress * 0.8;
      final r = 42.0 + progress * 68.0;
      final sx = math.cos(angle) * r;
      final sy = math.sin(angle) * r;
      canvas.save();
      canvas.translate(sx, sy);
      canvas.rotate(progress * 4.0 + i);
      WorldObjectsPainter.drawStarShape(
        canvas,
        outerRadius: 9.5 * alpha + 2.0,
        innerRadius: 4.0 * alpha + 1.0,
        paint: Paint()
          ..color = _rainbowColors[i % _rainbowColors.length]
              .withValues(alpha: alpha),
      );
      canvas.restore();
    }
  }

  // ---------------------------------------------------------------------------
  // Nozzle
  // ---------------------------------------------------------------------------

  static void _paintNozzle(Canvas canvas) {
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
        ..color = const Color(0xFF9FB0C8)
        ..strokeWidth = 2.5,
    );
  }

  // ---------------------------------------------------------------------------
  // 10 Fire Designs (0..9)
  // ---------------------------------------------------------------------------

  static void _paintFireEffect(
    Canvas canvas,
    int index,
    double t, {
    required bool turbo,
    required bool gentleFlame,
  }) {
    final scale = gentleFlame ? 0.56 : (turbo ? 1.52 : 1.0);
    canvas.save();
    canvas.translate(0, 52);
    canvas.scale(scale, scale);

    if (turbo) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 26), width: 62, height: 76),
        Paint()
          ..color = const Color(0xFFFF85C0).withValues(alpha: 0.34)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
      );
    }

    switch (index) {
      case 0:
        _paintClassicFlame(canvas, t);
        break;
      case 1:
        _paintRainbowBlast(canvas, t);
        break;
      case 2:
        _paintStarShower(canvas, t);
        break;
      case 3:
        _paintBubbleJet(canvas, t);
        break;
      case 4:
        _paintCottonCandy(canvas, t);
        break;
      case 5:
        _paintElectricBolts(canvas, t);
        break;
      case 6:
        _paintHeartSparks(canvas, t);
        break;
      case 7:
        _paintDragonEmerald(canvas, t);
        break;
      case 8:
        _paintGalaxyPlasma(canvas, t);
        break;
      case 9:
        _paintConfettiJet(canvas, t);
        break;
    }

    canvas.restore();
  }

  static void _paintClassicFlame(Canvas canvas, double t) {
    final flicker = math.sin(t * 34.0) * 6.0;
    final len = 48.0 + flicker;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, len * 0.4), width: 44, height: len * 1.25),
      Paint()
        ..color = const Color(0xFFFF9800).withValues(alpha: 0.40)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    final outer = Path()
      ..moveTo(-21, 0)
      ..lineTo(21, 0)
      ..lineTo(0, len)
      ..close();
    canvas.drawPath(outer, Paint()..color = const Color(0xFFFF6D2E));
    final mid = Path()
      ..moveTo(-14, 0)
      ..lineTo(14, 0)
      ..lineTo(0, len * 0.72)
      ..close();
    canvas.drawPath(mid, Paint()..color = const Color(0xFFFFCE3B));
    final core = Path()
      ..moveTo(-7, 0)
      ..lineTo(7, 0)
      ..lineTo(0, len * 0.44)
      ..close();
    canvas.drawPath(core, Paint()..color = const Color(0xFFFFFCE0));
  }

  static void _paintRainbowBlast(Canvas canvas, double t) {
    final wave = math.sin(t * 14.0) * 3.5;
    final len = 54.0 + math.sin(t * 22.0) * 4.5;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, len * 0.4), width: 54, height: len * 1.15),
      Paint()
        ..color = const Color(0xFFFF7EB6).withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    for (int i = 0; i < _rainbowColors.length; i++) {
      final frac = (i - 2.5);
      final xTop = frac * 5.8;
      final xBot = frac * 9.5 + math.sin(t * 11.0 + i * 0.9) * 3.5;
      final colorIdx = (i + (t * 6).floor()) % _rainbowColors.length;
      final path = Path()
        ..moveTo(xTop - 3.6, 0)
        ..quadraticBezierTo(
          xTop + wave,
          len * 0.5,
          xBot,
          len - (frac.abs() * 4.0),
        )
        ..quadraticBezierTo(
          xTop + 6.0 + wave,
          len * 0.45,
          xTop + 3.6,
          0,
        )
        ..close();
      canvas.drawPath(path, Paint()..color = _rainbowColors[colorIdx]);
    }
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 6), width: 28, height: 14),
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
  }

  static void _paintStarShower(Canvas canvas, double t) {
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 14), width: 38, height: 28),
      Paint()
        ..color = const Color(0xFFFFD63B).withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    for (int i = 0; i < 8; i++) {
      final phase = (t * 2.1 + i * 0.125) % 1.0;
      final spread = ((i % 3) - 1) * 14.0 + math.sin(i * 2.3) * 6.0;
      final sx = spread * (0.35 + phase * 0.95);
      final sy = 6.0 + phase * 54.0;
      final fade = (1.0 - phase * 0.72).clamp(0.0, 1.0);
      final r = (i.isEven ? 9.5 : 7.0) * (0.65 + (1.0 - phase) * 0.45);
      canvas.save();
      canvas.translate(sx, sy);
      canvas.rotate(t * (i.isEven ? 5.0 : -4.2) + i);
      WorldObjectsPainter.drawStarShape(
        canvas,
        outerRadius: r,
        innerRadius: r * 0.45,
        paint: Paint()
          ..color = (i % 3 == 0
                  ? const Color(0xFFFFF8C4)
                  : i % 3 == 1
                      ? const Color(0xFFFFD63B)
                      : const Color(0xFFFF9F2E))
              .withValues(alpha: fade),
      );
      canvas.restore();
    }
  }

  static void _paintBubbleJet(Canvas canvas, double t) {
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 12), width: 34, height: 22),
      Paint()
        ..color = const Color(0xFF64D8FF).withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    const tints = <Color>[
      Color(0xFF64D8FF),
      Color(0xFFFF9EE2),
      Color(0xFFA0FFD6),
      Color(0xFFD6B3FF),
    ];
    for (int i = 0; i < 8; i++) {
      final phase = (t * 1.45 + i * 0.13) % 1.0;
      final side = (i.isEven ? -1.0 : 1.0) * (4.0 + (i % 3) * 7.5);
      final bx = side * (0.4 + phase * 0.9) + math.sin(t * 7.0 + i) * 3.0;
      final by = 8.0 + phase * 52.0;
      final radius = 5.5 + (i % 3) * 2.8 + phase * 2.5;
      final alpha = (1.0 - phase * 0.65).clamp(0.0, 1.0);
      final c = Offset(bx, by);
      canvas.drawCircle(
        c,
        radius,
        Paint()..color = tints[i % tints.length].withValues(alpha: 0.42 * alpha),
      );
      canvas.drawCircle(
        c,
        radius,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.85 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      canvas.drawCircle(
        c.translate(-radius * 0.32, -radius * 0.32),
        radius * 0.28,
        Paint()..color = Colors.white.withValues(alpha: 0.92 * alpha),
      );
    }
  }

  static void _paintCottonCandy(Canvas canvas, double t) {
    final sway = math.sin(t * 6.0) * 3.5;
    const puffs = <(double, double, double, int)>[
      (-10, 14, 15, 0),
      (10, 16, 14, 1),
      (0, 22, 17, 0),
      (-14, 34, 14, 1),
      (13, 35, 13, 2),
      (0, 40, 16, 1),
      (-6, 51, 11, 2),
      (7, 52, 10, 0),
    ];
    const puffColors = <Color>[
      Color(0xFFFFA3E0),
      Color(0xFF9BE6FF),
      Color(0xFFE0C3FF),
    ];
    for (int i = 0; i < puffs.length; i++) {
      final (px, py, r, cIdx) = puffs[i];
      final bob = math.sin(t * 8.0 + i * 1.1) * 2.6;
      final grow = 1.0 + math.sin(t * 5.0 + i) * 0.08;
      canvas.drawCircle(
        Offset(px + sway * (i / 8.0), py + bob),
        r * grow,
        Paint()..color = puffColors[cIdx].withValues(alpha: 0.92),
      );
    }
    canvas.drawCircle(
      Offset(-4, 16 + math.sin(t * 7.0) * 1.5),
      9,
      Paint()..color = Colors.white.withValues(alpha: 0.65),
    );
  }

  static void _paintElectricBolts(Canvas canvas, double t) {
    final jitter = ((t * 14.0).floor() % 2 == 0) ? 1.0 : -1.0;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 24), width: 46, height: 52),
      Paint()
        ..color = const Color(0xFF3CE8FF).withValues(alpha: 0.36)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    void drawBolt(double startX, double endX, double len, Color color, double w) {
      final p = Path()
        ..moveTo(startX, 0)
        ..lineTo(startX + (jitter * 7.5), len * 0.28)
        ..lineTo(startX - (jitter * 6.5), len * 0.50)
        ..lineTo(endX + (jitter * 5.0), len * 0.72)
        ..lineTo(endX, len);
      canvas.drawPath(
        p,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    drawBolt(-11, -18, 48, const Color(0xFF3CE8FF), 5.0);
    drawBolt(11, 18, 48, const Color(0xFF3CE8FF), 5.0);
    drawBolt(0, 0, 58, const Color(0xFFFFEC42), 6.2);
    drawBolt(-11, -18, 46, Colors.white, 2.0);
    drawBolt(11, 18, 46, Colors.white, 2.0);
    drawBolt(0, 0, 55, Colors.white, 2.4);
  }

  static void _paintHeartSparks(Canvas canvas, double t) {
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 14), width: 38, height: 28),
      Paint()
        ..color = const Color(0xFFFF5C93).withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    const heartColors = <Color>[
      Color(0xFFFF3E78),
      Color(0xFFFF78B4),
      Color(0xFFFF595E),
      Color(0xFFFFB3CE),
    ];
    for (int i = 0; i < 6; i++) {
      final phase = (t * 1.85 + i * 0.167) % 1.0;
      final side = (i.isEven ? -1.0 : 1.0) * (5.0 + (i % 3) * 6.5);
      final hx = side * (0.45 + phase * 0.85) + math.sin(t * 6.0 + i) * 2.5;
      final hy = 6.0 + phase * 50.0;
      final size = (11.0 - phase * 3.0) * (1.0 + math.sin(t * 10 + i) * 0.1);
      final alpha = (1.0 - phase * 0.6).clamp(0.0, 1.0);
      _drawHeart(
        canvas,
        Offset(hx, hy),
        size,
        Paint()..color = heartColors[i % heartColors.length].withValues(alpha: alpha),
      );
    }
  }

  static void _paintDragonEmerald(Canvas canvas, double t) {
    final lick = math.sin(t * 28.0) * 5.0;
    final len = 54.0 + lick;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, len * 0.38), width: 52, height: len * 1.2),
      Paint()
        ..color = const Color(0xFF00E676).withValues(alpha: 0.38)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11),
    );
    // Roaring jagged outer emerald tongues curling sideways.
    final outer = Path()
      ..moveTo(-22, 0)
      ..quadraticBezierTo(-32, 22, -20 + math.sin(t * 16) * 4, 42)
      ..quadraticBezierTo(-13, 28, -9, 34)
      ..lineTo(0, len)
      ..lineTo(9, 34)
      ..quadraticBezierTo(13, 28, 20 - math.sin(t * 16) * 4, 42)
      ..quadraticBezierTo(32, 22, 22, 0)
      ..close();
    canvas.drawPath(outer, Paint()..color = const Color(0xFF00C86B));

    final mid = Path()
      ..moveTo(-14, 0)
      ..lineTo(-8, 26)
      ..lineTo(0, len * 0.78)
      ..lineTo(8, 26)
      ..lineTo(14, 0)
      ..close();
    canvas.drawPath(mid, Paint()..color = const Color(0xFF9BFF52));

    final core = Path()
      ..moveTo(-7, 0)
      ..lineTo(0, len * 0.48)
      ..lineTo(7, 0)
      ..close();
    canvas.drawPath(core, Paint()..color = const Color(0xFFFFE552));
  }

  static void _paintGalaxyPlasma(Canvas canvas, double t) {
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 26), width: 48, height: 56),
      Paint()
        ..color = const Color(0xFF9B4DFF).withValues(alpha: 0.42)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    // Core purple-magenta-cyan beam.
    final beam = Path()
      ..moveTo(-16, 0)
      ..lineTo(16, 0)
      ..quadraticBezierTo(10, 34, 0, 56)
      ..quadraticBezierTo(-10, 34, -16, 0)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5CF2FF), Color(0xFFB35CFF), Color(0xFFFF4EDB)],
        ).createShader(const Rect.fromLTWH(-18, 0, 36, 56)),
    );

    // Scrolling glowing plasma rings.
    for (int i = 0; i < 3; i++) {
      final phase = (t * 2.2 + i * 0.33) % 1.0;
      final ry = 8.0 + phase * 42.0;
      final rw = 36.0 - phase * 10.0;
      final alpha = (1.0 - phase * 0.65).clamp(0.0, 1.0);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(0, ry), width: rw, height: 9),
        Paint()
          ..color = (i.isEven ? const Color(0xFF5CF2FF) : const Color(0xFFFF8AE2))
              .withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0,
      );
    }
    // Twinkling stardust.
    for (int i = 0; i < 5; i++) {
      final sx = math.sin(t * 5.0 + i * 1.9) * 20.0;
      final sy = 10.0 + ((t * 40.0 + i * 13.0) % 44.0);
      canvas.drawCircle(
        Offset(sx, sy),
        2.2,
        Paint()..color = Colors.white.withValues(alpha: 0.9),
      );
    }
  }

  static void _paintConfettiJet(Canvas canvas, double t) {
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 10), width: 34, height: 20),
      Paint()
        ..color = const Color(0xFFFFCA3A).withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    for (int i = 0; i < 11; i++) {
      final phase = (t * 1.95 + i * 0.091) % 1.0;
      final fan = (i - 5) * 4.4;
      final cx = fan * (0.45 + phase * 0.9) + math.sin(t * 8.0 + i) * 2.5;
      final cy = 6.0 + phase * 50.0 + (i % 2) * 3.0;
      final alpha = (1.0 - phase * 0.58).clamp(0.0, 1.0);
      final color = _rainbowColors[i % _rainbowColors.length].withValues(alpha: alpha);
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(t * (i.isEven ? 7.0 : -6.0) + i * 0.8);
      if (i % 4 == 0) {
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 6.2,
          innerRadius: 2.8,
          paint: Paint()..color = color,
        );
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 9.0, height: 5.2),
            const Radius.circular(1.5),
          ),
          Paint()..color = color,
        );
      }
      canvas.restore();
    }
  }

  // ---------------------------------------------------------------------------
  // 10 Fins Designs (0..9)
  // ---------------------------------------------------------------------------

  static void _paintFinsBack(Canvas canvas, int index, double t) {
    switch (index) {
      case 0: // Classic Swept
        final left = Path()
          ..moveTo(-26, 12)
          ..quadraticBezierTo(-56, 36, -50, 60)
          ..lineTo(-22, 46)
          ..close();
        final right = Path()
          ..moveTo(26, 12)
          ..quadraticBezierTo(56, 36, 50, 60)
          ..lineTo(22, 46)
          ..close();
        canvas.drawPath(left, Paint()..color = const Color(0xFFFF594E));
        canvas.drawPath(right, Paint()..color = const Color(0xFFE6453C));
        break;

      case 1: // Twin Jet Pods
        for (final side in [-1.0, 1.0]) {
          // Connector strut.
          canvas.drawRect(
            Rect.fromCenter(center: Offset(side * 30, 26), width: 18, height: 10),
            Paint()..color = const Color(0xFF7D90B0),
          );
          // Pod glow exhaust dot.
          canvas.drawCircle(
            Offset(side * 42, 52),
            5.5 + math.sin(t * 24.0) * 1.2,
            Paint()..color = const Color(0xFFFF9800),
          );
          // Chunky cylindrical booster pod.
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(side * 42, 26), width: 20, height: 50),
              const Radius.circular(10),
            ),
            Paint()
              ..color = side < 0
                  ? const Color(0xFF326AD6)
                  : const Color(0xFF2554B5),
          );
          // Silver nose cone cap on pod.
          canvas.drawArc(
            Rect.fromCenter(center: Offset(side * 42, 6), width: 20, height: 22),
            math.pi,
            math.pi,
            true,
            Paint()..color = const Color(0xFFD5E1F2),
          );
          // Pod stripe.
          canvas.drawRect(
            Rect.fromCenter(center: Offset(side * 42, 34), width: 20, height: 6),
            Paint()..color = const Color(0xFFFFD63B),
          );
        }
        break;

      case 2: // Butterfly Wings
        final flutter = math.sin(t * 6.5) * 0.08;
        for (final side in [-1.0, 1.0]) {
          canvas.save();
          canvas.translate(side * 22, 18);
          canvas.scale(side * (1.0 - flutter.abs() * 0.6), 1.0);
          canvas.rotate(flutter);
          // Upper rounded petal wing.
          final upper = Path()
            ..moveTo(0, -6)
            ..cubicTo(22, -38, 62, -26, 54, 4)
            ..cubicTo(48, 22, 16, 18, 0, 10)
            ..close();
          canvas.drawPath(
            upper,
            Paint()
              ..shader = const LinearGradient(
                colors: [Color(0xFFFF7EB6), Color(0xFFFFA94D)],
              ).createShader(const Rect.fromLTWH(0, -36, 58, 56)),
          );
          // Lower rounded petal wing.
          final lower = Path()
            ..moveTo(0, 10)
            ..cubicTo(26, 8, 50, 26, 36, 44)
            ..cubicTo(20, 52, 4, 34, 0, 24)
            ..close();
          canvas.drawPath(lower, Paint()..color = const Color(0xFFB36CFF));
          // Wing spots.
          canvas.drawCircle(
            const Offset(34, -8),
            8,
            Paint()..color = const Color(0xFFFFF0A6),
          );
          canvas.drawCircle(
            const Offset(24, 28),
            5.5,
            Paint()..color = const Color(0xFF9DF2FF),
          );
          // Soft outline.
          canvas.drawPath(
            upper,
            Paint()
              ..color = Colors.white.withValues(alpha: 0.7)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.0,
          );
          canvas.restore();
        }
        break;

      case 3: // Dragon Wings
        final flap = math.sin(t * 5.0) * 0.05;
        for (final side in [-1.0, 1.0]) {
          canvas.save();
          canvas.translate(side * 22, 14);
          canvas.scale(side, 1.0);
          canvas.rotate(flap);
          final wing = Path()
            ..moveTo(0, -2)
            ..lineTo(36, -24)
            ..lineTo(60, -8)
            ..quadraticBezierTo(44, 6, 48, 22)
            ..quadraticBezierTo(32, 18, 28, 36)
            ..quadraticBezierTo(16, 26, 4, 32)
            ..close();
          canvas.drawPath(wing, Paint()..color = const Color(0xFFD93848));
          // Emerald inner membrane strip.
          final rib = Paint()
            ..color = const Color(0xFFFFD63B)
            ..strokeWidth = 3.0
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke;
          canvas.drawLine(const Offset(0, -2), const Offset(36, -24), rib);
          canvas.drawLine(const Offset(36, -24), const Offset(60, -8), rib);
          canvas.drawLine(const Offset(18, -12), const Offset(48, 22), rib);
          canvas.drawLine(const Offset(14, -8), const Offset(28, 36), rib);
          canvas.drawCircle(
            const Offset(36, -24),
            3.5,
            Paint()..color = const Color(0xFF28B463),
          );
          canvas.restore();
        }
        break;

      case 4: // Lightning Bolts
        for (final side in [-1.0, 1.0]) {
          canvas.save();
          canvas.scale(side, 1.0);
          final bolt = Path()
            ..moveTo(20, 6)
            ..lineTo(54, -4)
            ..lineTo(40, 20)
            ..lineTo(64, 24)
            ..lineTo(26, 56)
            ..lineTo(34, 30)
            ..lineTo(18, 30)
            ..close();
          canvas.drawPath(bolt, Paint()..color = const Color(0xFFFFE13B));
          canvas.drawPath(
            bolt,
            Paint()
              ..color = const Color(0xFF42C5FF)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.6
              ..strokeJoin = StrokeJoin.round,
          );
          canvas.restore();
        }
        break;

      case 5: // Airplane Wings
        for (final side in [-1.0, 1.0]) {
          canvas.save();
          canvas.scale(side, 1.0);
          final wing = Path()
            ..moveTo(22, 8)
            ..lineTo(68, 24)
            ..quadraticBezierTo(72, 34, 62, 38)
            ..lineTo(20, 34)
            ..close();
          canvas.drawPath(wing, Paint()..color = const Color(0xFF3DA5F5));
          // White leading edge stripe.
          canvas.drawLine(
            const Offset(24, 14),
            const Offset(66, 28),
            Paint()
              ..color = const Color(0xFFEAF6FF)
              ..strokeWidth = 5.0
              ..strokeCap = StrokeCap.round,
          );
          // Navigation wingtip light (red left, green right).
          canvas.drawCircle(
            const Offset(66, 30),
            4.5,
            Paint()
              ..color = side < 0
                  ? const Color(0xFFFF595E)
                  : const Color(0xFF2ECC71),
          );
          canvas.restore();
        }
        break;

      case 6: // Star Fins
        for (final side in [-1.0, 1.0]) {
          canvas.save();
          canvas.translate(side * 42, 34);
          canvas.rotate(side * 0.25);
          WorldObjectsPainter.drawStarShape(
            canvas,
            outerRadius: 26,
            innerRadius: 12.5,
            paint: Paint()..color = const Color(0xFFFFD63B),
          );
          WorldObjectsPainter.drawStarShape(
            canvas,
            outerRadius: 14,
            innerRadius: 6.5,
            paint: Paint()..color = const Color(0xFFFF8F24),
          );
          canvas.restore();
        }
        break;

      case 7: // Space Ring (back half behind body)
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(0, 30), width: 126, height: 34),
          math.pi,
          math.pi,
          false,
          Paint()
            ..color = const Color(0xFF7D92B2)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 10.0,
        );
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(0, 30), width: 126, height: 34),
          math.pi,
          math.pi,
          false,
          Paint()
            ..color = const Color(0xFF64E3FF)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.0,
        );
        break;

      case 8: // Springy Legs
        for (final side in [-1.0, 1.0]) {
          canvas.save();
          canvas.scale(side, 1.0);
          final spring = Path()
            ..moveTo(22, 28)
            ..lineTo(42, 34)
            ..lineTo(28, 42)
            ..lineTo(48, 48)
            ..lineTo(34, 54)
            ..lineTo(46, 62);
          canvas.drawPath(
            spring,
            Paint()
              ..color = const Color(0xFF4A7FE0)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 5.5
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round,
          );
          canvas.drawPath(
            spring,
            Paint()
              ..color = const Color(0xFFD6E6FF)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.8
              ..strokeCap = StrokeCap.round,
          );
          // Plump coral bounce foot pad.
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: const Offset(48, 63), width: 22, height: 10),
              const Radius.circular(5),
            ),
            Paint()..color = const Color(0xFFFF6B5B),
          );
          canvas.restore();
        }
        break;

      case 9: // Rainbow Plumes
        final flutter = math.sin(t * 7.0) * 0.04;
        for (final side in [-1.0, 1.0]) {
          canvas.save();
          canvas.translate(side * 22, 20);
          canvas.scale(side, 1.0);
          for (int i = 0; i < 5; i++) {
            canvas.save();
            canvas.rotate(-0.55 + i * 0.28 + flutter * (i.isEven ? 1 : -1));
            final plume = Path()
              ..moveTo(0, 0)
              ..quadraticBezierTo(26, -10, 44 - i * 2.5, 2)
              ..quadraticBezierTo(24, 14, 0, 8)
              ..close();
            canvas.drawPath(plume, Paint()..color = _rainbowColors[i]);
            canvas.restore();
          }
          canvas.restore();
        }
        break;
    }
  }

  static void _paintFinsFront(Canvas canvas, int index, double t) {
    if (index == 0) {
      // Cute center fin on front of classic rocket.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-5, 22, 10, 38),
          const Radius.circular(5),
        ),
        Paint()..color = const Color(0xFFFF594E),
      );
    } else if (index == 7) {
      // Front half of Space Ring wrapping over lower fuselage.
      final ringRect =
          Rect.fromCenter(center: const Offset(0, 30), width: 126, height: 34);
      canvas.drawArc(
        ringRect,
        0,
        math.pi,
        false,
        Paint()
          ..color = const Color(0xFFAEC2DE)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10.5
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawArc(
        ringRect,
        0,
        math.pi,
        false,
        Paint()
          ..color = const Color(0xFF64E3FF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round,
      );
      // Glowing orbital nodes around front rim.
      for (int i = -2; i <= 2; i++) {
        final angle = math.pi * 0.5 + i * 0.42;
        final nx = math.cos(angle) * 63.0;
        final ny = 30.0 + math.sin(angle) * 17.0;
        final pulse = math.sin(t * 7.0 + i) > -0.2 ? 3.8 : 2.6;
        canvas.drawCircle(
          Offset(nx, ny),
          pulse,
          Paint()..color = const Color(0xFFFFE156),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // 10 Body Patterns (0..9)
  // ---------------------------------------------------------------------------

  static void _paintBodyPattern(Canvas canvas, int index, double t) {
    const fullRect = Rect.fromLTWH(-36, -72, 72, 126);

    switch (index) {
      case 0: // Sunny Classic
        canvas.drawRect(fullRect, Paint()..color = const Color(0xFFFFF6E4));
        canvas.drawRect(
          const Rect.fromLTWH(-36, 26, 72, 12),
          Paint()..color = const Color(0xFFFFD63B),
        );
        for (final rx in [-20.0, -10.0, 0.0, 10.0, 20.0]) {
          canvas.drawCircle(
            Offset(rx, 43),
            1.9,
            Paint()..color = const Color(0xFF9EAAC0),
          );
        }
        break;

      case 1: // Rainbow Stripes
        final stripeH = 14.0;
        for (int i = 0; i < 8; i++) {
          canvas.drawRect(
            Rect.fromLTWH(-36, -42 + i * stripeH, 72, stripeH + 1),
            Paint()..color = _rainbowColors[i % _rainbowColors.length],
          );
        }
        break;

      case 2: // Polka Party
        canvas.drawRect(fullRect, Paint()..color = const Color(0xFFBDE8FF));
        const dotColors = <Color>[
          Color(0xFFFF6B9D),
          Color(0xFFFFD63B),
          Color(0xFF8AC926),
          Color(0xFF9B5DE5),
          Color(0xFFFF595E),
        ];
        const dots = <(double, double, double)>[
          (-22, -20, 6),
          (22, -22, 5.5),
          (-14, 18, 6.5),
          (14, 16, 6),
          (0, 28, 7),
          (-24, 34, 6),
          (24, 36, 5.5),
          (-10, 42, 5),
          (16, 44, 5),
          (0, -28, 5),
        ];
        for (int i = 0; i < dots.length; i++) {
          final (dx, dy, r) = dots[i];
          canvas.drawCircle(
            Offset(dx, dy),
            r,
            Paint()..color = dotColors[i % dotColors.length],
          );
        }
        break;

      case 3: // Starry Galaxy
        canvas.drawRect(
          fullRect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1F1B52), Color(0xFF4A2C96), Color(0xFF283C86)],
            ).createShader(fullRect),
        );
        // Soft glowing nebula ribbon.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 28), width: 78, height: 18),
          Paint()
            ..color = const Color(0xFFFF6BD6).withValues(alpha: 0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
        );
        const stars = <(double, double, double)>[
          (-20, -18, 4.5),
          (22, -12, 5.0),
          (-16, 24, 5.5),
          (16, 30, 6.0),
          (0, 38, 5.0),
          (-22, 40, 4.0),
        ];
        for (int i = 0; i < stars.length; i++) {
          final (sx, sy, sr) = stars[i];
          final tw = 0.8 + 0.25 * math.sin(t * 5.0 + i);
          canvas.save();
          canvas.translate(sx, sy);
          WorldObjectsPainter.drawStarShape(
            canvas,
            outerRadius: sr * tw,
            innerRadius: sr * 0.44 * tw,
            paint: Paint()
              ..color = i.isEven ? const Color(0xFFFFE156) : Colors.white,
          );
          canvas.restore();
        }
        break;

      case 4: // Dino Scales
        canvas.drawRect(fullRect, Paint()..color = const Color(0xFF2ECC71));
        final scaleDark = Paint()..color = const Color(0xFF1F9D55);
        final scaleLight = Paint()..color = const Color(0xFF9DF288);
        for (int row = 0; row < 6; row++) {
          final y = -28.0 + row * 14.0;
          final offset = row.isOdd ? 8.0 : 0.0;
          for (double x = -36 + offset; x <= 36; x += 16.0) {
            canvas.drawCircle(Offset(x, y), 8.2, scaleDark);
            canvas.drawCircle(Offset(x, y - 1.6), 6.2, scaleLight);
          }
        }
        break;

      case 5: // Berry Hearts
        canvas.drawRect(fullRect, Paint()..color = const Color(0xFFFF9EC8));
        const hearts = <(double, double, double, int)>[
          (-20, -16, 9, 0),
          (20, -14, 9, 1),
          (-14, 24, 11, 0),
          (14, 22, 10, 1),
          (0, 38, 12, 0),
          (-22, 42, 8, 1),
          (22, 42, 8, 1),
        ];
        for (final (hx, hy, hs, c) in hearts) {
          _drawHeart(
            canvas,
            Offset(hx, hy),
            hs,
            Paint()
              ..color =
                  c == 0 ? const Color(0xFFFF2F6D) : const Color(0xFFFFE8F3),
          );
        }
        break;

      case 6: // Bumblebee Stripes
        canvas.drawRect(fullRect, Paint()..color = const Color(0xFFFFD63B));
        for (final y in [-22.0, 2.0, 22.0, 38.0]) {
          canvas.drawRect(
            Rect.fromLTWH(-36, y, 72, 10),
            Paint()..color = const Color(0xFF2D2832),
          );
        }
        break;

      case 7: // Ocean Waves
        canvas.drawRect(
          fullRect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF56DCF7), Color(0xFF1477B5)],
            ).createShader(fullRect),
        );
        for (int row = 0; row < 4; row++) {
          final wy = -8.0 + row * 17.0;
          final path = Path()..moveTo(-40, wy + 22)..lineTo(-40, wy);
          for (double x = -40; x <= 40; x += 20) {
            path.quadraticBezierTo(x + 5, wy - 8, x + 10, wy);
            path.quadraticBezierTo(x + 15, wy + 8, x + 20, wy);
          }
          path
            ..lineTo(40, wy + 24)
            ..close();
          canvas.drawPath(
            path,
            Paint()
              ..color = row.isEven
                  ? const Color(0xFF21A4DB)
                  : const Color(0xFF0E6099),
          );
          canvas.drawPath(
            path,
            Paint()
              ..color = const Color(0xFFE0FAFF).withValues(alpha: 0.78)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.6,
          );
        }
        break;

      case 8: // Checker Racer
        canvas.drawRect(fullRect, Paint()..color = const Color(0xFFFF4B4B));
        // Twin white vertical racing stripes.
        canvas.drawRect(
          const Rect.fromLTWH(-20, -40, 6, 94),
          Paint()..color = Colors.white,
        );
        canvas.drawRect(
          const Rect.fromLTWH(14, -40, 6, 94),
          Paint()..color = Colors.white,
        );
        // Checkered racing band across lower fuselage.
        const cell = 10.0;
        for (int r = 0; r < 2; r++) {
          for (int c = -4; c < 4; c++) {
            final isDark = (r + c).isEven;
            canvas.drawRect(
              Rect.fromLTWH(c * cell, 22.0 + r * cell, cell, cell),
              Paint()
                ..color = isDark ? const Color(0xFF232B3A) : Colors.white,
            );
          }
        }
        break;

      case 9: // Golden Robot
        canvas.drawRect(
          fullRect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFFFFE066), Color(0xFFFFC133), Color(0xFFD18E13)],
            ).createShader(fullRect),
        );
        // Plate seam lines.
        final seam = Paint()
          ..color = const Color(0xFF8C5B0A)
          ..strokeWidth = 2.2;
        canvas.drawLine(const Offset(-36, 20), const Offset(36, 20), seam);
        canvas.drawLine(const Offset(-36, 38), const Offset(36, 38), seam);
        canvas.drawLine(const Offset(0, 20), const Offset(0, 52), seam);
        // Glowing teal robot indicator lights.
        for (int i = 0; i < 3; i++) {
          final lit = math.sin(t * 6.0 + i * 1.4) > -0.3;
          canvas.drawCircle(
            Offset(-16.0 + i * 16.0, 29),
            3.6,
            Paint()
              ..color = lit
                  ? const Color(0xFF64FFD6)
                  : const Color(0xFFFF6E61),
          );
        }
        // Chunky corner rivets.
        for (final rx in [-24.0, -8.0, 8.0, 24.0]) {
          canvas.drawCircle(
            Offset(rx, 44),
            2.4,
            Paint()..color = const Color(0xFF8C5B0A),
          );
          canvas.drawCircle(
            Offset(rx - 0.6, 43.4),
            1.1,
            Paint()..color = const Color(0xFFFFF3B0),
          );
        }
        break;
    }
  }

  // ---------------------------------------------------------------------------
  // 10 Nose Designs (0..9) — Clipped base + Outer Topper
  // ---------------------------------------------------------------------------

  static void _paintNoseClippedBase(Canvas canvas, int index) {
    const noseRect = Rect.fromLTWH(-36, -72, 72, 43);

    switch (index) {
      case 0: // Classic Coral
        canvas.drawRect(
          noseRect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFFFF7C6E), Color(0xFFFF594E), Color(0xFFD93E35)],
            ).createShader(noseRect),
        );
        break;

      case 1: // Royal Crown velvet base
        canvas.drawRect(noseRect, Paint()..color = const Color(0xFF7B3FE4));
        canvas.drawRect(
          const Rect.fromLTWH(-36, -34, 72, 6),
          Paint()..color = const Color(0xFFFFD63B),
        );
        break;

      case 2: // Friendly Shark ocean blue
        canvas.drawRect(
          noseRect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF56B4FF), Color(0xFF2B82D9), Color(0xFF1A5BA3)],
            ).createShader(noseRect),
        );
        // Friendly wide toothy smile arc!
        final smile = Path()
          ..moveTo(-18, -36)
          ..quadraticBezierTo(0, -24, 18, -36)
          ..quadraticBezierTo(0, -30, -18, -36)
          ..close();
        canvas.drawPath(smile, Paint()..color = Colors.white);
        // Cute tiny eyes.
        canvas.drawCircle(
          const Offset(-12, -45),
          2.6,
          Paint()..color = const Color(0xFF162238),
        );
        canvas.drawCircle(
          const Offset(12, -45),
          2.6,
          Paint()..color = const Color(0xFF162238),
        );
        break;

      case 3: // Unicorn pastel cap
        canvas.drawRect(noseRect, Paint()..color = const Color(0xFFFFB3E6));
        canvas.drawRect(
          const Rect.fromLTWH(-36, -33, 72, 5),
          Paint()..color = const Color(0xFFFFE156),
        );
        break;

      case 4: // Dino green nose
        canvas.drawRect(noseRect, Paint()..color = const Color(0xFF3CCF6B));
        canvas.drawCircle(
          const Offset(-11, -40),
          3.2,
          Paint()..color = const Color(0xFFA7F587),
        );
        canvas.drawCircle(
          const Offset(13, -46),
          2.4,
          Paint()..color = const Color(0xFF1F9D55),
        );
        break;

      case 5: // Galaxy Antenna deep cap
        canvas.drawRect(noseRect, Paint()..color = const Color(0xFF3C3C9E));
        canvas.drawRect(
          const Rect.fromLTWH(-36, -35, 72, 6),
          Paint()..color = const Color(0xFFB8C7E0),
        );
        break;

      case 6: // Bumblebee Cap
        canvas.drawRect(noseRect, Paint()..color = const Color(0xFFFFD426));
        canvas.drawRect(
          const Rect.fromLTWH(-36, -48, 72, 8),
          Paint()..color = const Color(0xFF2D2832),
        );
        canvas.drawRect(
          const Rect.fromLTWH(-36, -35, 72, 7),
          Paint()..color = const Color(0xFF2D2832),
        );
        break;

      case 7: // Starburst Tip magenta base
        canvas.drawRect(noseRect, Paint()..color = const Color(0xFFE048B8));
        canvas.drawRect(
          const Rect.fromLTWH(-36, -35, 72, 6),
          Paint()..color = const Color(0xFFFFDC4A),
        );
        break;

      case 8: // Candy Swirl peppermint stripes
        canvas.drawRect(noseRect, Paint()..color = Colors.white);
        for (int i = -4; i <= 4; i++) {
          final stripe = Path()
            ..moveTo(i * 14.0 - 20, -24)
            ..lineTo(i * 14.0 + 6, -74)
            ..lineTo(i * 14.0 + 13, -74)
            ..lineTo(i * 14.0 - 13, -24)
            ..close();
          canvas.drawPath(stripe, Paint()..color = const Color(0xFFFF4F6D));
        }
        break;

      case 9: // Star Dome rim collar
        canvas.drawRect(noseRect, Paint()..color = const Color(0xFF2AA7F0));
        canvas.drawRect(
          const Rect.fromLTWH(-36, -35, 72, 6),
          Paint()..color = const Color(0xFFFFE156),
        );
        break;
    }
  }

  static void _paintNoseTopper(Canvas canvas, int index, double t) {
    switch (index) {
      case 0: // Classic Coral — sleek collar highlight
        break;

      case 1: // Royal Crown
        final crown = Path()
          ..moveTo(-20, -50)
          ..lineTo(-24, -76)
          ..lineTo(-10, -64)
          ..lineTo(0, -82)
          ..lineTo(10, -64)
          ..lineTo(24, -76)
          ..lineTo(20, -50)
          ..close();
        canvas.drawPath(crown, Paint()..color = const Color(0xFFFFD63B));
        canvas.drawPath(
          crown,
          Paint()
            ..color = const Color(0xFFB87F00)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..strokeJoin = StrokeJoin.round,
        );
        // Crown jewels.
        canvas.drawCircle(
          const Offset(0, -60),
          4.0,
          Paint()..color = const Color(0xFFFF3E6D),
        );
        canvas.drawCircle(
          const Offset(-12, -57),
          3.0,
          Paint()..color = const Color(0xFF3CE8FF),
        );
        canvas.drawCircle(
          const Offset(12, -57),
          3.0,
          Paint()..color = const Color(0xFF2ECC71),
        );
        canvas.drawCircle(
          const Offset(0, -82),
          3.5,
          Paint()..color = const Color(0xFFFFF8C4),
        );
        break;

      case 2: // Friendly Shark dorsal fin
        final fin = Path()
          ..moveTo(-10, -60)
          ..quadraticBezierTo(4, -92, 18, -82)
          ..quadraticBezierTo(6, -68, 12, -56)
          ..close();
        canvas.drawPath(fin, Paint()..color = const Color(0xFF2B82D9));
        canvas.drawPath(
          fin,
          Paint()
            ..color = const Color(0xFF74C2FF)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        break;

      case 3: // Unicorn Horn + cute ears
        for (final side in [-1.0, 1.0]) {
          final ear = Path()
            ..moveTo(side * 10, -58)
            ..lineTo(side * 22, -76)
            ..lineTo(side * 20, -48)
            ..close();
          canvas.drawPath(ear, Paint()..color = Colors.white);
          final innerEar = Path()
            ..moveTo(side * 13, -57)
            ..lineTo(side * 20, -70)
            ..lineTo(side * 19, -52)
            ..close();
          canvas.drawPath(innerEar, Paint()..color = const Color(0xFFFF88CC));
        }
        final horn = Path()
          ..moveTo(-9, -62)
          ..lineTo(0, -98)
          ..lineTo(9, -62)
          ..close();
        canvas.drawPath(
          horn,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Color(0xFFFF9EE2),
                Color(0xFFFFE156),
                Color(0xFF8BE5FF),
              ],
            ).createShader(const Rect.fromLTWH(-10, -98, 20, 36)),
        );
        // Spiral ridges.
        final ridge = Paint()
          ..color = Colors.white.withValues(alpha: 0.85)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(-6, -69), const Offset(5, -74), ridge);
        canvas.drawLine(const Offset(-4, -79), const Offset(3, -84), ridge);
        break;

      case 4: // Dino Spikes crest
        const spikes = <(double, double, double, double)>[
          (-14, -52, -26, -66),
          (-6, -60, -14, -80),
          (0, -64, 0, -90),
          (6, -60, 14, -80),
          (14, -52, 26, -66),
        ];
        for (final (bx, by, tx, ty) in spikes) {
          final sp = Path()
            ..moveTo(bx - 5.5, by + 4)
            ..lineTo(tx, ty)
            ..lineTo(bx + 5.5, by + 4)
            ..close();
          canvas.drawPath(sp, Paint()..color = const Color(0xFFFF9429));
          canvas.drawPath(
            sp,
            Paint()
              ..color = const Color(0xFFD65E00)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
        }
        break;

      case 5: // Galaxy Antenna dish + blinking orb
        // Curved dish collar.
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(0, -64), width: 38, height: 18),
          0,
          math.pi,
          false,
          Paint()
            ..color = const Color(0xFFB8C7E0)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.5
            ..strokeCap = StrokeCap.round,
        );
        // Tall antenna mast.
        canvas.drawLine(
          const Offset(0, -64),
          const Offset(0, -88),
          Paint()
            ..color = const Color(0xFFD6E6FF)
            ..strokeWidth = 3.5
            ..strokeCap = StrokeCap.round,
        );
        final blink = 0.65 + 0.35 * math.sin(t * 7.0);
        canvas.drawCircle(
          const Offset(0, -91),
          9.5 * blink,
          Paint()
            ..color = const Color(0xFF64FFD6).withValues(alpha: 0.45)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );
        canvas.drawCircle(
          const Offset(0, -91),
          6.0,
          Paint()..color = const Color(0xFF64FFD6),
        );
        canvas.drawCircle(
          const Offset(-2, -93),
          2.0,
          Paint()..color = Colors.white,
        );
        break;

      case 6: // Bumblebee Cap antennae
        final wiggle = math.sin(t * 8.0) * 3.0;
        for (final side in [-1.0, 1.0]) {
          final ant = Path()
            ..moveTo(side * 8, -60)
            ..quadraticBezierTo(side * 16, -80, side * 22 + wiggle * side, -82);
          canvas.drawPath(
            ant,
            Paint()
              ..color = const Color(0xFF2D2832)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.2
              ..strokeCap = StrokeCap.round,
          );
          canvas.drawCircle(
            Offset(side * 22 + wiggle * side, -82),
            5.8,
            Paint()..color = const Color(0xFFFFD426),
          );
          canvas.drawCircle(
            Offset(side * 22 + wiggle * side, -82),
            5.8,
            Paint()
              ..color = const Color(0xFF2D2832)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
        }
        break;

      case 7: // Starburst Tip
        canvas.save();
        canvas.translate(0, -76);
        canvas.rotate(math.sin(t * 2.5) * 0.14);
        canvas.drawCircle(
          Offset.zero,
          19,
          Paint()
            ..color = const Color(0xFFFFE156).withValues(alpha: 0.38)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
        );
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 17,
          innerRadius: 7.5,
          paint: Paint()..color = const Color(0xFFFFDC4A),
        );
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 9,
          innerRadius: 4,
          paint: Paint()..color = const Color(0xFFFFF8C4),
        );
        canvas.restore();
        break;

      case 8: // Candy Swirl glossy cherry button
        canvas.drawCircle(
          const Offset(0, -70),
          7.5,
          Paint()..color = const Color(0xFFFF4F6D),
        );
        canvas.drawCircle(
          const Offset(-2.5, -72.5),
          2.6,
          Paint()..color = Colors.white.withValues(alpha: 0.85),
        );
        break;

      case 9: // Star Dome glass bubble with floating golden star inside!
        const domeCenter = Offset(0, -64);
        canvas.drawCircle(
          domeCenter,
          20,
          Paint()..color = const Color(0xFF9DF2FF).withValues(alpha: 0.55),
        );
        canvas.save();
        canvas.translate(0, -65 + math.sin(t * 4.5) * 2.6);
        canvas.rotate(t * 1.6);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 10,
          innerRadius: 4.4,
          paint: Paint()..color = const Color(0xFFFFE156),
        );
        canvas.restore();
        canvas.drawCircle(
          domeCenter,
          20,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.88)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6,
        );
        canvas.drawArc(
          Rect.fromCircle(center: domeCenter, radius: 14.5),
          math.pi * 1.12,
          math.pi * 0.42,
          false,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.9)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round,
        );
        break;
    }
  }

  // ---------------------------------------------------------------------------
  // Porthole + All 6 Astronaut Moods (including dancing w/ star sunglasses!)
  // ---------------------------------------------------------------------------

  static void _paintPortholeAndAstronaut(
    Canvas canvas,
    AstronautMood mood,
    double t,
  ) {
    canvas.drawCircle(_portholeCenter, 21, Paint()..color = const Color(0xFF326AD6));
    canvas.drawCircle(_portholeCenter, 17, Paint()..color = const Color(0xFF8BE5FF));

    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: _portholeCenter, radius: 16.5)),
    );
    _paintAstronaut(canvas, _portholeCenter, mood, t);
    canvas.restore();

    // Glass reflection curve.
    canvas.drawArc(
      Rect.fromCircle(center: _portholeCenter, radius: 13.5),
      math.pi * 1.12,
      math.pi * 0.42,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.82)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
  }

  static void _paintAstronaut(
    Canvas canvas,
    Offset baseCenter,
    AstronautMood mood,
    double t,
  ) {
    final danceBob = mood == AstronautMood.dancing ? math.sin(t * 10.0) * 1.8 : 0.0;
    final danceTilt = mood == AstronautMood.dancing ? math.sin(t * 5.0) * 0.12 : 0.0;
    final center = baseCenter.translate(0, danceBob);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(danceTilt);

    // Little white space suit shoulders.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 14), width: 28, height: 18),
      Paint()..color = Colors.white,
    );
    // Warm skin face.
    canvas.drawCircle(
      const Offset(0, 1),
      10.5,
      Paint()..color = const Color(0xFFFFD8B5),
    );
    // Rosy cheeks.
    final cheek = Paint()..color = const Color(0xFFFF9A9A).withValues(alpha: 0.55);
    canvas.drawCircle(const Offset(-6, 3), 2.6, cheek);
    canvas.drawCircle(const Offset(6, 3), 2.6, cheek);

    final ink = Paint()..color = const Color(0xFF283044);
    switch (mood) {
      case AstronautMood.starryEyed:
        canvas.save();
        canvas.translate(-4.2, -1.2);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 3.1,
          innerRadius: 1.4,
          paint: Paint()..color = const Color(0xFFFFB703),
        );
        canvas.restore();
        canvas.save();
        canvas.translate(4.2, -1.2);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 3.1,
          innerRadius: 1.4,
          paint: Paint()..color = const Color(0xFFFFB703),
        );
        canvas.restore();
        canvas.drawCircle(const Offset(0, 4.5), 2.8, ink);
        break;

      case AstronautMood.giggling:
        final eyeStroke = Paint()
          ..color = const Color(0xFF283044)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(-4, 0), width: 5, height: 4),
          math.pi,
          math.pi,
          false,
          eyeStroke,
        );
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(4, 0), width: 5, height: 4),
          math.pi,
          math.pi,
          false,
          eyeStroke,
        );
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(0, 3.5), width: 8, height: 6),
          0,
          math.pi,
          true,
          ink,
        );
        break;

      case AstronautMood.excited:
        canvas.drawCircle(const Offset(-4, -1.5), 2.2, ink);
        canvas.drawCircle(const Offset(4, -1.5), 2.2, ink);
        canvas.drawCircle(const Offset(0, 4.8), 3.0, ink);
        break;

      case AstronautMood.waving:
        canvas.drawCircle(const Offset(-4, -1), 1.9, ink);
        canvas.drawCircle(const Offset(4, -1), 1.9, ink);
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(0, 2.5), width: 9, height: 6),
          0.1,
          math.pi - 0.2,
          false,
          Paint()
            ..color = const Color(0xFF283044)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round,
        );
        final wave = math.sin(t * 10.0) * 3.0;
        canvas.drawCircle(
          Offset(10.5, 6.5 + wave),
          3.4,
          Paint()..color = Colors.white,
        );
        break;

      case AstronautMood.dancing:
        // Golden bridge connecting the cool star-sunglasses!
        canvas.drawLine(
          const Offset(-2, -1.2),
          const Offset(2, -1.2),
          Paint()
            ..color = const Color(0xFFFFD63B)
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round,
        );
        // Star-shaped golden-rimmed dark sunglasses.
        for (final gx in [-5.0, 5.0]) {
          canvas.save();
          canvas.translate(gx, -1.2);
          WorldObjectsPainter.drawStarShape(
            canvas,
            outerRadius: 6.2,
            innerRadius: 3.1,
            paint: Paint()..color = const Color(0xFFFFD63B),
          );
          WorldObjectsPainter.drawStarShape(
            canvas,
            outerRadius: 4.5,
            innerRadius: 2.2,
            paint: Paint()..color = const Color(0xFF1D2238),
          );
          canvas.drawCircle(
            const Offset(-1.2, -1.4),
            1.1,
            Paint()..color = Colors.white.withValues(alpha: 0.85),
          );
          canvas.restore();
        }
        // Big happy grin!
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(0, 4.0), width: 9.5, height: 6.5),
          0,
          math.pi,
          true,
          ink,
        );
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(0, 5.2), width: 5.5, height: 3.2),
          0.1,
          math.pi - 0.2,
          true,
          Paint()..color = const Color(0xFFFF7A96),
        );
        break;

      case AstronautMood.happy:
        canvas.drawCircle(const Offset(-4, -1), 1.9, ink);
        canvas.drawCircle(const Offset(4, -1), 1.9, ink);
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(0, 2.5), width: 8, height: 5.5),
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

    canvas.restore();
  }

  static void _drawHeart(Canvas canvas, Offset center, double size, Paint paint) {
    final w = size * 0.52;
    final h = size * 0.48;
    final path = Path()
      ..moveTo(center.dx, center.dy + h * 0.9)
      ..cubicTo(
        center.dx - w * 1.45,
        center.dy + h * 0.1,
        center.dx - w * 1.25,
        center.dy - h * 1.05,
        center.dx,
        center.dy - h * 0.28,
      )
      ..cubicTo(
        center.dx + w * 1.25,
        center.dy - h * 1.05,
        center.dx + w * 1.45,
        center.dy + h * 0.1,
        center.dx,
        center.dy + h * 0.9,
      )
      ..close();
    canvas.drawPath(path, paint);
  }
}
