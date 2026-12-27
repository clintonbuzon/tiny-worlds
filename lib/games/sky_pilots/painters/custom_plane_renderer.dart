import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/plane_design.dart';

/// Shared storybook vector renderer for customizable airplanes across the
/// Plane Builder creator, 5×2 option thumbnail grid, and Sky Pilots gameplay.
///
/// Canonical airplane coordinate frame centered at `(0, 0)` (fuselage center),
/// facing RIGHT:
/// - Nose sits at `x = +64` with spinning propeller & shiny spinner cone
/// - Tail extends left to `x = -62`
/// - Cockpit sits around `(6, -18)` where the animated pilot peeks out
/// - Wings attach cleanly in two depth passes (back wing behind body, front
///   wing over side) so all 10 bodies × 10 wings × 10 pilots compose cleanly.
class CustomPlaneRenderer {
  const CustomPlaneRenderer._();

  static const double noseX = 64.0;
  static const double tailX = -62.0;

  static const List<Color> _rainbowColors = <Color>[
    Color(0xFFFF595E),
    Color(0xFFFF924C),
    Color(0xFFFFCA3A),
    Color(0xFF4CD964),
    Color(0xFF22C3E6),
    Color(0xFF4A7CFF),
    Color(0xFFA66BFF),
  ];

  static Paint _outline([double width = 2.0, double alpha = 0.58]) {
    return Paint()
      ..color = const Color(0xFF1E2942).withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
  }

  /// Helper to draw a crisp 5-point star centered at the current canvas origin.
  static void drawStarShape(
    Canvas canvas, {
    required double outerRadius,
    required double innerRadius,
    required Paint paint,
    int points = 5,
  }) {
    final path = Path();
    final step = math.pi / points;
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerRadius : innerRadius;
      final angle = -math.pi / 2 + i * step;
      final x = math.cos(angle) * r;
      final y = math.sin(angle) * r;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  static void _drawHeartPath(Canvas canvas, double r, Paint paint) {
    final path = Path()
      ..moveTo(0, r * 0.92)
      ..cubicTo(-r * 1.15, r * 0.15, -r * 1.1, -r * 0.85, 0, -r * 0.25)
      ..cubicTo(r * 1.1, -r * 0.85, r * 1.15, r * 0.15, 0, r * 0.92)
      ..close();
    canvas.drawPath(path, paint);
  }

  /// Paints the complete custom airplane with optional trail preview, turbo
  /// afterburner flames, headlight cone, 2-pass wings, animated pilot, body,
  /// spinning propeller, and bouncy honk music notes.
  static void paintPlane(
    Canvas canvas, {
    required PlaneDesign design,
    required double elapsedTime,
    double pitchAngle = 0.0,
    double propellerAngle = 0.0,
    double honkSquash = 0.0,
    bool isTurbo = false,
    bool headlightOn = false,
    bool showTrailPreview = false,
  }) {
    final bodyIdx = design.bodyIndex.clamp(0, 9);
    final wingsIdx = design.wingsIndex.clamp(0, 9);
    final pilotIdx = design.pilotIndex.clamp(0, 9);
    final trailIdx = design.trailIndex.clamp(0, 9);
    final squash = honkSquash.clamp(0.0, 1.0);

    canvas.save();
    canvas.rotate(pitchAngle);

    if (squash > 0.0) {
      canvas.scale(1.0 + 0.08 * squash, 1.0 - 0.07 * squash);
    }

    // 1. Optional looping animated trail preview behind the tail (x < -64).
    if (showTrailPreview) {
      _paintTrailPreview(
        canvas,
        trailIndex: trailIdx,
        elapsedTime: elapsedTime,
      );
    }

    // 2. Optional turbo rainbow/golden afterburner flames behind tail (x < -58).
    if (isTurbo) {
      _paintTurboAfterburner(canvas, elapsedTime);
    }

    // 3. Optional warm golden nose headlight beam cone pointing forward (+x).
    if (headlightOn) {
      _paintHeadlightBeam(canvas, elapsedTime);
    }

    // 4. Back wing / upper strut behind fuselage for crisp 3D depth.
    _paintBackWing(canvas, wingsIdx, elapsedTime, propellerAngle);

    // 5. Cheerful animated Pilot seated in the cockpit around (6, -18).
    canvas.save();
    canvas.translate(6.0, -18.0 + math.sin(elapsedTime * 3.8) * 1.1);
    _paintPilot(canvas, pilotIdx, elapsedTime);
    canvas.restore();

    // 6. Fuselage / Body (includes tail fin, cockpit rim & windshield).
    _paintBody(canvas, bodyIdx, elapsedTime);

    // 7. Front wing cleanly over the side of the fuselage.
    _paintFrontWing(canvas, wingsIdx, elapsedTime, propellerAngle);

    // 8. Spinning front propeller blade blur & shiny nose spinner cone.
    _paintPropeller(canvas, bodyIdx, propellerAngle);

    // 9. Bright nose headlamp bulb when headlight is on.
    if (headlightOn) {
      _paintHeadlightLamp(canvas, elapsedTime);
    }

    // 10. Playful bouncy musical notes floating above cockpit on honk/tap!
    if (squash > 0.05) {
      _paintHonkNotes(canvas, squash, elapsedTime);
    }

    canvas.restore();
  }

  static void _paintTrailPreview(
    Canvas canvas, {
    required int trailIndex,
    required double elapsedTime,
  }) {
    final opt = PlaneDesignCatalog.optionAt(PlanePartArea.trail, trailIndex);
    for (int i = 0; i < 6; i++) {
      final progress = (elapsedTime * 0.78 + i / 6.0) % 1.0;
      final px = -70.0 - progress * 86.0;
      final py =
          2.0 + math.sin(elapsedTime * 4.5 + i * 1.25) * 6.5 - progress * 3.0;
      paintTrailParticle(
        canvas,
        Offset(px, py),
        trailIndex: trailIndex,
        progress: progress,
        size: 16.0 + (i % 2) * 3.5,
        colorArgb: i.isEven ? opt.primaryColorArgb : opt.accentColorArgb,
        seedAngle: i * 1.12 + 0.4,
      );
    }
  }

  static void _paintTurboAfterburner(Canvas canvas, double elapsedTime) {
    final flicker = 0.88 + 0.16 * math.sin(elapsedTime * 28.0);
    final pulse = 0.92 + 0.12 * math.cos(elapsedTime * 21.0);

    // Soft outer rainbow glow halo.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-80.0 * flicker, 2.0),
        width: 58.0 * flicker,
        height: 28.0 * pulse,
      ),
      Paint()
        ..color = const Color(0xFFFF8C24).withValues(alpha: 0.42)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    // Rainbow flame ribbons streaming behind the tail.
    const flameColors = <Color>[
      Color(0xFFFF4D6D),
      Color(0xFFFF9E00),
      Color(0xFFFFE156),
      Color(0xFF4CC9F0),
    ];
    for (int i = 0; i < flameColors.length; i++) {
      final len = (50.0 - i * 8.5) * flicker;
      final spread = (13.0 - i * 2.4) * pulse;
      final wave = math.sin(elapsedTime * 24.0 + i * 1.4) * 2.2;
      final flame = Path()
        ..moveTo(-58, -spread * 0.55)
        ..quadraticBezierTo(-58 - len * 0.52, -spread + wave, -58 - len, wave)
        ..quadraticBezierTo(
          -58 - len * 0.52,
          spread + wave,
          -58,
          spread * 0.55,
        )
        ..close();
      canvas.drawPath(
        flame,
        Paint()..color = flameColors[i].withValues(alpha: 0.92),
      );
    }

    // White-hot core spear.
    final core = Path()
      ..moveTo(-58, -4.0)
      ..quadraticBezierTo(-74, -5.0, -86 * pulse, 0.5)
      ..quadraticBezierTo(-74, 6.0, -58, 4.5)
      ..close();
    canvas.drawPath(core, Paint()..color = const Color(0xFFFFFFE8));
  }

  static void _paintHeadlightBeam(Canvas canvas, double elapsedTime) {
    final flicker = 0.90 + 0.10 * math.sin(elapsedTime * 10.0);
    const lx = 62.0;
    const ly = 8.0;

    final cone = Path()
      ..moveTo(lx, ly - 4)
      ..lineTo(lx + 108, ly - 38)
      ..lineTo(lx + 108, ly + 40)
      ..lineTo(lx, ly + 5)
      ..close();
    canvas.drawPath(
      cone,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            const Color(0xFFFFF59D).withValues(alpha: 0.55 * flicker),
            const Color(0xFFFFD54F).withValues(alpha: 0.22 * flicker),
            Colors.transparent,
          ],
        ).createShader(const Rect.fromLTWH(lx, ly - 40, 110, 82))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  static void _paintHeadlightLamp(Canvas canvas, double elapsedTime) {
    final flicker = 0.90 + 0.10 * math.sin(elapsedTime * 10.0);
    const center = Offset(60.0, 9.0);
    canvas.drawCircle(
      center,
      10.5 * flicker,
      Paint()
        ..color = const Color(0xFFFFE57F).withValues(alpha: 0.55 * flicker)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(center, 4.6, Paint()..color = const Color(0xFFFFFDE0));
    canvas.drawCircle(center, 4.6, _outline(1.4, 0.65));
  }

  static void _paintHonkNotes(
    Canvas canvas,
    double squash,
    double elapsedTime,
  ) {
    const colors = <Color>[
      Color(0xFFFF5C8A),
      Color(0xFFFFD83B),
      Color(0xFF42E2FF),
    ];
    for (int i = 0; i < 3; i++) {
      final rise = (1.0 - squash) * 18.0 + i * 6.5;
      final sway = math.sin(elapsedTime * 10.5 + i * 2.0) * 5.0;
      final x = -10.0 + i * 18.0 + sway;
      final y = -50.0 - rise - math.sin(squash * math.pi) * 10.0;
      final alpha = (squash * 1.15).clamp(0.0, 1.0);
      final noteColor = colors[i].withValues(alpha: alpha);

      final halo = Paint()
        ..color = Colors.white.withValues(alpha: 0.92 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final stroke = Paint()
        ..color = noteColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(math.sin(elapsedTime * 8.0 + i) * 0.22);
      canvas.scale(0.85 + 0.2 * squash);
      final stem = Path()
        ..moveTo(2.0, 4.5)
        ..lineTo(2.0, -7.5)
        ..quadraticBezierTo(8.0, -5.0, 7.0, 0.5);
      canvas.drawPath(stem, halo);
      canvas.drawCircle(
        const Offset(-2.0, 5.2),
        5.0,
        Paint()..color = Colors.white.withValues(alpha: 0.92 * alpha),
      );
      canvas.drawPath(stem, stroke);
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(-2.0, 5.2), width: 7.4, height: 5.4),
        Paint()..color = noteColor,
      );
      canvas.restore();
    }
  }

  // ---------------------------------------------------------------------------
  // 10 DISTINCT BODY / FUSELAGE DESIGNS (tail x = -62, nose x = +64)
  // ---------------------------------------------------------------------------
  static Path _standardFuselagePath() {
    return Path()
      ..moveTo(-58, -3)
      // Tail fin rising at the left.
      ..lineTo(-56, -26)
      ..quadraticBezierTo(-44, -27, -36, -12)
      // Upper dorsal spine leading to cockpit opening.
      ..lineTo(-10, -14)
      // Cockpit recess dip so the pilot sits snugly inside.
      ..quadraticBezierTo(6, -10, 22, -16)
      // Rounded engine cowling to nose (+64).
      ..quadraticBezierTo(52, -18, 63, -4)
      ..quadraticBezierTo(65, 2, 62, 10)
      // Smooth cheerful belly curving back to tail.
      ..quadraticBezierTo(44, 21, 8, 20)
      ..quadraticBezierTo(-28, 18, -56, 7)
      ..quadraticBezierTo(-62, 3, -58, -3)
      ..close();
  }

  static void _paintBody(Canvas canvas, int index, double elapsedTime) {
    final outline = _outline(2.1, 0.62);

    switch (index) {
      case 0: // Classic Biplane (coral-red & cream vintage fuselage with roundels)
        final body = _standardFuselagePath();
        canvas.drawPath(body, Paint()..color = const Color(0xFFE6483B));
        canvas.save();
        canvas.clipPath(body);
        // Cream vintage racing stripe & belly trim.
        canvas.drawRect(
          const Rect.fromLTWH(-64, 3, 130, 8),
          Paint()..color = const Color(0xFFFFF5E1),
        );
        // Vintage dark nose cowling ring.
        canvas.drawRect(
          const Rect.fromLTWH(51, -20, 16, 42),
          Paint()..color = const Color(0xFFFFD54F),
        );
        canvas.restore();
        canvas.drawPath(body, outline);

        // Classic vintage roundel badge on rear fuselage!
        canvas.drawCircle(
          const Offset(-25, 3),
          8.0,
          Paint()..color = const Color(0xFF1E56A0),
        );
        canvas.drawCircle(
          const Offset(-25, 3),
          5.3,
          Paint()..color = const Color(0xFFFFF5E1),
        );
        canvas.drawCircle(
          const Offset(-25, 3),
          2.8,
          Paint()..color = const Color(0xFFE6483B),
        );
        canvas.drawCircle(const Offset(-25, 3), 8.0, _outline(1.4, 0.55));
        break;

      case 1: // Sky Jet (sleek blue & silver streamlined jet with cockpit stripe)
        final jet = Path()
          ..moveTo(-60, -2)
          ..lineTo(-57, -29)
          ..quadraticBezierTo(-42, -28, -32, -11)
          ..lineTo(-8, -14)
          ..quadraticBezierTo(6, -10, 22, -16)
          ..quadraticBezierTo(48, -16, 64, 1)
          ..quadraticBezierTo(52, 16, 12, 18)
          ..quadraticBezierTo(-26, 17, -58, 7)
          ..quadraticBezierTo(-63, 3, -60, -2)
          ..close();
        canvas.drawPath(jet, Paint()..color = const Color(0xFF289EF5));
        canvas.save();
        canvas.clipPath(jet);
        // Sleek silver-white upper highlight & racing stripe.
        canvas.drawRect(
          const Rect.fromLTWH(-64, 4, 132, 16),
          Paint()..color = const Color(0xFFEAF6FF),
        );
        canvas.drawRect(
          const Rect.fromLTWH(-64, 1, 132, 4.5),
          Paint()..color = const Color(0xFFFFD54F),
        );
        // Tail accent stripe.
        canvas.drawRect(
          const Rect.fromLTWH(-60, -24, 24, 5),
          Paint()..color = const Color(0xFFFF595E),
        );
        canvas.restore();
        canvas.drawPath(jet, outline);
        // Tiny porthole windows on side.
        for (final wx in const <double>[-26.0, -14.0]) {
          canvas.drawCircle(
            Offset(wx, -1.5),
            3.2,
            Paint()..color = const Color(0xFF9DF0FF),
          );
          canvas.drawCircle(Offset(wx, -1.5), 3.2, _outline(1.3, 0.55));
        }
        break;

      case 2: // Bumblebee (plump sunny yellow fuselage with bold dark stripes & stinger)
        // Cute stinger tail!
        final stinger = Path()
          ..moveTo(-53, -3)
          ..lineTo(-65, 2)
          ..lineTo(-53, 8)
          ..close();
        canvas.drawPath(stinger, Paint()..color = const Color(0xFF2B3144));
        canvas.drawPath(stinger, outline);

        final bee = Path()
          ..moveTo(-54, -2)
          ..quadraticBezierTo(-50, -22, -38, -15)
          ..lineTo(-10, -15)
          ..quadraticBezierTo(6, -10, 22, -16)
          ..quadraticBezierTo(52, -20, 63, -2)
          ..quadraticBezierTo(65, 9, 52, 17)
          ..quadraticBezierTo(24, 23, -12, 20)
          ..quadraticBezierTo(-44, 17, -54, 6)
          ..close();
        canvas.drawPath(bee, Paint()..color = const Color(0xFFFFD93D));
        canvas.save();
        canvas.clipPath(bee);
        // Bold dark bumblebee stripes.
        for (final sx in const <double>[-38.0, -18.0, 2.0, 24.0]) {
          canvas.drawRect(
            Rect.fromLTWH(sx, -24, 10.5, 50),
            Paint()..color = const Color(0xFF2B3144),
          );
        }
        canvas.restore();
        canvas.drawPath(bee, outline);
        // Cute rosy cheek & happy eye near the bee nose!
        canvas.drawCircle(
          const Offset(47, -2),
          3.4,
          Paint()..color = const Color(0xFF1E2942),
        );
        canvas.drawCircle(
          const Offset(48.2, -3.2),
          1.2,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          const Offset(42, 4.5),
          4.0,
          Paint()..color = const Color(0xFFFF85A1).withValues(alpha: 0.72),
        );
        break;

      case 3: // Unicorn Wing (pearl white fuselage, pastel pink saddle, golden unicorn horn!)
        // Shimmering golden spiral unicorn horn rising proudly from the nose!
        final horn = Path()
          ..moveTo(49, -11)
          ..lineTo(79, -27)
          ..lineTo(59, -4)
          ..close();
        canvas.drawPath(
          horn,
          Paint()
            ..shader = const LinearGradient(
              colors: [Color(0xFFFFE57F), Color(0xFFFFB72B)],
            ).createShader(const Rect.fromLTWH(49, -27, 30, 24)),
        );
        canvas.drawLine(
          const Offset(56, -12),
          const Offset(61, -8),
          _outline(1.3, 0.5),
        );
        canvas.drawLine(
          const Offset(63, -17),
          const Offset(67, -13),
          _outline(1.3, 0.5),
        );
        canvas.drawPath(horn, outline);

        // Rainbow flowing mane tuft behind tail fin.
        final maneColors = const <Color>[
          Color(0xFFFF85C8),
          Color(0xFF7CE8FF),
          Color(0xFFFFE156),
        ];
        for (int m = 0; m < 3; m++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(-54 - m * 3.0, -18 + m * 5.0),
              width: 14,
              height: 8,
            ),
            Paint()..color = maneColors[m],
          );
        }

        final uni = _standardFuselagePath();
        canvas.drawPath(uni, Paint()..color = const Color(0xFFFFF8FF));
        canvas.save();
        canvas.clipPath(uni);
        // Pastel pink magical saddle & lower rainbow shimmer.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-20, -16, 46, 20),
            const Radius.circular(10),
          ),
          Paint()..color = const Color(0xFFFFA8DC),
        );
        canvas.drawRect(
          const Rect.fromLTWH(-64, 12, 130, 10),
          Paint()..color = const Color(0xFFEAD4FF),
        );
        canvas.restore();
        canvas.drawPath(uni, outline);
        // Sparkling golden star decal on flank.
        canvas.save();
        canvas.translate(-26, 3);
        drawStarShape(
          canvas,
          outerRadius: 6.5,
          innerRadius: 3.0,
          paint: Paint()..color = const Color(0xFFFFD54F),
        );
        canvas.restore();
        // Cute friendly unicorn eye & rosy cheek.
        canvas.drawCircle(
          const Offset(45, -2),
          3.2,
          Paint()..color = const Color(0xFF3E2C5E),
        );
        canvas.drawCircle(
          const Offset(46, -3),
          1.1,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          const Offset(39, 4),
          3.8,
          Paint()..color = const Color(0xFFFF85C8).withValues(alpha: 0.65),
        );
        break;

      case 4: // Shark Jet (ocean-blue hull, friendly grinning white shark teeth & dorsal fin!)
        // Playful dorsal shark fin on back!
        final dorsal = Path()
          ..moveTo(-26, -13)
          ..quadraticBezierTo(-22, -31, -11, -28)
          ..quadraticBezierTo(-15, -18, -10, -14)
          ..close();
        canvas.drawPath(dorsal, Paint()..color = const Color(0xFF1A65A3));
        canvas.drawPath(dorsal, outline);

        final shark = Path()
          ..moveTo(-60, -2)
          ..lineTo(-59, -27)
          ..quadraticBezierTo(-45, -24, -36, -10)
          ..lineTo(-10, -14)
          ..quadraticBezierTo(6, -10, 22, -16)
          ..quadraticBezierTo(52, -18, 64, 0)
          ..quadraticBezierTo(56, 17, 14, 20)
          ..quadraticBezierTo(-28, 18, -58, 7)
          ..close();
        canvas.drawPath(shark, Paint()..color = const Color(0xFF247DC4));
        canvas.save();
        canvas.clipPath(shark);
        // Crisp white shark belly.
        canvas.drawRect(
          const Rect.fromLTWH(-64, 7, 132, 16),
          Paint()..color = const Color(0xFFFFFFFF),
        );
        // Friendly grinning red mouth with white zig-zag shark teeth!
        final mouth = Path()
          ..moveTo(35, 3)
          ..quadraticBezierTo(52, 2, 62, 5)
          ..quadraticBezierTo(52, 16, 36, 12)
          ..close();
        canvas.drawPath(mouth, Paint()..color = const Color(0xFFE64855));
        final teeth = Path()
          ..moveTo(38, 4)
          ..lineTo(42, 9)
          ..lineTo(46, 4)
          ..lineTo(50, 9.5)
          ..lineTo(54, 4.5)
          ..lineTo(58, 9)
          ..lineTo(60, 5)
          ..close();
        canvas.drawPath(teeth, Paint()..color = Colors.white);
        canvas.restore();
        canvas.drawPath(shark, outline);

        // Friendly bright eye & 3 cute gill lines.
        canvas.drawCircle(
          const Offset(45, -4),
          4.2,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          const Offset(46.2, -4),
          2.3,
          Paint()..color = const Color(0xFF1E2942),
        );
        final gillPaint = _outline(1.8, 0.55);
        for (int g = 0; g < 3; g++) {
          final gx = 24.0 + g * 4.5;
          canvas.drawArc(
            Rect.fromCenter(center: Offset(gx, 2), width: 5, height: 10),
            -0.9,
            1.8,
            false,
            gillPaint,
          );
        }
        break;

      case 5: // Dragon Flyer (emerald green scaled fuselage, golden belly, smiling dragon nose)
        // Golden dragon spine ridges along the tail!
        for (int r = 0; r < 3; r++) {
          final rx = -34.0 + r * 9.0;
          final ridge = Path()
            ..moveTo(rx - 4, -13)
            ..lineTo(rx, -22)
            ..lineTo(rx + 4, -13)
            ..close();
          canvas.drawPath(ridge, Paint()..color = const Color(0xFFFFCA3A));
          canvas.drawPath(ridge, _outline(1.5, 0.58));
        }
        final dragon = _standardFuselagePath();
        canvas.drawPath(dragon, Paint()..color = const Color(0xFF2BB673));
        canvas.save();
        canvas.clipPath(dragon);
        // Warm golden segmented belly!
        canvas.drawRect(
          const Rect.fromLTWH(-64, 8, 130, 14),
          Paint()..color = const Color(0xFFFFCA3A),
        );
        // Cute emerald dragon scales.
        final scalePaint = Paint()
          ..color = const Color(0xFF1F8F57)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8;
        for (final sx in const <double>[-30.0, -18.0, -6.0]) {
          canvas.drawArc(
            Rect.fromCenter(center: Offset(sx, 0), width: 10, height: 9),
            0.2,
            math.pi - 0.4,
            false,
            scalePaint,
          );
        }
        canvas.restore();
        canvas.drawPath(dragon, outline);
        // Cute golden dragon horn + smiling face near nose!
        final dHorn = Path()
          ..moveTo(38, -14)
          ..lineTo(44, -24)
          ..lineTo(47, -13)
          ..close();
        canvas.drawPath(dHorn, Paint()..color = const Color(0xFFFFCA3A));
        canvas.drawPath(dHorn, _outline(1.5, 0.6));
        canvas.drawCircle(
          const Offset(47, -3),
          3.8,
          Paint()..color = const Color(0xFFFFF59D),
        );
        canvas.drawCircle(
          const Offset(48, -3),
          2.0,
          Paint()..color = const Color(0xFF1E2942),
        );
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(51, 5), width: 12, height: 6),
          0.1,
          math.pi - 0.3,
          false,
          _outline(1.8, 0.72),
        );
        break;

      case 6: // Rainbow Glider (7-color rainbow striped aero body)
        final glider = _standardFuselagePath();
        canvas.save();
        canvas.clipPath(glider);
        const bandH = 48.0 / 7.0;
        for (int b = 0; b < 7; b++) {
          canvas.drawRect(
            Rect.fromLTWH(-66, -27 + b * bandH, 134, bandH + 1.0),
            Paint()..color = _rainbowColors[b],
          );
        }
        // Soft glossy white aero stripe along top.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(28, -9), width: 42, height: 7),
          Paint()..color = Colors.white.withValues(alpha: 0.35),
        );
        canvas.restore();
        canvas.drawPath(glider, outline);
        // Tiny cloud badge on tail.
        canvas.drawCircle(
          const Offset(-46, -15),
          4.5,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          const Offset(-41, -13),
          3.8,
          Paint()..color = Colors.white,
        );
        break;

      case 7: // Candy Plane (strawberry pink fuselage with dripping mint-cream frosting & sprinkles!)
        final candy = _standardFuselagePath();
        canvas.drawPath(candy, Paint()..color = const Color(0xFFFF8EC7));
        canvas.save();
        canvas.clipPath(candy);
        // Dripping mint-cream frosting along top half!
        final frosting = Path()
          ..moveTo(-64, -30)
          ..lineTo(68, -30)
          ..lineTo(68, 2)
          ..quadraticBezierTo(54, 12, 44, 1)
          ..quadraticBezierTo(34, 13, 24, 2)
          ..quadraticBezierTo(12, 12, 0, 1)
          ..quadraticBezierTo(-14, 12, -26, 2)
          ..quadraticBezierTo(-40, 12, -52, 0)
          ..lineTo(-64, 2)
          ..close();
        canvas.drawPath(frosting, Paint()..color = const Color(0xFF7CF0D6));
        canvas.drawPath(frosting, _outline(1.4, 0.38));
        // Colorful sprinkles!
        const sprinkles = <(double, double, Color)>[
          (-46, -14, Color(0xFFFFE156)),
          (-28, -4, Color(0xFFFF595E)),
          (-14, -8, Color(0xFFFFE156)),
          (32, -8, Color(0xFFB378FF)),
          (46, -4, Color(0xFFFF595E)),
          (38, 10, Color(0xFFFFFFFF)),
          (-24, 10, Color(0xFFFFE156)),
        ];
        for (final (sx, sy, col) in sprinkles) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(sx, sy), width: 6.5, height: 2.8),
              const Radius.circular(1.4),
            ),
            Paint()..color = col,
          );
        }
        canvas.restore();
        canvas.drawPath(candy, outline);
        break;

      case 8: // Rescue Plane (hi-vis bright orange fuselage with crisp white stripe & rescue cross badge)
        final rescue = _standardFuselagePath();
        canvas.drawPath(rescue, Paint()..color = const Color(0xFFFF7A26));
        canvas.save();
        canvas.clipPath(rescue);
        // Crisp white rescue stripe.
        canvas.drawRect(
          const Rect.fromLTWH(-64, 1, 132, 9),
          Paint()..color = Colors.white,
        );
        // Navy high-contrast belly.
        canvas.drawRect(
          const Rect.fromLTWH(-64, 13, 132, 10),
          Paint()..color = const Color(0xFF23395D),
        );
        canvas.restore();
        canvas.drawPath(rescue, outline);

        // Rescue cross badge in white medallion.
        canvas.drawCircle(
          const Offset(-24, 2),
          8.5,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(const Offset(-24, 2), 8.5, _outline(1.5, 0.55));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: const Offset(-24, 2), width: 10, height: 3.6),
            const Radius.circular(1.2),
          ),
          Paint()..color = const Color(0xFFE53935),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: const Offset(-24, 2), width: 3.6, height: 10),
            const Radius.circular(1.2),
          ),
          Paint()..color = const Color(0xFFE53935),
        );
        break;

      case 9: // Starfighter (royal purple cosmic hull with golden star emblems & glowing trim)
        final star = Path()
          ..moveTo(-60, -2)
          ..lineTo(-58, -29)
          ..quadraticBezierTo(-42, -26, -34, -11)
          ..lineTo(-8, -14)
          ..quadraticBezierTo(6, -10, 22, -16)
          ..quadraticBezierTo(50, -18, 64, 0)
          ..quadraticBezierTo(52, 18, 12, 19)
          ..quadraticBezierTo(-28, 18, -58, 7)
          ..close();
        canvas.drawPath(star, Paint()..color = const Color(0xFF7B57E8));
        canvas.save();
        canvas.clipPath(star);
        // Deep cosmic belly & glowing cyan trim line.
        canvas.drawRect(
          const Rect.fromLTWH(-64, 10, 132, 12),
          Paint()..color = const Color(0xFF42299C),
        );
        final pulse = 0.72 + 0.28 * math.sin(elapsedTime * 5.0);
        canvas.drawRect(
          const Rect.fromLTWH(-64, 7, 132, 3.2),
          Paint()..color = const Color(0xFF56E6FF).withValues(alpha: pulse),
        );
        canvas.restore();
        canvas.drawPath(star, outline);
        // Golden star emblems on fuselage & tail!
        canvas.save();
        canvas.translate(-25, -1);
        drawStarShape(
          canvas,
          outerRadius: 7.2,
          innerRadius: 3.3,
          paint: Paint()..color = const Color(0xFFFFDE59),
        );
        canvas.restore();
        canvas.save();
        canvas.translate(-47, -16);
        drawStarShape(
          canvas,
          outerRadius: 4.5,
          innerRadius: 2.1,
          paint: Paint()..color = const Color(0xFFFFDE59),
        );
        canvas.restore();
        break;
    }

    // Horizontal tail stabilizer fin on all planes.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-57, -1, 18, 6.5),
        const Radius.circular(3.2),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-57, -1, 18, 6.5),
        const Radius.circular(3.2),
      ),
      _outline(1.5, 0.55),
    );

    // Cozy padded cockpit rim & angled translucent windshield framing the pilot!
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-8, -16.5, 29, 6.0),
        const Radius.circular(3.0),
      ),
      Paint()..color = const Color(0xFF4E342E),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-8, -16.5, 29, 6.0),
        const Radius.circular(3.0),
      ),
      _outline(1.4, 0.65),
    );

    final windshield = Path()
      ..moveTo(19, -15)
      ..lineTo(25, -25)
      ..lineTo(29, -24)
      ..lineTo(24, -14)
      ..close();
    canvas.drawPath(
      windshield,
      Paint()..color = const Color(0xFFCFF7FF).withValues(alpha: 0.78),
    );
    canvas.drawPath(windshield, _outline(1.5, 0.65));
  }

  // ---------------------------------------------------------------------------
  // 10 DISTINCT WING DESIGNS (2-pass: back wing behind body, front wing over side)
  // ---------------------------------------------------------------------------
  static void _paintBackWing(
    Canvas canvas,
    int index,
    double elapsedTime,
    double propellerAngle,
  ) {
    final outline = _outline(1.9, 0.56);

    switch (index) {
      case 0: // Classic Wings
        final back = Path()
          ..moveTo(8, -12)
          ..quadraticBezierTo(18, -30, 32, -28)
          ..quadraticBezierTo(38, -22, 26, -12)
          ..close();
        canvas.drawPath(back, Paint()..color = const Color(0xFFD93B32));
        canvas.drawPath(back, outline);
        break;

      case 1: // Double Biplane (iconic upper wing + struts!)
        // Rear strut behind cockpit.
        canvas.drawLine(
          const Offset(24, -36),
          const Offset(20, -10),
          Paint()
            ..color = const Color(0xFF7D4822)
            ..strokeWidth = 3.2
            ..strokeCap = StrokeCap.round,
        );
        // Upper biplane wing elevated cleanly forward-above nose so pilot stays clear!
        final upper = RRect.fromRectAndRadius(
          const Rect.fromLTWH(10, -45, 38, 11),
          const Radius.circular(5.5),
        );
        canvas.drawRRect(upper, Paint()..color = const Color(0xFFE85A4F));
        canvas.drawRect(
          const Rect.fromLTWH(16, -44, 26, 4),
          Paint()..color = const Color(0xFFFFF3D6),
        );
        canvas.drawRRect(upper, outline);
        break;

      case 2: // Swept Jet
        final back = Path()
          ..moveTo(-2, -11)
          ..lineTo(-22, -31)
          ..lineTo(8, -29)
          ..lineTo(24, -12)
          ..close();
        canvas.drawPath(back, Paint()..color = const Color(0xFF2196E8));
        canvas.drawPath(back, outline);
        break;

      case 3: // Rainbow Wings
        final back = Path()
          ..moveTo(-6, -12)
          ..quadraticBezierTo(8, -36, 30, -28)
          ..lineTo(22, -12)
          ..close();
        canvas.save();
        canvas.clipPath(back);
        for (int b = 0; b < 5; b++) {
          canvas.drawRect(
            Rect.fromLTWH(-8, -36 + b * 5.0, 42, 5.5),
            Paint()..color = _rainbowColors[b],
          );
        }
        canvas.restore();
        canvas.drawPath(back, outline);
        break;

      case 4: // Butterfly Wings (giant whimsical fluttering upper wing!)
        final flap = math.sin(elapsedTime * 7.5) * 4.5;
        final upperWing = Path()
          ..moveTo(4, -10)
          ..cubicTo(-16, -42 + flap, -42, -52 + flap, -36, -24 + flap * 0.5)
          ..cubicTo(-30, -10, -6, -8, 4, -10)
          ..close();
        canvas.drawPath(upperWing, Paint()..color = const Color(0xFFFF7CE5));
        canvas.drawCircle(
          Offset(-24, -30 + flap * 0.7),
          7.0,
          Paint()..color = const Color(0xFF7AE8FF),
        );
        canvas.drawCircle(
          Offset(-16, -20 + flap * 0.5),
          3.8,
          Paint()..color = const Color(0xFFFFE156),
        );
        canvas.drawPath(upperWing, outline);
        break;

      case 5: // Star Wings
        final back = Path()
          ..moveTo(-4, -12)
          ..lineTo(8, -34)
          ..lineTo(30, -26)
          ..lineTo(22, -12)
          ..close();
        canvas.drawPath(back, Paint()..color = const Color(0xFF5338CC));
        canvas.drawPath(back, outline);
        break;

      case 6: // Rocket Boosters
        final back = Path()
          ..moveTo(0, -12)
          ..lineTo(14, -31)
          ..lineTo(30, -25)
          ..lineTo(22, -12)
          ..close();
        canvas.drawPath(back, Paint()..color = const Color(0xFFE65319));
        canvas.drawPath(back, outline);
        // Back mini booster pod.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(8, -31, 18, 8),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFFFFD54F),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(8, -31, 18, 8),
            const Radius.circular(4),
          ),
          _outline(1.5, 0.58),
        );
        break;

      case 7: // Feather Wings (layered angel feathers behind body)
        final flap = math.sin(elapsedTime * 4.2) * 2.5;
        for (int f = 0; f < 3; f++) {
          canvas.save();
          canvas.translate(-2.0 + f * 6.0, -16.0 - f * 4.5 + flap * 0.6);
          canvas.rotate(-0.45 + f * 0.14);
          final feather = RRect.fromRectAndRadius(
            const Rect.fromLTWH(-18, -5, 28, 10),
            const Radius.circular(5),
          );
          canvas.drawRRect(
            feather,
            Paint()
              ..color = f.isEven
                  ? const Color(0xFFFFFCF5)
                  : const Color(0xFFFFE7A0),
          );
          canvas.drawRRect(feather, _outline(1.5, 0.55));
          canvas.restore();
        }
        break;

      case 8: // Turbo Props (back wing with spinning mini prop)
        final back = Path()
          ..moveTo(4, -12)
          ..lineTo(16, -30)
          ..lineTo(32, -26)
          ..lineTo(24, -12)
          ..close();
        canvas.drawPath(back, Paint()..color = const Color(0xFF199EB0));
        canvas.drawPath(back, outline);
        // Mini pod + spinning blade blur.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(16, -30, 14, 7),
            const Radius.circular(3.5),
          ),
          Paint()..color = const Color(0xFFFFB72B),
        );
        final spinH = 6.0 + 4.5 * math.sin(propellerAngle * 1.4).abs();
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(31, -26.5), width: 3.5, height: spinH * 2),
          Paint()..color = Colors.white.withValues(alpha: 0.72),
        );
        break;

      case 9: // Heart Wings (back heart wing peeking behind body)
        canvas.save();
        canvas.translate(16, -24);
        canvas.rotate(0.28);
        _drawHeartPath(canvas, 14, Paint()..color = const Color(0xFFE03E70));
        _drawHeartPath(canvas, 14, outline);
        canvas.restore();
        break;
    }
  }

  static void _paintFrontWing(
    Canvas canvas,
    int index,
    double elapsedTime,
    double propellerAngle,
  ) {
    final outline = _outline(2.0, 0.62);

    switch (index) {
      case 0: // Classic Wings (rounded red wing with yellow star decal)
        final wing = Path()
          ..moveTo(26, 4)
          ..quadraticBezierTo(18, 28, -14, 30)
          ..quadraticBezierTo(-24, 28, -18, 16)
          ..lineTo(4, 3)
          ..close();
        canvas.drawPath(wing, Paint()..color = const Color(0xFFFF594E));
        canvas.drawPath(wing, outline);
        canvas.save();
        canvas.translate(0, 17);
        drawStarShape(
          canvas,
          outerRadius: 7.2,
          innerRadius: 3.3,
          paint: Paint()..color = const Color(0xFFFFDE59),
        );
        canvas.restore();
        break;

      case 1: // Double Biplane (lower wing + struts connecting to upper wing!)
        // Twin wooden struts connecting front lower wing up toward upper wing.
        final strutPaint = Paint()
          ..color = const Color(0xFF7D4822)
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(18, 8), const Offset(22, -34), strutPaint);
        canvas.drawLine(const Offset(34, 8), const Offset(38, -34), strutPaint);

        final lower = RRect.fromRectAndRadius(
          const Rect.fromLTWH(-12, 8, 48, 13),
          const Radius.circular(6.5),
        );
        canvas.drawRRect(lower, Paint()..color = const Color(0xFFE85A4F));
        canvas.drawRect(
          const Rect.fromLTWH(-6, 13, 36, 4.5),
          Paint()..color = const Color(0xFFFFF3D6),
        );
        canvas.drawRRect(lower, outline);
        break;

      case 2: // Swept Jet (sleek swept-back cyan & white delta wing)
        final delta = Path()
          ..moveTo(28, 6)
          ..lineTo(-14, 31)
          ..lineTo(-26, 28)
          ..lineTo(2, 4)
          ..close();
        canvas.drawPath(delta, Paint()..color = const Color(0xFF39B5FF));
        canvas.save();
        canvas.clipPath(delta);
        canvas.drawLine(
          const Offset(24, 9),
          const Offset(-16, 29),
          Paint()
            ..color = Colors.white
            ..strokeWidth = 4.5,
        );
        canvas.restore();
        canvas.drawPath(delta, outline);
        break;

      case 3: // Rainbow Wings (vivid multi-band arched rainbow wing)
        final rWing = Path()
          ..moveTo(26, 4)
          ..quadraticBezierTo(16, 32, -20, 30)
          ..quadraticBezierTo(-24, 18, 2, 4)
          ..close();
        canvas.save();
        canvas.clipPath(rWing);
        for (int b = 0; b < 6; b++) {
          canvas.drawRect(
            Rect.fromLTWH(-26, 3 + b * 4.8, 56, 5.2),
            Paint()..color = _rainbowColors[b],
          );
        }
        canvas.restore();
        canvas.drawPath(rWing, outline);
        break;

      case 4: // Butterfly Wings (whimsical fluttering pink/cyan wing!)
        final flap = math.sin(elapsedTime * 7.5) * 4.5;
        final lower = Path()
          ..moveTo(20, 4)
          ..cubicTo(24, 34 - flap, -16, 44 - flap, -24, 24 - flap * 0.5)
          ..cubicTo(-26, 12, -2, 6, 20, 4)
          ..close();
        canvas.drawPath(lower, Paint()..color = const Color(0xFFFF7CE5));
        canvas.drawCircle(
          Offset(-2, 23 - flap * 0.6),
          7.5,
          Paint()..color = const Color(0xFF7AE8FF),
        );
        canvas.drawCircle(
          Offset(10, 15 - flap * 0.4),
          4.0,
          Paint()..color = const Color(0xFFFFE156),
        );
        canvas.drawPath(lower, outline);
        break;

      case 5: // Star Wings (cosmic purple wing studded with golden 5-point stars)
        final sWing = Path()
          ..moveTo(28, 5)
          ..lineTo(-10, 32)
          ..lineTo(-24, 26)
          ..lineTo(2, 4)
          ..close();
        canvas.drawPath(sWing, Paint()..color = const Color(0xFF6B4EFF));
        canvas.drawPath(sWing, outline);
        for (final (sx, sy, sr) in const <(double, double, double)>[
          (6.0, 14.0, 5.8),
          (-6.0, 22.0, 4.8),
          (-15.0, 25.0, 3.6),
        ]) {
          canvas.save();
          canvas.translate(sx, sy);
          drawStarShape(
            canvas,
            outerRadius: sr,
            innerRadius: sr * 0.46,
            paint: Paint()..color = const Color(0xFFFFE156),
          );
          canvas.restore();
        }
        break;

      case 6: // Rocket Boosters (fiery orange wing + glowing mini booster pod!)
        final rWing = Path()
          ..moveTo(26, 5)
          ..lineTo(-8, 29)
          ..lineTo(-20, 24)
          ..lineTo(4, 4)
          ..close();
        canvas.drawPath(rWing, Paint()..color = const Color(0xFFFF6F26));
        canvas.drawPath(rWing, outline);

        // Mini glowing booster flame!
        final flick = 0.85 + 0.25 * math.sin(elapsedTime * 22.0);
        final miniFlame = Path()
          ..moveTo(-14, 18)
          ..lineTo(-14 - 16 * flick, 22)
          ..lineTo(-14, 26)
          ..close();
        canvas.drawPath(miniFlame, Paint()..color = const Color(0xFFFFE156));

        // Chunky mini rocket booster pod under wing.
        final pod = RRect.fromRectAndRadius(
          const Rect.fromLTWH(-14, 16, 26, 11),
          const Radius.circular(5.5),
        );
        canvas.drawRRect(pod, Paint()..color = const Color(0xFFFFD54F));
        canvas.drawRect(
          const Rect.fromLTWH(2, 16.5, 6, 10),
          Paint()..color = const Color(0xFFE6483B),
        );
        canvas.drawRRect(pod, outline);
        break;

      case 7: // Feather Wings (graceful layered cream & gold angel feathers!)
        final flap = math.sin(elapsedTime * 4.2) * 2.5;
        for (int f = 0; f < 4; f++) {
          canvas.save();
          canvas.translate(14.0 - f * 7.5, 10.0 + f * 5.2 - flap * 0.5);
          canvas.rotate(0.28 - f * 0.08);
          final feather = RRect.fromRectAndRadius(
            const Rect.fromLTWH(-18, -5.2, 30, 10.4),
            const Radius.circular(5.2),
          );
          canvas.drawRRect(
            feather,
            Paint()
              ..color = f.isEven
                  ? const Color(0xFFFFFCF5)
                  : const Color(0xFFFFE7A0),
          );
          canvas.drawRRect(feather, _outline(1.5, 0.58));
          canvas.restore();
        }
        break;

      case 8: // Turbo Props (aqua wing with spinning wing-mounted mini propeller!)
        final tWing = Path()
          ..moveTo(26, 5)
          ..lineTo(-10, 29)
          ..lineTo(-20, 24)
          ..lineTo(4, 4)
          ..close();
        canvas.drawPath(tWing, Paint()..color = const Color(0xFF26C6DA));
        canvas.drawPath(tWing, outline);

        // Nacelle pod on front wing.
        final pod = RRect.fromRectAndRadius(
          const Rect.fromLTWH(-4, 15, 22, 10),
          const Radius.circular(5),
        );
        canvas.drawRRect(pod, Paint()..color = const Color(0xFFFFB72B));
        canvas.drawRRect(pod, outline);

        // Spinning mini propeller blur on nacelle nose!
        final spinH = 7.5 + 5.5 * math.sin(propellerAngle * 1.6).abs();
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(20, 20), width: 4.0, height: spinH * 2),
          Paint()..color = Colors.white.withValues(alpha: 0.78),
        );
        canvas.drawCircle(
          const Offset(20, 20),
          3.0,
          Paint()..color = const Color(0xFFE6483B),
        );
        break;

      case 9: // Heart Wings (adorable heart-shaped pink/rose wing!)
        canvas.save();
        canvas.translate(2, 19);
        canvas.rotate(-0.42);
        _drawHeartPath(canvas, 17, Paint()..color = const Color(0xFFFF5C8A));
        _drawHeartPath(canvas, 10, Paint()..color = const Color(0xFFFFC2DC));
        _drawHeartPath(canvas, 17, outline);
        canvas.restore();
        break;
    }
  }

  // ---------------------------------------------------------------------------
  // SPINNING FRONT PROPELLER & NOSE SPINNER (x = +64)
  // ---------------------------------------------------------------------------
  static void _paintPropeller(
    Canvas canvas,
    int bodyIndex,
    double propellerAngle,
  ) {
    final outline = _outline(1.6, 0.62);
    final spinFactor = math.sin(propellerAngle);
    final bladeHalfH = 14.0 + 13.0 * spinFactor.abs();

    // Translucent spinning propeller blur disc.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(65.5, 2.0), width: 6.5, height: 50.0),
      Paint()..color = Colors.white.withValues(alpha: 0.30),
    );

    // Dynamic spinning wooden/silver blades.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(65.5, 2.0 - bladeHalfH * 0.5),
        width: 4.5,
        height: bladeHalfH,
      ),
      Paint()..color = const Color(0xFF455A64).withValues(alpha: 0.85),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(65.5, 2.0 + bladeHalfH * 0.5),
        width: 4.5,
        height: bladeHalfH,
      ),
      Paint()..color = const Color(0xFF455A64).withValues(alpha: 0.85),
    );

    // Bright safety yellow tips on propeller blades.
    canvas.drawCircle(
      Offset(65.5, 2.0 - bladeHalfH),
      2.2,
      Paint()..color = const Color(0xFFFFE156),
    );
    canvas.drawCircle(
      Offset(65.5, 2.0 + bladeHalfH),
      2.2,
      Paint()..color = const Color(0xFFFFE156),
    );

    // Shiny nose spinner cone.
    final spinnerColor = bodyIndex == 3
        ? const Color(0xFFFF85C8)
        : (bodyIndex == 9 ? const Color(0xFFFFDE59) : const Color(0xFFE6483B));
    final cone = Path()
      ..moveTo(61, -6)
      ..quadraticBezierTo(73, 2, 61, 10)
      ..close();
    canvas.drawPath(cone, Paint()..color = spinnerColor);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(65, -0.5), width: 5.5, height: 2.5),
      Paint()..color = Colors.white.withValues(alpha: 0.65),
    );
    canvas.drawPath(cone, outline);
  }

  // ---------------------------------------------------------------------------
  // 10 DISTINCT ANIMATED PILOTS (origin = cockpit seat at (6, -18))
  // ---------------------------------------------------------------------------
  static void _paintPilot(Canvas canvas, int index, double elapsedTime) {
    final outline = _outline(1.7, 0.65);
    final wave = math.sin(elapsedTime * 7.2) * 0.35;
    final scarfFlutter = math.sin(elapsedTime * 11.0) * 3.0;
    final opt = PlaneDesignCatalog.optionAt(PlanePartArea.pilot, index);
    final scarfColor = Color(opt.accentColorArgb);

    // 1. Streaming fluttering aviator scarf blowing left behind the pilot!
    final scarfTail = Path()
      ..moveTo(-4, 2)
      ..quadraticBezierTo(-17, -3 + scarfFlutter, -29, 1 - scarfFlutter * 0.7)
      ..lineTo(-27, 7 - scarfFlutter * 0.5)
      ..quadraticBezierTo(-16, 4 + scarfFlutter * 0.7, -4, 7)
      ..close();
    canvas.drawPath(scarfTail, Paint()..color = scarfColor);
    canvas.drawPath(scarfTail, _outline(1.4, 0.55));

    // 2. Waving cheerful paw/wing!
    canvas.save();
    canvas.translate(10, 0);
    canvas.rotate(-0.65 + wave);
    final pawColor = Color(opt.primaryColorArgb);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-2, -10, 6.5, 11),
        const Radius.circular(3.2),
      ),
      Paint()..color = pawColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-2, -10, 6.5, 11),
        const Radius.circular(3.2),
      ),
      _outline(1.4, 0.58),
    );
    canvas.restore();

    // 3. Shoulders/torso tucked into cockpit.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-9, 1, 18, 10),
        const Radius.circular(5),
      ),
      Paint()..color = Color(opt.primaryColorArgb),
    );
    // Cozy scarf collar around neck.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-8, 0, 16, 5.5),
        const Radius.circular(2.7),
      ),
      Paint()..color = scarfColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-8, 0, 16, 5.5),
        const Radius.circular(2.7),
      ),
      _outline(1.3, 0.55),
    );

    // 4. Character-specific ears, head, face, & aviator cap/goggles!
    switch (index) {
      case 0: // Aviator Bear
        _drawRoundEars(canvas, const Color(0xFF9C6644), const Color(0xFFDDA57B));
        _drawPilotHead(canvas, const Color(0xFF9C6644), outline);
        // Snout muzzle.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(2.5, -5.5), width: 10, height: 7.5),
          Paint()..color = const Color(0xFFEBC3A2),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(4.0, -7.2), width: 4.2, height: 2.8),
          Paint()..color = const Color(0xFF3A2318),
        );
        _drawPilotEyesAndSmile(canvas, smileX: 2.5);
        _drawAviatorCapAndGoggles(
          canvas,
          capColor: const Color(0xFF6E4125),
          lensColor: const Color(0xFF9DF0FF),
        );
        break;

      case 1: // Ace Kitty
        _drawPointyEars(canvas, const Color(0xFFFFB76B), const Color(0xFFFF92B8));
        _drawPilotHead(canvas, const Color(0xFFFFB76B), outline);
        // Cute pink nose + whiskers.
        canvas.drawCircle(
          const Offset(3.5, -6.5),
          1.8,
          Paint()..color = const Color(0xFFFF5E9C),
        );
        final whisk = _outline(1.1, 0.6);
        canvas.drawLine(const Offset(-3, -6.5), const Offset(-8, -7.5), whisk);
        canvas.drawLine(const Offset(-3, -5.0), const Offset(-8, -4.5), whisk);
        canvas.drawLine(const Offset(8, -6.5), const Offset(13, -7.5), whisk);
        _drawPilotEyesAndSmile(canvas, smileX: 3.0);
        _drawAviatorCapAndGoggles(
          canvas,
          capColor: const Color(0xFFFF5E9C),
          lensColor: const Color(0xFFFFF59D),
        );
        break;

      case 2: // Captain Duck
        _drawPilotHead(canvas, const Color(0xFFFFDE3B), outline);
        // Cute orange duck bill pointing slightly right!
        final bill = Path()
          ..moveTo(5, -8.5)
          ..quadraticBezierTo(14.5, -7.5, 13.5, -4.5)
          ..quadraticBezierTo(10, -2.5, 4, -4)
          ..close();
        canvas.drawPath(bill, Paint()..color = const Color(0xFFFF8C24));
        canvas.drawPath(bill, _outline(1.4, 0.6));
        _drawPilotEyesAndSmile(canvas, smileX: 3.0, drawSmile: false);
        _drawAviatorCapAndGoggles(
          canvas,
          capColor: const Color(0xFF289EF5),
          lensColor: const Color(0xFFFFFFFF),
        );
        break;

      case 3: // Sky Pup (floppy ears!)
        // Left & right floppy puppy ears.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-10.5, -5.5), width: 6.5, height: 12),
          Paint()..color = const Color(0xFF8C552B),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-10.5, -5.5), width: 6.5, height: 12),
          outline,
        );
        _drawPilotHead(canvas, const Color(0xFFC68A55), outline);
        // Cute eye patch.
        canvas.drawCircle(
          const Offset(4.5, -9.5),
          4.2,
          Paint()..color = const Color(0xFF8C552B),
        );
        // Snout & glossy black puppy nose.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(3.5, -5.5), width: 9.5, height: 6.8),
          Paint()..color = const Color(0xFFFFE5C8),
        );
        canvas.drawCircle(
          const Offset(5.5, -6.8),
          2.2,
          Paint()..color = const Color(0xFF231F20),
        );
        _drawPilotEyesAndSmile(canvas, smileX: 3.0);
        _drawAviatorCapAndGoggles(
          canvas,
          capColor: const Color(0xFF26C6DA),
          lensColor: const Color(0xFFFFF59D),
        );
        break;

      case 4: // Pilot Penguin
        _drawPilotHead(canvas, const Color(0xFF2E3A54), outline);
        // White penguin face mask.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(2.0, -7.2), width: 13.5, height: 12.5),
          Paint()..color = Colors.white,
        );
        // Cute orange triangle beak.
        final beak = Path()
          ..moveTo(3.5, -7.5)
          ..lineTo(10.5, -5.5)
          ..lineTo(3.5, -3.5)
          ..close();
        canvas.drawPath(beak, Paint()..color = const Color(0xFFFF922B));
        canvas.drawPath(beak, _outline(1.3, 0.55));
        _drawPilotEyesAndSmile(canvas, smileX: 2.0, drawSmile: false);
        _drawAviatorCapAndGoggles(
          canvas,
          capColor: const Color(0xFF4CC9F0),
          lensColor: const Color(0xFFFFF59D),
        );
        break;

      case 5: // Dino Flyer (cute yellow crest spikes!)
        for (int s = 0; s < 3; s++) {
          final sx = -8.5 + s * 3.5;
          final sy = -15.5 - (s == 1 ? 2.5 : 0.0);
          final spike = Path()
            ..moveTo(sx - 3, sy + 4)
            ..lineTo(sx - 2, sy - 3)
            ..lineTo(sx + 3, sy + 2)
            ..close();
          canvas.drawPath(spike, Paint()..color = const Color(0xFFFFC93C));
          canvas.drawPath(spike, _outline(1.3, 0.58));
        }
        _drawPilotHead(canvas, const Color(0xFF4CD168), outline);
        // Cute lighter dino snout.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(5.5, -6.5), width: 9.5, height: 7.5),
          Paint()..color = const Color(0xFF84EB98),
        );
        _drawPilotEyesAndSmile(canvas, smileX: 4.0);
        _drawAviatorCapAndGoggles(
          canvas,
          capColor: const Color(0xFF2B8A3E),
          lensColor: const Color(0xFF9DF0FF),
        );
        break;

      case 6: // Bunny Ace (tall fluttering bunny ears!)
        final earWiggle = math.sin(elapsedTime * 6.5) * 0.14;
        for (final (ex, rot) in <(double, double)>[
          (-5.0, -0.35 - earWiggle),
          (2.5, -0.15 + earWiggle),
        ]) {
          canvas.save();
          canvas.translate(ex, -16);
          canvas.rotate(rot);
          canvas.drawOval(
            Rect.fromCenter(center: const Offset(0, -7), width: 6.2, height: 15),
            Paint()..color = const Color(0xFFFCEEFF),
          );
          canvas.drawOval(
            Rect.fromCenter(center: const Offset(0, -7), width: 3.0, height: 10),
            Paint()..color = const Color(0xFFFF9CC8),
          );
          canvas.drawOval(
            Rect.fromCenter(center: const Offset(0, -7), width: 6.2, height: 15),
            outline,
          );
          canvas.restore();
        }
        _drawPilotHead(canvas, const Color(0xFFFCEEFF), outline);
        canvas.drawCircle(
          const Offset(3.5, -6.2),
          1.7,
          Paint()..color = const Color(0xFFFF6E91),
        );
        _drawPilotEyesAndSmile(canvas, smileX: 3.0);
        _drawAviatorCapAndGoggles(
          canvas,
          capColor: const Color(0xFFFF85C0),
          lensColor: const Color(0xFF9DF0FF),
          drawCap: false,
        );
        break;

      case 7: // Super Frog (big perched frog eyes + cheerful smile!)
        _drawPilotHead(canvas, const Color(0xFF63D458), outline);
        // Perched frog eye bumps!
        for (final ex in const <double>[-3.5, 4.8]) {
          canvas.drawCircle(
            Offset(ex, -16.0),
            4.8,
            Paint()..color = const Color(0xFF63D458),
          );
          canvas.drawCircle(Offset(ex, -16.0), 4.8, outline);
          canvas.drawCircle(
            Offset(ex + 0.5, -16.0),
            3.0,
            Paint()..color = Colors.white,
          );
          canvas.drawCircle(
            Offset(ex + 1.1, -16.0),
            1.6,
            Paint()..color = const Color(0xFF1E2942),
          );
        }
        // Mini golden goggles resting on forehead!
        _drawAviatorCapAndGoggles(
          canvas,
          capColor: const Color(0xFFFFD54F),
          lensColor: const Color(0xFF7CE8FF),
          drawCap: false,
          goggleY: -12.0,
        );
        // Big cheerful frog smile & pink cheeks.
        canvas.drawCircle(
          const Offset(-4.5, -5.0),
          2.6,
          Paint()..color = const Color(0xFFFF85A1).withValues(alpha: 0.72),
        );
        canvas.drawCircle(
          const Offset(7.0, -5.0),
          2.6,
          Paint()..color = const Color(0xFFFF85A1).withValues(alpha: 0.72),
        );
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(2.0, -5.5), width: 10.5, height: 5.5),
          0.1,
          math.pi - 0.2,
          false,
          _outline(1.7, 0.8),
        );
        break;

      case 8: // Panda Pilot
        _drawRoundEars(canvas, const Color(0xFF2B3144), const Color(0xFF454E68));
        _drawPilotHead(canvas, const Color(0xFFFFFFFF), outline);
        // Classic cute panda eye patches!
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-2.0, -9.2), width: 5.2, height: 6.2),
          Paint()..color = const Color(0xFF2B3144),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(5.2, -9.2), width: 5.2, height: 6.2),
          Paint()..color = const Color(0xFF2B3144),
        );
        // White eye dots inside patches.
        canvas.drawCircle(
          const Offset(-1.4, -9.6),
          1.3,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          const Offset(5.8, -9.6),
          1.3,
          Paint()..color = Colors.white,
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(2.2, -6.2), width: 3.8, height: 2.5),
          Paint()..color = const Color(0xFF2B3144),
        );
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(2.2, -4.2), width: 6.5, height: 3.5),
          0.15,
          math.pi - 0.3,
          false,
          _outline(1.4, 0.75),
        );
        _drawAviatorCapAndGoggles(
          canvas,
          capColor: const Color(0xFFE6483B),
          lensColor: const Color(0xFFFFF59D),
        );
        break;

      case 9: // Astro Fox (pointy ears, white cheek tufts, glowing space goggles!)
        _drawPointyEars(canvas, const Color(0xFFFF7A3B), const Color(0xFFFFF3E0));
        _drawPilotHead(canvas, const Color(0xFFFF7A3B), outline);
        // White fluffy fox cheek fur.
        final cheeks = Path()
          ..moveTo(-9, -6)
          ..quadraticBezierTo(-1, -10, 9, -6)
          ..quadraticBezierTo(6, 0, -6, 0)
          ..close();
        canvas.drawPath(cheeks, Paint()..color = const Color(0xFFFFF8F0));
        canvas.drawCircle(
          const Offset(4.0, -6.2),
          1.9,
          Paint()..color = const Color(0xFF231F20),
        );
        _drawPilotEyesAndSmile(canvas, smileX: 3.0);
        _drawAviatorCapAndGoggles(
          canvas,
          capColor: const Color(0xFF39D0FF),
          lensColor: const Color(0xFF9DF8FF),
        );
        break;
    }
  }

  static void _drawPilotHead(Canvas canvas, Color fill, Paint outline) {
    canvas.drawCircle(const Offset(0, -8.5), 10.2, Paint()..color = fill);
    canvas.drawCircle(const Offset(0, -8.5), 10.2, outline);
  }

  static void _drawRoundEars(Canvas canvas, Color outer, Color inner) {
    final outline = _outline(1.5, 0.6);
    for (final ex in const <double>[-7.5, 7.2]) {
      canvas.drawCircle(Offset(ex, -16.5), 4.4, Paint()..color = outer);
      canvas.drawCircle(Offset(ex, -16.5), 2.3, Paint()..color = inner);
      canvas.drawCircle(Offset(ex, -16.5), 4.4, outline);
    }
  }

  static void _drawPointyEars(Canvas canvas, Color outer, Color inner) {
    final outline = _outline(1.5, 0.6);
    final leftEar = Path()
      ..moveTo(-9, -13)
      ..lineTo(-10, -23)
      ..lineTo(-2, -17)
      ..close();
    final rightEar = Path()
      ..moveTo(2, -17)
      ..lineTo(9, -23)
      ..lineTo(9, -13)
      ..close();
    canvas.drawPath(leftEar, Paint()..color = outer);
    canvas.drawPath(rightEar, Paint()..color = outer);
    canvas.drawCircle(const Offset(-7, -17.5), 1.8, Paint()..color = inner);
    canvas.drawCircle(const Offset(6.5, -17.5), 1.8, Paint()..color = inner);
    canvas.drawPath(leftEar, outline);
    canvas.drawPath(rightEar, outline);
  }

  static void _drawPilotEyesAndSmile(
    Canvas canvas, {
    required double smileX,
    bool drawSmile = true,
  }) {
    // Cheerful sparkling eyes.
    for (final ex in <double>[smileX - 4.2, smileX + 2.4]) {
      canvas.drawCircle(
        Offset(ex, -9.5),
        1.9,
        Paint()..color = const Color(0xFF1E2942),
      );
      canvas.drawCircle(
        Offset(ex + 0.6, -10.2),
        0.7,
        Paint()..color = Colors.white,
      );
    }
    // Rosy cheek.
    canvas.drawCircle(
      Offset(smileX - 5.2, -5.8),
      2.1,
      Paint()..color = const Color(0xFFFF85A1).withValues(alpha: 0.62),
    );
    if (drawSmile) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(smileX, -4.6), width: 6.4, height: 3.6),
        0.15,
        math.pi - 0.30,
        false,
        _outline(1.5, 0.78),
      );
    }
  }

  static void _drawAviatorCapAndGoggles(
    Canvas canvas, {
    required Color capColor,
    required Color lensColor,
    bool drawCap = true,
    double goggleY = -14.8,
  }) {
    final outline = _outline(1.4, 0.65);
    if (drawCap) {
      // Snug aviator skullcap dome.
      final cap = Path()
        ..moveTo(-10.0, -10.0)
        ..arcToPoint(
          const Offset(9.5, -11.5),
          radius: const Radius.circular(10.4),
        )
        ..quadraticBezierTo(0, -14.5, -10.0, -10.0)
        ..close();
      canvas.drawPath(cap, Paint()..color = capColor);
      canvas.drawPath(cap, outline);
    }

    // Strap band.
    canvas.drawLine(
      Offset(-9.5, goggleY + 1),
      Offset(9.5, goggleY + 1),
      Paint()
        ..color = const Color(0xFF3A2B24)
        ..strokeWidth = 2.6,
    );

    // Twin aviator goggle lenses resting cleanly on forehead!
    for (final gx in const <double>[-2.5, 4.5]) {
      canvas.drawCircle(
        Offset(gx, goggleY),
        3.5,
        Paint()..color = const Color(0xFFFFD54F),
      );
      canvas.drawCircle(Offset(gx, goggleY), 2.4, Paint()..color = lensColor);
      canvas.drawCircle(
        Offset(gx - 0.7, goggleY - 0.8),
        0.9,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(Offset(gx, goggleY), 3.5, _outline(1.1, 0.65));
    }
  }

  // ---------------------------------------------------------------------------
  // 10 DISTINCT CHARMING TRAIL PARTICLE STYLES (trailIndex 0..9)
  // ---------------------------------------------------------------------------
  static void paintTrailParticle(
    Canvas canvas,
    Offset pos, {
    required int trailIndex,
    required double progress,
    required double size,
    required int colorArgb,
    required double seedAngle,
  }) {
    final safeIdx = trailIndex.clamp(0, 9);
    final p = progress.clamp(0.0, 1.0);
    final fade = (1.0 - math.pow(p, 1.85)).toDouble().clamp(0.0, 1.0);
    if (fade <= 0.01 || size <= 0) return;

    final color = Color(colorArgb);
    final grow = 0.72 + p * 0.48;

    canvas.save();
    canvas.translate(pos.dx, pos.dy);

    switch (safeIdx) {
      case 0: // Fluffy Contrail
        final r = size * grow * 0.48;
        canvas.drawCircle(
          Offset(-r * 0.45, r * 0.14),
          r * 0.72,
          Paint()..color = const Color(0xFFD8F3FF).withValues(alpha: 0.85 * fade),
        );
        canvas.drawCircle(
          Offset(r * 0.42, r * 0.10),
          r * 0.68,
          Paint()..color = Colors.white.withValues(alpha: 0.92 * fade),
        );
        canvas.drawCircle(
          Offset(0, -r * 0.22),
          r * 0.84,
          Paint()..color = const Color(0xFFF6FCFF).withValues(alpha: 0.96 * fade),
        );
        break;

      case 1: // Rainbow Ribbon orbs
        final r = size * grow * 0.44;
        final cIdx = (seedAngle.abs() * 3.0).floor() % _rainbowColors.length;
        final orbColor = _rainbowColors[cIdx];
        final nextColor = _rainbowColors[(cIdx + 2) % _rainbowColors.length];
        canvas.drawCircle(
          Offset(-r * 0.35, 0),
          r * 0.88,
          Paint()..color = nextColor.withValues(alpha: 0.70 * fade),
        );
        canvas.drawCircle(
          Offset(r * 0.20, 0),
          r * 0.92,
          Paint()..color = orbColor.withValues(alpha: 0.94 * fade),
        );
        canvas.drawCircle(
          Offset(r * 0.02, -r * 0.30),
          r * 0.28,
          Paint()..color = Colors.white.withValues(alpha: 0.80 * fade),
        );
        break;

      case 2: // Golden Stars
        canvas.rotate(seedAngle + p * 2.5);
        final r = size * (0.50 + math.sin(p * math.pi) * 0.25);
        drawStarShape(
          canvas,
          outerRadius: r,
          innerRadius: r * 0.46,
          paint: Paint()..color = const Color(0xFFFFDC3C).withValues(alpha: fade),
        );
        drawStarShape(
          canvas,
          outerRadius: r * 0.50,
          innerRadius: r * 0.23,
          paint: Paint()..color = const Color(0xFFFFF9C4).withValues(alpha: fade),
        );
        break;

      case 3: // Pink Hearts
        canvas.rotate(math.sin(seedAngle + p * 5.0) * 0.22);
        final r = size * (0.48 + p * 0.22);
        _drawHeartPath(
          canvas,
          r,
          Paint()..color = color.withValues(alpha: 0.95 * fade),
        );
        canvas.drawCircle(
          Offset(-r * 0.32, -r * 0.30),
          r * 0.17,
          Paint()..color = Colors.white.withValues(alpha: 0.78 * fade),
        );
        break;

      case 4: // Soap Bubbles
        final r = size * grow * 0.55;
        canvas.drawCircle(
          Offset.zero,
          r,
          Paint()..color = const Color(0xFFB0F2FF).withValues(alpha: 0.34 * fade),
        );
        canvas.drawCircle(
          Offset.zero,
          r,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.95 * fade)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
        canvas.drawCircle(
          Offset(-r * 0.32, -r * 0.32),
          r * 0.24,
          Paint()..color = Colors.white.withValues(alpha: 0.95 * fade),
        );
        break;

      case 5: // Musical Notes
        canvas.rotate(math.sin(seedAngle + p * 4.5) * 0.20);
        final s = (size / 18.0) * (0.85 + p * 0.2);
        canvas.scale(s);
        final noteCol = color.withValues(alpha: fade);
        final stem = Path()
          ..moveTo(2.5, 4.5)
          ..lineTo(2.5, -8.0)
          ..quadraticBezierTo(9.0, -5.5, 7.8, 0.5);
        canvas.drawPath(
          stem,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.85 * fade)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.2
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawPath(
          stem,
          Paint()
            ..color = noteCol
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.3
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-1.5, 5.2), width: 7.8, height: 5.5),
          Paint()..color = noteCol,
        );
        break;

      case 6: // Sky Sparks (zig-zag / glowing diamond sparks)
        canvas.rotate(seedAngle * 0.35 + p * 1.4);
        final r = size * (0.56 + math.sin(p * math.pi) * 0.22);
        final spark = Path()
          ..moveTo(0, -r)
          ..lineTo(r * 0.36, -r * 0.22)
          ..lineTo(r * 0.85, 0)
          ..lineTo(r * 0.28, r * 0.26)
          ..lineTo(0, r)
          ..lineTo(-r * 0.34, r * 0.22)
          ..lineTo(-r * 0.85, 0)
          ..lineTo(-r * 0.28, -r * 0.26)
          ..close();
        canvas.drawPath(
          spark,
          Paint()..color = const Color(0xFF56E6FF).withValues(alpha: 0.92 * fade),
        );
        canvas.drawCircle(
          Offset.zero,
          r * 0.26,
          Paint()..color = const Color(0xFFFFF59D).withValues(alpha: fade),
        );
        break;

      case 7: // Butterflies
        final flap = 0.72 + 0.28 * math.sin(seedAngle * 4.0 + p * 16.0).abs();
        canvas.rotate(math.sin(seedAngle + p * 4.0) * 0.22);
        final r = size * 0.45;
        final w1 = Paint()..color = const Color(0xFFFF7CE5).withValues(alpha: 0.94 * fade);
        final w2 = Paint()..color = const Color(0xFF7AE8FF).withValues(alpha: 0.92 * fade);
        // Left & right upper/lower wings.
        canvas.drawOval(
          Rect.fromCenter(center: Offset(-r * 0.55 * flap, -r * 0.32), width: r * 1.15 * flap, height: r * 0.85),
          w1,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(r * 0.55 * flap, -r * 0.32), width: r * 1.15 * flap, height: r * 0.85),
          w1,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(-r * 0.42 * flap, r * 0.38), width: r * 0.85 * flap, height: r * 0.68),
          w2,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(r * 0.42 * flap, r * 0.38), width: r * 0.85 * flap, height: r * 0.68),
          w2,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: r * 0.28, height: r * 1.25),
            Radius.circular(r * 0.14),
          ),
          Paint()..color = const Color(0xFF3E2C5E).withValues(alpha: fade),
        );
        break;

      case 8: // Candy Swirls
        canvas.rotate(seedAngle + p * 4.2);
        final r = size * (0.48 + p * 0.18);
        canvas.drawCircle(
          Offset.zero,
          r,
          Paint()..color = Colors.white.withValues(alpha: 0.95 * fade),
        );
        final swirlPaint = Paint()
          ..color = color.withValues(alpha: 0.95 * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (r * 0.26).clamp(1.6, 4.2)
          ..strokeCap = StrokeCap.round;
        final spiral = Path();
        for (int step = 0; step <= 18; step++) {
          final t = step / 18.0;
          final ang = t * math.pi * 3.0;
          final rad = t * r * 0.82;
          final x = math.cos(ang) * rad;
          final y = math.sin(ang) * rad;
          if (step == 0) {
            spiral.moveTo(x, y);
          } else {
            spiral.lineTo(x, y);
          }
        }
        canvas.drawPath(spiral, swirlPaint);
        canvas.drawCircle(
          Offset.zero,
          r,
          Paint()
            ..color = const Color(0xFF7CF0D6).withValues(alpha: 0.82 * fade)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        break;

      case 9: // Party Confetti
        final spread = size * (0.24 + p * 0.48);
        for (int i = 0; i < 4; i++) {
          final a = seedAngle + i * (math.pi * 0.5);
          final pt = Offset(math.cos(a) * spread, math.sin(a) * spread * 0.72);
          final col = _rainbowColors[
              (i + (seedAngle.abs() * 2).floor()) % _rainbowColors.length];
          canvas.save();
          canvas.translate(pt.dx, pt.dy);
          canvas.rotate(a + p * 4.5 * (i.isEven ? 1 : -1));
          if (i == 0) {
            drawStarShape(
              canvas,
              outerRadius: size * 0.26,
              innerRadius: size * 0.12,
              paint: Paint()..color = col.withValues(alpha: fade),
            );
          } else {
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(
                  center: Offset.zero,
                  width: size * 0.34,
                  height: size * 0.16,
                ),
                const Radius.circular(1.5),
              ),
              Paint()..color = col.withValues(alpha: fade),
            );
          }
          canvas.restore();
        }
        break;
    }

    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // 40 CRISP CENTERED MINI ICONS FOR THE 5x2 PLANE BUILDER OPTION GRID
  // ---------------------------------------------------------------------------
  static void paintPartThumbnail(
    Canvas canvas,
    Size size, {
    required PlanePartArea area,
    required int index,
    required double elapsedTime,
  }) {
    final safeIdx = index.clamp(0, 9);
    final side = math.min(size.width, size.height);
    if (side <= 0) return;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);

    switch (area) {
      case PlanePartArea.body:
        canvas.scale(side / 154.0);
        canvas.translate(-2, 4);
        _paintBody(canvas, safeIdx, elapsedTime);
        _paintPropeller(canvas, safeIdx, elapsedTime * 6.0);
        break;

      case PlanePartArea.wings:
        canvas.scale(side / 88.0);
        canvas.translate(-4, 2);
        // Subtle translucent fuselage silhouette for wing context!
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(2, 0), width: 46, height: 15),
          Paint()..color = Colors.white.withValues(alpha: 0.24),
        );
        _paintBackWing(canvas, safeIdx, elapsedTime, elapsedTime * 10.0);
        _paintFrontWing(canvas, safeIdx, elapsedTime, elapsedTime * 10.0);
        break;

      case PlanePartArea.pilot:
        canvas.scale(side / 36.0);
        canvas.translate(2, 7);
        _paintPilot(canvas, safeIdx, elapsedTime);
        break;

      case PlanePartArea.trail:
        final opt = PlaneDesignCatalog.optionAt(PlanePartArea.trail, safeIdx);
        paintTrailParticle(
          canvas,
          Offset(-side * 0.16, side * 0.08),
          trailIndex: safeIdx,
          progress: 0.34,
          size: side * 0.42,
          colorArgb: opt.accentColorArgb,
          seedAngle: 0.6,
        );
        paintTrailParticle(
          canvas,
          Offset(side * 0.12, -side * 0.06),
          trailIndex: safeIdx,
          progress: 0.18,
          size: side * 0.52,
          colorArgb: opt.primaryColorArgb,
          seedAngle: 1.5,
        );
        break;
    }

    canvas.restore();
  }
}
