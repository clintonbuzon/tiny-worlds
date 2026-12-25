import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../rocket_adventure/painters/world_objects_painter.dart';
import '../models/boat_design.dart';

/// Shared storybook vector renderer for customizable ocean boats across the
/// Boat Builder creator, option thumbnail grid, and Ocean Boats gameplay.
///
/// Canonical boat coordinate frame centered at `(0, 0)` (deck center), facing RIGHT:
/// - Waterline sits at `y = +22`
/// - Hull spans `x = -68..+68`, `y = -8..+30`
/// - Sails & cabins anchor around `x = -18`, rising to `y = -78`
/// - Captain peeks cheerfully on the foredeck around `(18, -20)`
class CustomBoatRenderer {
  const CustomBoatRenderer._();

  static const double waterlineY = 22.0;
  static const double sternX = -68.0;
  static const double bowX = 68.0;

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

  /// Paints the complete custom boat with sail/cabin, waving captain, hull,
  /// optional bow lantern cone, wake preview trail, and bouncy horn notes.
  static void paintBoat(
    Canvas canvas, {
    required BoatDesign design,
    required double elapsedTime,
    double waveRockAngle = 0.0,
    double hornSquash = 0.0,
    bool lanternOn = false,
    bool showWakePreview = false,
    bool facingRight = true,
  }) {
    final hullIdx = design.hullIndex.clamp(0, 9);
    final sailIdx = design.sailIndex.clamp(0, 9);
    final captainIdx = design.captainIndex.clamp(0, 9);
    final wakeIdx = design.wakeIndex.clamp(0, 9);
    final squash = hornSquash.clamp(0.0, 1.0);

    canvas.save();

    if (!facingRight) {
      canvas.scale(-1.0, 1.0);
    }

    canvas.rotate(waveRockAngle);

    if (squash > 0.0) {
      canvas.scale(1.0 + 0.08 * squash, 1.0 - 0.07 * squash);
    }

    // 1. Optional looping wake trail behind the stern for the creator stage.
    if (showWakePreview) {
      _paintWakePreview(
        canvas,
        wakeIndex: wakeIdx,
        elapsedTime: elapsedTime,
      );
    }

    // 2. Soft water contact shadow along the waterline.
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(0, waterlineY + 3),
        width: 136,
        height: 12,
      ),
      Paint()
        ..color = const Color(0xFF0A2A4A).withValues(alpha: 0.24)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // 3. Sail & Cabin superstructure rising behind the foredeck.
    _paintSail(canvas, sailIdx, elapsedTime);

    // 4. Cheerful animated Captain peeking over the foredeck rail.
    canvas.save();
    canvas.translate(21.0, -18.0 + math.sin(elapsedTime * 3.4) * 1.2);
    _paintCaptain(canvas, captainIdx, elapsedTime);
    canvas.restore();

    // 5. Rounded storybook Hull.
    _paintHull(canvas, hullIdx, elapsedTime);

    // 6. Optional warm golden bow lantern & forward light cone.
    if (lanternOn) {
      _paintBowLantern(canvas, hullIdx, elapsedTime);
    }

    // 7. Playful bouncy musical notes popping above the cabin when horn blasts!
    if (squash > 0.05) {
      _paintHornNotes(canvas, squash, elapsedTime);
    }

    canvas.restore();
  }

  static void _paintWakePreview(
    Canvas canvas, {
    required int wakeIndex,
    required double elapsedTime,
  }) {
    final opt = BoatDesignCatalog.optionAt(BoatPartArea.wake, wakeIndex);
    for (int i = 0; i < 6; i++) {
      final progress = (elapsedTime * 0.72 + i / 6.0) % 1.0;
      final px = -72.0 - progress * 86.0;
      final py =
          18.0 + math.sin(elapsedTime * 4.2 + i * 1.35) * 5.0 - progress * 4.0;
      paintWakeParticle(
        canvas,
        Offset(px, py),
        wakeIndex: wakeIndex,
        progress: progress,
        size: 16.0 + (i % 2) * 4.0,
        colorArgb: i.isEven ? opt.primaryColorArgb : opt.accentColorArgb,
        seedAngle: i * 1.08 + 0.35,
      );
    }
  }

  static void _paintBowLantern(
    Canvas canvas,
    int hullIndex,
    double elapsedTime,
  ) {
    final double lx = hullIndex == 1 ? 74.0 : (hullIndex == 4 ? 54.0 : 61.0);
    final double ly = hullIndex == 4 ? -12.0 : -7.0;
    final flicker = 0.88 + 0.12 * math.sin(elapsedTime * 11.0);

    // Forward translucent light cone.
    final cone = Path()
      ..moveTo(lx, ly - 3)
      ..lineTo(lx + 92, ly - 34)
      ..lineTo(lx + 92, ly + 36)
      ..lineTo(lx, ly + 5)
      ..close();
    canvas.drawPath(
      cone,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            const Color(0xFFFFF3A1).withValues(alpha: 0.48 * flicker),
            const Color(0xFFFFD859).withValues(alpha: 0.16 * flicker),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(lx, ly - 36, 94, 74)),
    );

    // Tiny brass hook.
    canvas.drawLine(
      Offset(lx - 4, ly - 6),
      Offset(lx, ly - 6),
      Paint()
        ..color = const Color(0xFF9C6B20)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(lx, ly - 6),
      Offset(lx, ly - 2),
      Paint()
        ..color = const Color(0xFF9C6B20)
        ..strokeWidth = 1.6,
    );

    // Soft halo.
    canvas.drawCircle(
      Offset(lx, ly + 2),
      13.0 * flicker,
      Paint()
        ..color = const Color(0xFFFFE57F).withValues(alpha: 0.55 * flicker)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // Lantern glass & cap.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(lx, ly + 2), width: 9, height: 11),
        const Radius.circular(3.5),
      ),
      Paint()..color = const Color(0xFFFFF8B8),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(lx, ly + 2), width: 9, height: 11),
        const Radius.circular(3.5),
      ),
      _outline(1.5, 0.7),
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(lx, ly - 3.5), width: 10.5, height: 3),
      Paint()..color = const Color(0xFFB57A1A),
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(lx, ly + 7.5), width: 9.5, height: 2.5),
      Paint()..color = const Color(0xFFB57A1A),
    );
  }

  static void _paintHornNotes(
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
      final rise = (1.0 - squash) * 18.0 + i * 7.0;
      final sway = math.sin(elapsedTime * 10.0 + i * 2.1) * 5.0;
      final x = -6.0 + i * 20.0 + sway;
      final y = -62.0 - rise - math.sin(squash * math.pi) * 10.0;
      final alpha = (squash * 1.15).clamp(0.0, 1.0);
      final noteColor = colors[i].withValues(alpha: alpha);
      final halo = Paint()
        ..color = Colors.white.withValues(alpha: 0.90 * alpha)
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
        Paint()..color = Colors.white.withValues(alpha: 0.90 * alpha),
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
  // 10 SAILS & CABINS (anchored around x = -18, rising y = -8..-78)
  // ---------------------------------------------------------------------------
  static void _paintSail(Canvas canvas, int index, double elapsedTime) {
    final flutter = math.sin(elapsedTime * 4.8);
    final outline = _outline(2.0, 0.58);

    switch (index) {
      case 0: // Striped Sail
        // Wooden mast.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-20, -74, 6, 70),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFF9E6234),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-20, -74, 6, 70),
            const Radius.circular(3),
          ),
          outline,
        );
        // Fluttering pennant flag at top.
        final flag = Path()
          ..moveTo(-14, -74)
          ..quadraticBezierTo(-2, -77 + flutter * 3, 8, -71 + flutter * 2)
          ..lineTo(-14, -64)
          ..close();
        canvas.drawPath(flag, Paint()..color = const Color(0xFFFFD54F));
        canvas.drawPath(flag, outline);
        // Billowing red/white striped sail.
        final sailPath = Path()
          ..moveTo(-18, -63)
          ..quadraticBezierTo(16 + flutter * 2.5, -42, 8, -14)
          ..lineTo(-52, -16)
          ..quadraticBezierTo(-34, -40, -18, -63)
          ..close();
        canvas.save();
        canvas.clipPath(sailPath);
        canvas.drawRect(
          const Rect.fromLTWH(-56, -65, 76, 54),
          Paint()..color = const Color(0xFFFFFFFF),
        );
        for (int s = 0; s < 3; s++) {
          canvas.drawRect(
            Rect.fromLTWH(-56, -63 + s * 17.0, 76, 8.5),
            Paint()..color = const Color(0xFFFF594E),
          );
        }
        canvas.restore();
        canvas.drawPath(sailPath, outline);
        // Horizontal boom.
        canvas.drawLine(
          const Offset(-53, -15),
          const Offset(9, -13),
          Paint()
            ..color = const Color(0xFF7D4822)
            ..strokeWidth = 4.0
            ..strokeCap = StrokeCap.round,
        );
        // Gold masthead finial.
        canvas.drawCircle(
          const Offset(-17, -75),
          3.8,
          Paint()..color = const Color(0xFFFFD54F),
        );
        canvas.drawCircle(const Offset(-17, -75), 3.8, outline);
        break;

      case 1: // Pirate Sail
        // Dark timber mast.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-20, -76, 6, 72),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFF5D3A21),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-20, -76, 6, 72),
            const Radius.circular(3),
          ),
          outline,
        );
        // Cute pirate pennant.
        final pFlag = Path()
          ..moveTo(-14, -75)
          ..quadraticBezierTo(-1, -78 + flutter * 3, 9, -71 + flutter * 2)
          ..lineTo(-14, -65)
          ..close();
        canvas.drawPath(pFlag, Paint()..color = const Color(0xFFE53935));
        canvas.drawPath(pFlag, outline);
        // Crow's nest bucket.
        final nest = Path()
          ..moveTo(-27, -64)
          ..lineTo(-7, -64)
          ..lineTo(-10, -56)
          ..lineTo(-24, -56)
          ..close();
        canvas.drawPath(nest, Paint()..color = const Color(0xFF8C532A));
        canvas.drawPath(nest, outline);
        // Dark billowing pirate square sail.
        final pSail = Path()
          ..moveTo(-48, -55)
          ..lineTo(8, -55)
          ..quadraticBezierTo(18 + flutter * 2, -34, 6, -14)
          ..lineTo(-50, -14)
          ..quadraticBezierTo(-40, -34, -48, -55)
          ..close();
        canvas.drawPath(pSail, Paint()..color = const Color(0xFF2B3144));
        // Subtle lighter fabric arc highlight.
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(-10, -36), width: 32, height: 34),
          -1.0,
          2.0,
          false,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.14)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.0,
        );
        canvas.drawPath(pSail, outline);
        // Cute crossed bones.
        final bonePaint = Paint()
          ..color = const Color(0xFFFFF8E8)
          ..strokeWidth = 3.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(-28, -28), const Offset(-8, -42), bonePaint);
        canvas.drawLine(const Offset(-28, -42), const Offset(-8, -28), bonePaint);
        // Friendly smiling skull.
        canvas.drawCircle(
          const Offset(-18, -36),
          9.0,
          Paint()..color = const Color(0xFFFFF8E8),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: const Offset(-18, -29), width: 10.5, height: 5.5),
            const Radius.circular(2.5),
          ),
          Paint()..color = const Color(0xFFFFF8E8),
        );
        canvas.drawCircle(
          const Offset(-21.2, -36.5),
          2.1,
          Paint()..color = const Color(0xFF2B3144),
        );
        canvas.drawCircle(
          const Offset(-14.8, -36.5),
          2.1,
          Paint()..color = const Color(0xFF2B3144),
        );
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(-18, -31.5), width: 7.5, height: 4.5),
          0.15,
          math.pi - 0.30,
          false,
          Paint()
            ..color = const Color(0xFF2B3144)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.round,
        );
        // Yardarms.
        canvas.drawLine(
          const Offset(-51, -55),
          const Offset(11, -55),
          Paint()
            ..color = const Color(0xFF6B4226)
            ..strokeWidth = 3.6
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawLine(
          const Offset(-52, -14),
          const Offset(9, -14),
          Paint()
            ..color = const Color(0xFF6B4226)
            ..strokeWidth = 3.6
            ..strokeCap = StrokeCap.round,
        );
        break;

      case 2: // Tug Cabin
        // Soft animated puffing chimney steam!
        for (int p = 0; p < 3; p++) {
          final cyc = (elapsedTime * 0.8 + p / 3.0) % 1.0;
          final r = 5.0 + cyc * 6.0;
          canvas.drawCircle(
            Offset(-26.0 - cyc * 24.0, -61.0 - cyc * 20.0),
            r,
            Paint()
              ..color = Colors.white.withValues(alpha: (1.0 - cyc) * 0.82),
          );
        }
        // Chunky red & yellow smokestack.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-34, -58, 16, 22),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFFE6483B),
        );
        canvas.drawRect(
          const Rect.fromLTWH(-34, -51, 16, 5.5),
          Paint()..color = const Color(0xFFFFD54F),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-36, -61, 20, 5.5),
            const Radius.circular(2.5),
          ),
          Paint()..color = const Color(0xFF28354D),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-34, -58, 16, 22),
            const Radius.circular(4),
          ),
          outline,
        );
        // Classic cream wheelhouse.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-46, -38, 44, 34),
            const Radius.circular(7),
          ),
          Paint()..color = const Color(0xFFFFF5E1),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-46, -38, 44, 34),
            const Radius.circular(7),
          ),
          outline,
        );
        // Navy roof overhang.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-50, -42, 52, 7.5),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFF284870),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-50, -42, 52, 7.5),
            const Radius.circular(4),
          ),
          outline,
        );
        // Twin sky-blue rounded bridge windows.
        for (final wx in const <double>[-39.0, -21.0]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(wx, -30, 14, 13),
              const Radius.circular(4),
            ),
            Paint()..color = const Color(0xFF66D9FF),
          );
          canvas.drawLine(
            Offset(wx + 3, -27),
            Offset(wx + 8, -21),
            Paint()
              ..color = Colors.white.withValues(alpha: 0.72)
              ..strokeWidth = 2.0
              ..strokeCap = StrokeCap.round,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(wx, -30, 14, 13),
              const Radius.circular(4),
            ),
            outline,
          );
        }
        // Cheerful red lower trim stripe.
        canvas.drawRect(
          const Rect.fromLTWH(-45, -12, 42, 5),
          Paint()..color = const Color(0xFFE6483B),
        );
        break;

      case 3: // Rainbow Sail
        // Golden mast.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-20, -74, 5.5, 70),
            const Radius.circular(2.5),
          ),
          Paint()..color = const Color(0xFFFFD54F),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-20, -74, 5.5, 70),
            const Radius.circular(2.5),
          ),
          outline,
        );
        // 7-band arched rainbow spinnaker!
        final spinnaker = Path()
          ..moveTo(-17, -69)
          ..quadraticBezierTo(24 + flutter * 3, -44, 10, -11)
          ..quadraticBezierTo(-22, -16, -54, -14)
          ..quadraticBezierTo(-42, -46, -17, -69)
          ..close();
        canvas.save();
        canvas.clipPath(spinnaker);
        const bandW = 68.0 / 7.0;
        for (int b = 0; b < 7; b++) {
          canvas.drawRect(
            Rect.fromLTWH(-54 + b * bandW, -72, bandW + 1.0, 66),
            Paint()..color = _rainbowColors[b],
          );
        }
        // Soft curved gloss shine.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-28, -42), width: 16, height: 34),
          Paint()..color = Colors.white.withValues(alpha: 0.25),
        );
        canvas.restore();
        canvas.drawPath(spinnaker, outline);
        // Star finial at peak.
        canvas.save();
        canvas.translate(-17.2, -74);
        canvas.rotate(elapsedTime * 0.8);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 7.0,
          innerRadius: 3.3,
          paint: Paint()..color = const Color(0xFFFFF176),
        );
        canvas.restore();
        break;

      case 4: // Castle Tower
        // Twin fluttering castle flags.
        final cFlag = Path()
          ..moveTo(-19, -74)
          ..quadraticBezierTo(-7, -77 + flutter * 2.5, 3, -71 + flutter * 2)
          ..lineTo(-19, -64)
          ..close();
        canvas.drawLine(
          const Offset(-19, -75),
          const Offset(-19, -56),
          Paint()
            ..color = const Color(0xFFFFD54F)
            ..strokeWidth = 2.6,
        );
        canvas.drawPath(cFlag, Paint()..color = const Color(0xFFFF6E91));
        canvas.drawPath(cFlag, outline);
        // Peaked fairy turret roof.
        final roof = Path()
          ..moveTo(-36, -45)
          ..lineTo(-19, -67)
          ..lineTo(-2, -45)
          ..close();
        canvas.drawPath(roof, Paint()..color = const Color(0xFF4CC9F0));
        canvas.drawPath(roof, outline);
        // Lavender castle keep tower.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-40, -45, 42, 41),
            const Radius.circular(5),
          ),
          Paint()..color = const Color(0xFF9C72FF),
        );
        // Subtle stone brick highlights.
        final brick = Paint()..color = const Color(0xFFB799FF);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-36, -34, 10, 5),
            const Radius.circular(2),
          ),
          brick,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-14, -20, 11, 5),
            const Radius.circular(2),
          ),
          brick,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-40, -45, 42, 41),
            const Radius.circular(5),
          ),
          outline,
        );
        // Crenellated gold-trimmed battlements.
        for (int m = 0; m < 4; m++) {
          final bx = -41.0 + m * 11.2;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(bx, -50, 8.5, 8.5),
              const Radius.circular(2),
            ),
            Paint()..color = const Color(0xFFFFD54F),
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(bx, -50, 8.5, 8.5),
              const Radius.circular(2),
            ),
            outline,
          );
        }
        // Cozy arched window with warm golden glow.
        final win = Path()
          ..moveTo(-26, -16)
          ..lineTo(-26, -28)
          ..arcToPoint(
            const Offset(-12, -28),
            radius: const Radius.circular(7),
          )
          ..lineTo(-12, -16)
          ..close();
        canvas.drawPath(win, Paint()..color = const Color(0xFFFFF39C));
        canvas.drawPath(win, outline);
        break;

      case 5: // Beach Canopy
        // Colorful striped surfboard leaning on the stern rail!
        canvas.save();
        canvas.translate(-46, -22);
        canvas.rotate(-0.34);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 13, height: 42),
          Paint()..color = const Color(0xFFFF7A59),
        );
        canvas.drawRect(
          const Rect.fromLTWH(-2.2, -19, 4.4, 38),
          Paint()..color = const Color(0xFFFFF59D),
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 13, height: 42),
          outline,
        );
        canvas.restore();
        // Twin bamboo canopy poles.
        for (final px in const <double>[-38.0, 2.0]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(px, -44, 4.5, 42),
              const Radius.circular(2),
            ),
            Paint()..color = const Color(0xFFC89B5A),
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(px, -44, 4.5, 42),
              const Radius.circular(2),
            ),
            outline,
          );
        }
        // Striped scalloped tropical awning.
        final awning = Path()
          ..moveTo(-48, -38)
          ..lineTo(-34, -54)
          ..lineTo(-2, -54)
          ..lineTo(12, -38)
          ..close();
        canvas.save();
        canvas.clipPath(awning);
        for (int i = 0; i < 6; i++) {
          canvas.drawRect(
            Rect.fromLTWH(-48 + i * 10.0, -56, 10.5, 22),
            Paint()
              ..color = i.isEven
                  ? const Color(0xFF26C6DA)
                  : const Color(0xFFFFD54F),
          );
        }
        canvas.restore();
        canvas.drawPath(awning, outline);
        // Cute scalloped fringe + glowing mini fairy bulbs.
        for (int i = 0; i < 6; i++) {
          final sx = -43.0 + i * 10.0;
          canvas.drawCircle(
            Offset(sx, -37),
            5.2,
            Paint()
              ..color = i.isEven
                  ? const Color(0xFF26C6DA)
                  : const Color(0xFFFFD54F),
          );
          canvas.drawCircle(
            Offset(sx, -37),
            5.2,
            outline,
          );
          final glow = 0.65 + 0.35 * math.sin(elapsedTime * 5.0 + i);
          canvas.drawCircle(
            Offset(sx, -30),
            2.3,
            Paint()..color = const Color(0xFFFFF59D).withValues(alpha: glow),
          );
        }
        break;

      case 6: // Butterfly Sail
        final flap = 0.90 + 0.10 * math.sin(elapsedTime * 6.0);
        // Cute dark-plum mast & curling antennae.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-21, -60, 6, 56),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFF452C63),
        );
        final ant = Paint()
          ..color = const Color(0xFF452C63)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(-26, -64), width: 12, height: 14),
          -math.pi,
          math.pi * 0.85,
          false,
          ant,
        );
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(-10, -64), width: 12, height: 14),
          -math.pi * 0.85,
          math.pi * 0.85,
          false,
          ant,
        );
        canvas.drawCircle(
          const Offset(-31, -65),
          2.6,
          Paint()..color = const Color(0xFFFFE156),
        );
        canvas.drawCircle(
          const Offset(-5, -65),
          2.6,
          Paint()..color = const Color(0xFFFFE156),
        );
        // Left shimmering butterfly wings.
        canvas.save();
        canvas.translate(-20, -38);
        canvas.scale(flap, 1.0);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-18, -11), width: 32, height: 28),
          Paint()..color = const Color(0xFFFF7CE5),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-18, -11), width: 32, height: 28),
          outline,
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-15, 11), width: 24, height: 20),
          Paint()..color = const Color(0xFF7AE8FF),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-15, 11), width: 24, height: 20),
          outline,
        );
        canvas.drawCircle(
          const Offset(-20, -12),
          6.0,
          Paint()..color = const Color(0xFFFFF3A1).withValues(alpha: 0.85),
        );
        canvas.drawCircle(
          const Offset(-16, 11),
          4.0,
          Paint()..color = Colors.white.withValues(alpha: 0.78),
        );
        canvas.restore();
        // Right shimmering butterfly wings.
        canvas.save();
        canvas.translate(-16, -38);
        canvas.scale(flap, 1.0);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(19, -12), width: 36, height: 30),
          Paint()..color = const Color(0xFFB378FF),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(19, -12), width: 36, height: 30),
          outline,
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(15, 11), width: 26, height: 20),
          Paint()..color = const Color(0xFFFF9BD6),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(15, 11), width: 26, height: 20),
          outline,
        );
        canvas.drawCircle(
          const Offset(21, -13),
          6.5,
          Paint()..color = const Color(0xFF7AE8FF).withValues(alpha: 0.85),
        );
        canvas.drawCircle(
          const Offset(16, 11),
          4.2,
          Paint()..color = const Color(0xFFFFF3A1).withValues(alpha: 0.85),
        );
        canvas.restore();
        break;

      case 7: // Radar Dome
        // Rotating radar mast + dish!
        canvas.drawRect(
          const Rect.fromLTWH(-25, -56, 5, 22),
          Paint()..color = const Color(0xFF8AA4C2),
        );
        canvas.save();
        canvas.translate(-22.5, -58);
        canvas.rotate(math.sin(elapsedTime * 2.8) * 0.45);
        final dish = Path()
          ..moveTo(-14, -4)
          ..quadraticBezierTo(0, 8, 14, -4)
          ..lineTo(10, -10)
          ..quadraticBezierTo(0, 0, -10, -10)
          ..close();
        canvas.drawPath(dish, Paint()..color = const Color(0xFFECF4FF));
        canvas.drawPath(dish, outline);
        canvas.drawLine(
          const Offset(0, -3),
          const Offset(0, -13),
          Paint()
            ..color = const Color(0xFFFF7A3B)
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(
          const Offset(0, -14),
          3.2,
          Paint()..color = const Color(0xFFFF7A3B),
        );
        // Pulsing cyan signal wave arc.
        final sigAlpha = (1.0 - (elapsedTime * 1.4 % 1.0)).clamp(0.0, 1.0);
        final sigR = 6.0 + (elapsedTime * 1.4 % 1.0) * 14.0;
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, -14), radius: sigR),
          -math.pi * 0.8,
          math.pi * 0.6,
          false,
          Paint()
            ..color = const Color(0xFF2FA4F2).withValues(alpha: sigAlpha * 0.85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round,
        );
        canvas.restore();
        // Sleek white explorer bridge dome.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-46, -38, 44, 34),
            const Radius.circular(14),
          ),
          Paint()..color = const Color(0xFFECF4FF),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-46, -38, 44, 34),
            const Radius.circular(14),
          ),
          outline,
        );
        // Panoramic cyan visor window.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-40, -31, 32, 13),
            const Radius.circular(6.5),
          ),
          Paint()..color = const Color(0xFF1F78B4),
        );
        canvas.drawLine(
          const Offset(-35, -27),
          const Offset(-16, -27),
          Paint()
            ..color = const Color(0xFFB3EFFF).withValues(alpha: 0.78)
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawRect(
          const Rect.fromLTWH(-43, -13, 38, 4.5),
          Paint()..color = const Color(0xFF2FA4F2),
        );
        break;

      case 8: // Palm Tree
        // Curved segmented tropical palm trunk.
        final trunk = Path()
          ..moveTo(-29, -4)
          ..quadraticBezierTo(-24, -30, -14, -56)
          ..lineTo(-8, -55)
          ..quadraticBezierTo(-15, -30, -19, -4)
          ..close();
        canvas.drawPath(trunk, Paint()..color = const Color(0xFFA97142));
        canvas.drawPath(trunk, outline);
        // Bark rings.
        final ringPaint = Paint()
          ..color = const Color(0xFF7B4E2A)
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round;
        for (int r = 0; r < 5; r++) {
          final t = (r + 1) / 6.0;
          final rx = -24 + t * 11;
          final ry = -6 - t * 46;
          canvas.drawLine(Offset(rx - 4, ry), Offset(rx + 4.5, ry - 1), ringPaint);
        }
        // Swaying lush palm fronds.
        final sway = math.sin(elapsedTime * 2.8) * 0.08;
        canvas.save();
        canvas.translate(-11, -56);
        canvas.rotate(sway);
        const angles = <double>[-2.65, -2.05, -1.35, -0.65, -0.1, 0.45];
        for (int f = 0; f < angles.length; f++) {
          canvas.save();
          canvas.rotate(angles[f]);
          final frond = Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(16, -12, 31, 3)
            ..quadraticBezierTo(15, 2, 0, 0)
            ..close();
          canvas.drawPath(
            frond,
            Paint()
              ..color = f.isEven
                  ? const Color(0xFF3CC466)
                  : const Color(0xFF289F4F),
          );
          canvas.drawPath(frond, outline);
          canvas.restore();
        }
        // Cluster of 3 cute brown coconuts!
        for (final off in const <Offset>[
          Offset(-4, 4),
          Offset(4, 4),
          Offset(0, 0),
        ]) {
          canvas.drawCircle(off, 4.8, Paint()..color = const Color(0xFF794827));
          canvas.drawCircle(off, 4.8, outline);
          canvas.drawCircle(
            off.translate(-1.3, -1.5),
            1.2,
            Paint()..color = const Color(0xFFB58057),
          );
        }
        canvas.restore();
        break;

      case 9: // Cupcake Cabin
        // Golden pleated cupcake wrapper base.
        final liner = Path()
          ..moveTo(-43, -28)
          ..lineTo(3, -28)
          ..lineTo(-2, -4)
          ..lineTo(-38, -4)
          ..close();
        canvas.drawPath(liner, Paint()..color = const Color(0xFFFFD56B));
        for (int p = 0; p < 5; p++) {
          final px = -36.0 + p * 8.0;
          canvas.drawLine(
            Offset(px, -27),
            Offset(px + (p - 2) * -1.2, -5),
            Paint()
              ..color = const Color(0xFFDDA138)
              ..strokeWidth = 2.0,
          );
        }
        canvas.drawPath(liner, outline);
        // Cute round blue cabin window in the liner.
        canvas.drawCircle(
          const Offset(-20, -16),
          7.0,
          Paint()..color = const Color(0xFF7CE8FF),
        );
        canvas.drawCircle(const Offset(-20, -16), 7.0, outline);
        canvas.drawCircle(
          const Offset(-22.2, -18.2),
          2.0,
          Paint()..color = Colors.white,
        );
        // Fluffy pink frosting dome with scalloped drips.
        final icing = Path()
          ..moveTo(-46, -27)
          ..quadraticBezierTo(-42, -54, -20, -56)
          ..quadraticBezierTo(2, -54, 6, -27)
          ..quadraticBezierTo(-1, -21, -7, -28)
          ..quadraticBezierTo(-13, -20, -20, -28)
          ..quadraticBezierTo(-27, -20, -33, -28)
          ..quadraticBezierTo(-40, -21, -46, -27)
          ..close();
        canvas.drawPath(icing, Paint()..color = const Color(0xFFFF8EC7));
        canvas.drawPath(icing, outline);
        // White cream swirl top.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-20, -54), width: 22, height: 11),
          Paint()..color = const Color(0xFFFFF8FC),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-20, -54), width: 22, height: 11),
          outline,
        );
        // Rainbow sprinkles!
        const sprinkleData = <(double, double, double, Color)>[
          (-34, -36, 0.4, Color(0xFFFFE156)),
          (-26, -45, -0.5, Color(0xFF4CC9F0)),
          (-14, -44, 0.6, Color(0xFF4CD964)),
          (-6, -35, -0.4, Color(0xFFB378FF)),
          (-19, -37, 0.2, Color(0xFFFF595E)),
        ];
        for (final (sx, sy, ang, col) in sprinkleData) {
          canvas.save();
          canvas.translate(sx, sy);
          canvas.rotate(ang);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: 6.0, height: 2.6),
              const Radius.circular(1.3),
            ),
            Paint()..color = col,
          );
          canvas.restore();
        }
        // Bright red cherry on top!
        canvas.drawLine(
          const Offset(-20, -64),
          const Offset(-14, -73),
          Paint()
            ..color = const Color(0xFF3CC466)
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(
          const Offset(-20, -62),
          7.0,
          Paint()..color = const Color(0xFFFF3E55),
        );
        canvas.drawCircle(const Offset(-20, -62), 7.0, outline);
        canvas.drawCircle(
          const Offset(-22.4, -64.5),
          2.0,
          Paint()..color = Colors.white,
        );
        break;
    }
  }

  // ---------------------------------------------------------------------------
  // 10 ANIMATED CAPTAINS (local origin `(0, 0)` = head center)
  // ---------------------------------------------------------------------------
  static void _paintCaptain(Canvas canvas, int index, double elapsedTime) {
    final wave = math.sin(elapsedTime * 5.2);
    final outline = _outline(1.6, 0.52);
    final eyePaint = Paint()..color = const Color(0xFF221E29);
    final shine = Paint()..color = Colors.white;
    final cheek = Paint()
      ..color = const Color(0xFFFF8AA6).withValues(alpha: 0.55);

    void drawWavingPaw(Color color, {bool isOctopus = false}) {
      if (isOctopus) return;
      canvas.drawLine(
        const Offset(10, 4),
        Offset(16.5, -2.5 + wave * 3.8),
        Paint()
          ..color = color
          ..strokeWidth = 4.6
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        Offset(17.0, -3.0 + wave * 3.8),
        2.8,
        Paint()..color = color,
      );
    }

    void drawHappyEyes({double y = -1.5, double dx = 4.2}) {
      canvas.drawCircle(Offset(-dx, y), 1.8, eyePaint);
      canvas.drawCircle(Offset(dx, y), 1.8, eyePaint);
      canvas.drawCircle(Offset(-dx - 0.5, y - 0.6), 0.7, shine);
      canvas.drawCircle(Offset(dx - 0.5, y - 0.6), 0.7, shine);
    }

    void drawSmile({double y = 3.8, double w = 5.4}) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(0, y), width: w, height: 4.0),
        0.15,
        math.pi - 0.30,
        false,
        Paint()
          ..color = const Color(0xFF2B2233)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // Cozy captain torso tucked behind gunwale.
    final shirtColor = switch (index) {
      0 => const Color(0xFF1F6FEB),
      1 => const Color(0xFFE53935),
      2 => const Color(0xFF1E88E5),
      3 => const Color(0xFF26C6DA),
      4 => const Color(0xFF2E3A54),
      5 => const Color(0xFF4CD168),
      6 => const Color(0xFF7B61FF),
      7 => const Color(0xFFA264FF),
      8 => const Color(0xFF63D458),
      _ => const Color(0xFFD6A85C),
    };
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-10, 7, 20, 14),
        const Radius.circular(6),
      ),
      Paint()..color = shirtColor,
    );

    switch (index) {
      case 0: // Sailor Bear
        drawWavingPaw(const Color(0xFF9C6644));
        for (final s in const <double>[-1.0, 1.0]) {
          canvas.drawCircle(
            Offset(s * 8.6, -8.5),
            4.5,
            Paint()..color = const Color(0xFF9C6644),
          );
          canvas.drawCircle(Offset(s * 8.6, -8.5), 4.5, outline);
          canvas.drawCircle(
            Offset(s * 8.6, -8.5),
            2.3,
            Paint()..color = const Color(0xFFE6B98E),
          );
        }
        canvas.drawCircle(
          Offset.zero,
          11.2,
          Paint()..color = const Color(0xFFAD7144),
        );
        canvas.drawCircle(Offset.zero, 11.2, outline);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 3.6), width: 10.5, height: 7.2),
          Paint()..color = const Color(0xFFF6D9B5),
        );
        drawHappyEyes();
        canvas.drawCircle(const Offset(-7.2, 2.5), 2.1, cheek);
        canvas.drawCircle(const Offset(7.2, 2.5), 2.1, cheek);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 2.0), width: 4.0, height: 2.8),
          eyePaint,
        );
        drawSmile();
        // White sailor cap.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-9.5, -14.5, 19, 6.5),
            const Radius.circular(3.5),
          ),
          Paint()..color = Colors.white,
        );
        canvas.drawRect(
          const Rect.fromLTWH(-9.5, -10.0, 19, 2.6),
          Paint()..color = const Color(0xFF1F4E9E),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-9.5, -14.5, 19, 6.5),
            const Radius.circular(3.5),
          ),
          outline,
        );
        break;

      case 1: // Pirate Kitty
        drawWavingPaw(const Color(0xFFFFB76B));
        for (final s in const <double>[-1.0, 1.0]) {
          final ear = Path()
            ..moveTo(s * 2.5, -8.5)
            ..lineTo(s * 10.5, -14.5)
            ..lineTo(s * 9.5, -2.5)
            ..close();
          canvas.drawPath(ear, Paint()..color = const Color(0xFFFFB76B));
          canvas.drawPath(ear, outline);
        }
        canvas.drawCircle(
          Offset.zero,
          11.0,
          Paint()..color = const Color(0xFFFFC182),
        );
        canvas.drawCircle(Offset.zero, 11.0, outline);
        // Red pirate bandana.
        final band = Path()
          ..moveTo(-10.5, -4.5)
          ..quadraticBezierTo(0, -14.5, 10.5, -4.5)
          ..quadraticBezierTo(0, -7.0, -10.5, -4.5)
          ..close();
        canvas.drawPath(band, Paint()..color = const Color(0xFFE53935));
        canvas.drawPath(band, outline);
        canvas.drawCircle(const Offset(-5.5, -7.8), 1.3, shine);
        canvas.drawCircle(const Offset(0.5, -9.2), 1.3, shine);
        canvas.drawCircle(const Offset(6.0, -7.5), 1.3, shine);
        // Cute eyepatch on left eye + happy sparkling right eye.
        canvas.drawLine(
          const Offset(-10.2, -3.5),
          const Offset(9.8, -5.0),
          Paint()
            ..color = const Color(0xFF221E29)
            ..strokeWidth = 1.6,
        );
        canvas.drawCircle(
          const Offset(-4.2, -1.5),
          3.4,
          Paint()..color = const Color(0xFF221E29),
        );
        canvas.drawCircle(const Offset(4.2, -1.5), 1.9, eyePaint);
        canvas.drawCircle(const Offset(3.6, -2.1), 0.7, shine);
        canvas.drawCircle(const Offset(-6.8, 2.5), 2.0, cheek);
        canvas.drawCircle(const Offset(6.8, 2.5), 2.0, cheek);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 1.8), width: 3.2, height: 2.2),
          Paint()..color = const Color(0xFFFF7AA2),
        );
        drawSmile();
        break;

      case 2: // Captain Duck
        drawWavingPaw(const Color(0xFFFFDE3B));
        canvas.drawCircle(
          Offset.zero,
          11.2,
          Paint()..color = const Color(0xFFFFDE3B),
        );
        canvas.drawCircle(Offset.zero, 11.2, outline);
        // Cute blue captain cap with black visor.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-10.5, -14.5, 21, 7.5),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFF1E88E5),
        );
        canvas.drawRect(
          const Rect.fromLTWH(-9, -8.5, 21, 2.8),
          Paint()..color = const Color(0xFF1E2942),
        );
        canvas.drawCircle(
          const Offset(0, -11.2),
          2.0,
          Paint()..color = const Color(0xFFFFD54F),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-10.5, -14.5, 21, 7.5),
            const Radius.circular(4),
          ),
          outline,
        );
        drawHappyEyes(y: -1.8);
        canvas.drawCircle(const Offset(-7.2, 2.2), 2.0, cheek);
        canvas.drawCircle(const Offset(7.2, 2.2), 2.0, cheek);
        // Bright orange bill.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(1.0, 3.0), width: 11.5, height: 6.4),
          Paint()..color = const Color(0xFFFF8C24),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(1.0, 3.0), width: 11.5, height: 6.4),
          outline,
        );
        drawSmile(y: 2.6, w: 6.8);
        break;

      case 3: // Surfer Pup
        drawWavingPaw(const Color(0xFFC68A55));
        // Floppy puppy ears.
        for (final s in const <double>[-1.0, 1.0]) {
          canvas.save();
          canvas.translate(s * 10.2, -1.0);
          canvas.rotate(s * 0.25);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 6.2, height: 14.0),
            Paint()..color = const Color(0xFF915D32),
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 6.2, height: 14.0),
            outline,
          );
          canvas.restore();
        }
        canvas.drawCircle(
          Offset.zero,
          11.0,
          Paint()..color = const Color(0xFFC68A55),
        );
        canvas.drawCircle(Offset.zero, 11.0, outline);
        // Cool surfer sunglasses!
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-9.2, -4.6, 8.2, 6.0),
            const Radius.circular(2.5),
          ),
          Paint()..color = const Color(0xFF1F2A3E),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(1.0, -4.6, 8.2, 6.0),
            const Radius.circular(2.5),
          ),
          Paint()..color = const Color(0xFF1F2A3E),
        );
        canvas.drawLine(
          const Offset(-1.2, -2.0),
          const Offset(1.2, -2.0),
          Paint()
            ..color = const Color(0xFF26C6DA)
            ..strokeWidth = 2.0,
        );
        canvas.drawLine(
          const Offset(-7.2, -3.2),
          const Offset(-4.2, 0.2),
          Paint()
            ..color = const Color(0xFF7CE8FF)
            ..strokeWidth = 1.4,
        );
        canvas.drawLine(
          const Offset(3.0, -3.2),
          const Offset(6.0, 0.2),
          Paint()
            ..color = const Color(0xFF7CE8FF)
            ..strokeWidth = 1.4,
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 3.0), width: 4.5, height: 3.0),
          eyePaint,
        );
        drawSmile(y: 4.4, w: 6.2);
        break;

      case 4: // Captain Penguin
        drawWavingPaw(const Color(0xFF2E3A54));
        canvas.drawCircle(
          Offset.zero,
          11.2,
          Paint()..color = const Color(0xFF2E3A54),
        );
        canvas.drawCircle(Offset.zero, 11.2, outline);
        canvas.drawCircle(const Offset(-3.8, 0.2), 5.6, shine);
        canvas.drawCircle(const Offset(3.8, 0.2), 5.6, shine);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 3.8), width: 14.8, height: 11.0),
          shine,
        );
        drawHappyEyes();
        canvas.drawCircle(const Offset(-7.0, 2.8), 2.0, cheek);
        canvas.drawCircle(const Offset(7.0, 2.8), 2.0, cheek);
        // Orange diamond beak.
        final beak = Path()
          ..moveTo(0, 0.6)
          ..lineTo(3.4, 3.2)
          ..lineTo(0, 5.6)
          ..lineTo(-3.4, 3.2)
          ..close();
        canvas.drawPath(beak, Paint()..color = const Color(0xFFFF8A2A));
        // Cozy red & white scarf.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-9.5, 7.2, 19, 4.8),
            const Radius.circular(2.4),
          ),
          Paint()..color = const Color(0xFFE53935),
        );
        canvas.drawRect(const Rect.fromLTWH(-3, 7.2, 4, 4.8), shine);
        break;

      case 5: // Baby Dino
        drawWavingPaw(const Color(0xFF4CD168));
        // 3 cute yellow spikes along top-left back of head!
        for (int s = 0; s < 3; s++) {
          final spike = Path()
            ..moveTo(-10.5 + s * 4.8, -4.5 - s * 3.0)
            ..lineTo(-12.5 + s * 4.8, -11.5 - s * 2.5)
            ..lineTo(-6.0 + s * 4.8, -8.5 - s * 2.2)
            ..close();
          canvas.drawPath(spike, Paint()..color = const Color(0xFFFFC93C));
          canvas.drawPath(spike, outline);
        }
        canvas.drawCircle(
          Offset.zero,
          11.2,
          Paint()..color = const Color(0xFF4CD168),
        );
        canvas.drawCircle(Offset.zero, 11.2, outline);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(2.0, 3.0), width: 12.0, height: 8.0),
          Paint()..color = const Color(0xFFA7F07A),
        );
        drawHappyEyes(y: -2.0);
        canvas.drawCircle(const Offset(4.0, 1.8), 1.0, eyePaint);
        drawSmile(y: 4.0, w: 6.4);
        break;

      case 6: // Space Bunny
        drawWavingPaw(const Color(0xFFFCEEFF));
        for (final s in const <double>[-1.0, 1.0]) {
          canvas.save();
          canvas.translate(s * 5.2, -13.0);
          canvas.rotate(s * 0.16);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 5.8, height: 12.4),
            Paint()..color = const Color(0xFFFCEEFF),
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 5.8, height: 12.4),
            outline,
          );
          canvas.drawOval(
            Rect.fromCenter(center: const Offset(0, 0.5), width: 2.8, height: 8.0),
            Paint()..color = const Color(0xFFFFB2C8),
          );
          canvas.restore();
        }
        canvas.drawCircle(
          Offset.zero,
          11.0,
          Paint()..color = const Color(0xFFFCEEFF),
        );
        canvas.drawCircle(Offset.zero, 11.0, outline);
        drawHappyEyes();
        canvas.drawCircle(const Offset(-6.8, 2.4), 2.1, cheek);
        canvas.drawCircle(const Offset(6.8, 2.4), 2.1, cheek);
        drawSmile(y: 3.6, w: 4.8);
        // Translucent lavender star space visor ring.
        canvas.drawCircle(
          Offset.zero,
          12.4,
          Paint()
            ..color = const Color(0xFF7B61FF).withValues(alpha: 0.22),
        );
        canvas.drawCircle(
          Offset.zero,
          12.4,
          Paint()
            ..color = const Color(0xFF7B61FF).withValues(alpha: 0.85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
        canvas.save();
        canvas.translate(9.0, -7.8);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 4.2,
          innerRadius: 2.0,
          paint: Paint()..color = const Color(0xFFFFE156),
        );
        canvas.restore();
        break;

      case 7: // Friendly Octopus
        drawWavingPaw(const Color(0xFFA264FF), isOctopus: true);
        // 3 waving octopus tentacles with pink suction dots!
        for (int t = 0; t < 3; t++) {
          final side = t == 0 ? -1.0 : 1.0;
          final lift = wave * (t == 1 ? 4.2 : -3.0);
          final tip = Offset(side * (12.0 + t * 2.2), 2.0 - t * 2.2 + lift);
          final tentacle = Path()
            ..moveTo(side * 6.0, 8.0)
            ..quadraticBezierTo(side * 12.0, 6.0 + lift * 0.5, tip.dx, tip.dy);
          canvas.drawPath(
            tentacle,
            Paint()
              ..color = const Color(0xFFA264FF)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 5.0
              ..strokeCap = StrokeCap.round,
          );
          canvas.drawCircle(
            tip,
            1.6,
            Paint()..color = const Color(0xFFFF9DE2),
          );
        }
        canvas.drawCircle(
          Offset.zero,
          11.4,
          Paint()..color = const Color(0xFFA264FF),
        );
        canvas.drawCircle(Offset.zero, 11.4, outline);
        canvas.drawCircle(
          const Offset(-4.5, -6.5),
          2.6,
          Paint()..color = Colors.white.withValues(alpha: 0.35),
        );
        drawHappyEyes();
        canvas.drawCircle(const Offset(-7.0, 2.5), 2.2, cheek);
        canvas.drawCircle(const Offset(7.0, 2.5), 2.2, cheek);
        drawSmile(y: 3.4, w: 6.0);
        break;

      case 8: // Royal Frog
        drawWavingPaw(const Color(0xFF63D458));
        // Big happy top eyes!
        for (final s in const <double>[-1.0, 1.0]) {
          canvas.drawCircle(
            Offset(s * 6.5, -9.0),
            4.8,
            Paint()..color = const Color(0xFF63D458),
          );
          canvas.drawCircle(Offset(s * 6.5, -9.0), 4.8, outline);
          canvas.drawCircle(Offset(s * 6.5, -9.0), 2.8, shine);
          canvas.drawCircle(Offset(s * 6.5, -8.8), 1.6, eyePaint);
          canvas.drawCircle(Offset(s * 7.0, -9.4), 0.6, shine);
        }
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 1.0), width: 22.8, height: 18.8),
          Paint()..color = const Color(0xFF63D458),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 1.0), width: 22.8, height: 18.8),
          outline,
        );
        canvas.drawCircle(const Offset(-7.2, 2.8), 2.3, cheek);
        canvas.drawCircle(const Offset(7.2, 2.8), 2.3, cheek);
        drawSmile(y: 2.2, w: 9.8);
        // Tiny golden royal crown perched between the eyes!
        final crown = Path()
          ..moveTo(-5.0, -8.0)
          ..lineTo(-5.5, -14.8)
          ..lineTo(-2.0, -11.5)
          ..lineTo(0, -15.8)
          ..lineTo(2.0, -11.5)
          ..lineTo(5.5, -14.8)
          ..lineTo(5.0, -8.0)
          ..close();
        canvas.drawPath(crown, Paint()..color = const Color(0xFFFFD54F));
        canvas.drawPath(crown, outline);
        canvas.drawCircle(
          const Offset(0, -11.0),
          1.2,
          Paint()..color = const Color(0xFFFF595E),
        );
        break;

      case 9: // Panda Explorer
        drawWavingPaw(const Color(0xFF333B4D));
        for (final s in const <double>[-1.0, 1.0]) {
          canvas.drawCircle(
            Offset(s * 8.6, -8.5),
            4.4,
            Paint()..color = const Color(0xFF333B4D),
          );
        }
        canvas.drawCircle(Offset.zero, 11.2, shine);
        canvas.drawCircle(Offset.zero, 11.2, outline);
        for (final s in const <double>[-1.0, 1.0]) {
          canvas.save();
          canvas.translate(s * 4.6, -1.5);
          canvas.rotate(s * -0.22);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 6.2, height: 4.8),
            Paint()..color = const Color(0xFF333B4D),
          );
          canvas.restore();
          canvas.drawCircle(Offset(s * 4.4, -1.6), 1.3, shine);
          canvas.drawCircle(Offset(s * 4.4, -1.6), 0.65, eyePaint);
        }
        canvas.drawCircle(const Offset(-7.2, 2.8), 2.0, cheek);
        canvas.drawCircle(const Offset(7.2, 2.8), 2.0, cheek);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 2.2), width: 3.6, height: 2.5),
          eyePaint,
        );
        drawSmile(y: 4.2, w: 4.5);
        // Cute khaki explorer hat.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, -9.2), width: 25.0, height: 6.0),
          Paint()..color = const Color(0xFFD6A85C),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, -9.2), width: 25.0, height: 6.0),
          outline,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-8.2, -16.2, 16.4, 8.0),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFFE3BA72),
        );
        canvas.drawRect(
          const Rect.fromLTWH(-8.2, -10.8, 16.4, 2.4),
          Paint()..color = const Color(0xFF8C532A),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-8.2, -16.2, 16.4, 8.0),
            const Radius.circular(4),
          ),
          outline,
        );
        break;
    }
  }

  // ---------------------------------------------------------------------------
  // 10 HULLS (spanning x = -68..+68, y = -8..+30, waterline y = +22)
  // ---------------------------------------------------------------------------
  static void _paintHull(Canvas canvas, int index, double elapsedTime) {
    final outline = _outline(2.2, 0.65);

    switch (index) {
      case 0: // Classic Tug
        final hull = Path()
          ..moveTo(-66, -4)
          ..lineTo(66, -8)
          ..quadraticBezierTo(68, 22, 46, 28)
          ..lineTo(-50, 28)
          ..quadraticBezierTo(-68, 22, -66, -4)
          ..close();
        canvas.drawPath(hull, Paint()..color = const Color(0xFFE6483B));
        // Cream upper sheer band.
        canvas.save();
        canvas.clipPath(hull);
        canvas.drawRect(
          const Rect.fromLTWH(-70, -10, 140, 14),
          Paint()..color = const Color(0xFFFFF5E1),
        );
        canvas.drawRect(
          const Rect.fromLTWH(-70, 2, 140, 5),
          Paint()..color = const Color(0xFF28354D),
        );
        canvas.restore();
        canvas.drawPath(hull, outline);
        // Brass-rimmed portholes.
        for (final px in const <double>[-30.0, 0.0, 30.0]) {
          canvas.drawCircle(
            Offset(px, 14),
            5.8,
            Paint()..color = const Color(0xFFFFD54F),
          );
          canvas.drawCircle(
            Offset(px, 14),
            3.8,
            Paint()..color = const Color(0xFF72E2FF),
          );
          canvas.drawCircle(Offset(px, 14), 5.8, _outline(1.3, 0.55));
        }
        // Dark rubber tire bumpers.
        for (final tx in const <double>[-48.0, 48.0]) {
          canvas.drawCircle(
            Offset(tx, 12),
            6.5,
            Paint()..color = const Color(0xFF2A3140),
          );
          canvas.drawCircle(
            Offset(tx, 12),
            2.6,
            Paint()..color = const Color(0xFF758299),
          );
        }
        break;

      case 1: // Pirate Ship
        // Sweeping bowsprit spar at bow.
        canvas.drawLine(
          const Offset(54, -4),
          const Offset(82, -16),
          Paint()
            ..color = const Color(0xFF6B3F1F)
            ..strokeWidth = 5.0
            ..strokeCap = StrokeCap.round,
        );
        final hull = Path()
          ..moveTo(-68, -14)
          ..lineTo(-42, -12)
          ..lineTo(-34, -4)
          ..lineTo(64, -6)
          ..quadraticBezierTo(68, 22, 46, 29)
          ..lineTo(-52, 29)
          ..quadraticBezierTo(-69, 20, -68, -14)
          ..close();
        canvas.drawPath(hull, Paint()..color = const Color(0xFF8C532A));
        canvas.save();
        canvas.clipPath(hull);
        // Timber plank lines & gold trim band.
        final plank = Paint()
          ..color = const Color(0xFF633719)
          ..strokeWidth = 1.6;
        canvas.drawLine(const Offset(-70, 10), const Offset(70, 10), plank);
        canvas.drawLine(const Offset(-70, 20), const Offset(70, 20), plank);
        canvas.drawRect(
          const Rect.fromLTWH(-70, -1, 140, 4.5),
          Paint()..color = const Color(0xFFFFCA3A),
        );
        canvas.restore();
        canvas.drawPath(hull, outline);
        for (final px in const <double>[-24.0, 4.0, 32.0]) {
          canvas.drawCircle(
            Offset(px, 14),
            5.0,
            Paint()..color = const Color(0xFFFFCA3A),
          );
          canvas.drawCircle(
            Offset(px, 14),
            3.2,
            Paint()..color = const Color(0xFF3E2414),
          );
        }
        break;

      case 2: // Rubber Ducky
        final body = Path()
          ..moveTo(-68, -6)
          ..quadraticBezierTo(-58, -16, -44, -4)
          ..lineTo(36, -4)
          ..quadraticBezierTo(44, -22, 56, -18)
          ..quadraticBezierTo(68, -14, 65, 8)
          ..quadraticBezierTo(62, 29, 34, 29)
          ..lineTo(-42, 29)
          ..quadraticBezierTo(-68, 26, -68, -6)
          ..close();
        canvas.drawPath(body, Paint()..color = const Color(0xFFFFD93D));
        canvas.drawPath(body, outline);
        // Orange smiling duck beak at bow!
        final beak = Path()
          ..moveTo(60, -9)
          ..quadraticBezierTo(78, -6, 62, 2)
          ..close();
        canvas.drawPath(beak, Paint()..color = const Color(0xFFFF8C24));
        canvas.drawPath(beak, outline);
        // Cute duck eye.
        canvas.drawCircle(
          const Offset(53, -9),
          3.4,
          Paint()..color = const Color(0xFF221E29),
        );
        canvas.drawCircle(
          const Offset(52, -10.2),
          1.2,
          Paint()..color = Colors.white,
        );
        // Sculpted fluffy side wing curve.
        final wing = Path()
          ..moveTo(-36, 4)
          ..quadraticBezierTo(-6, -1, 18, 8)
          ..quadraticBezierTo(-4, 24, -36, 16)
          ..close();
        canvas.drawPath(wing, Paint()..color = const Color(0xFFFFC107));
        canvas.drawPath(wing, _outline(1.8, 0.55));
        // Rosy cheek dot.
        canvas.drawCircle(
          const Offset(47, -2),
          3.2,
          Paint()..color = const Color(0xFFFF8AA6).withValues(alpha: 0.60),
        );
        break;

      case 3: // Shark Boat
        // Playful dorsal fin on stern deck.
        final fin = Path()
          ..moveTo(-56, -4)
          ..quadraticBezierTo(-58, -24, -40, -14)
          ..lineTo(-36, -4)
          ..close();
        canvas.drawPath(fin, Paint()..color = const Color(0xFF2166A6));
        canvas.drawPath(fin, outline);
        final hull = Path()
          ..moveTo(-68, -4)
          ..lineTo(42, -6)
          ..quadraticBezierTo(72, 2, 68, 16)
          ..quadraticBezierTo(60, 29, 36, 29)
          ..lineTo(-50, 29)
          ..quadraticBezierTo(-68, 22, -68, -4)
          ..close();
        canvas.drawPath(hull, Paint()..color = const Color(0xFF2B7DC4));
        canvas.save();
        canvas.clipPath(hull);
        // Soft pale shark belly underside.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(10, 32), width: 138, height: 28),
          Paint()..color = const Color(0xFFEFF8FF),
        );
        canvas.restore();
        canvas.drawPath(hull, outline);
        // Friendly wide shark grin with zig-zag teeth!
        final mouth = Path()
          ..moveTo(30, 12)
          ..quadraticBezierTo(52, 20, 66, 12);
        canvas.drawPath(
          mouth,
          Paint()
            ..color = const Color(0xFF1A3A5C)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.0
            ..strokeCap = StrokeCap.round,
        );
        for (int t = 0; t < 4; t++) {
          final tx = 36.0 + t * 7.5;
          final tooth = Path()
            ..moveTo(tx, 14)
            ..lineTo(tx + 3.0, 19)
            ..lineTo(tx + 6.0, 14.5)
            ..close();
          canvas.drawPath(tooth, Paint()..color = Colors.white);
        }
        // Gill slits + happy eye.
        for (int g = 0; g < 3; g++) {
          canvas.drawArc(
            Rect.fromCenter(center: Offset(8.0 + g * 6.0, 8), width: 6, height: 14),
            -0.9,
            1.8,
            false,
            _outline(1.8, 0.55),
          );
        }
        canvas.drawCircle(
          const Offset(46, 3),
          3.4,
          Paint()..color = const Color(0xFF1E2942),
        );
        canvas.drawCircle(
          const Offset(45, 2.0),
          1.2,
          Paint()..color = Colors.white,
        );
        break;

      case 4: // Unicorn Swan
        // Graceful arching swan neck rising at bow.
        final swan = Path()
          ..moveTo(-66, -6)
          ..quadraticBezierTo(-56, -18, -42, -4)
          ..lineTo(38, -4)
          ..quadraticBezierTo(48, -18, 46, -26)
          ..quadraticBezierTo(46, -34, 56, -33)
          ..quadraticBezierTo(65, -32, 62, -22)
          ..quadraticBezierTo(59, -12, 62, 4)
          ..quadraticBezierTo(64, 28, 38, 29)
          ..lineTo(-46, 29)
          ..quadraticBezierTo(-69, 24, -66, -6)
          ..close();
        canvas.drawPath(swan, Paint()..color = const Color(0xFFFFF8FF));
        canvas.drawPath(swan, outline);
        // Pastel gold unicorn horn!
        final horn = Path()
          ..moveTo(54, -32)
          ..lineTo(68, -46)
          ..lineTo(60, -29)
          ..close();
        canvas.drawPath(horn, Paint()..color = const Color(0xFFFFD54F));
        canvas.drawPath(horn, outline);
        // Coral beak & cheerful closed smile eye.
        final beak = Path()
          ..moveTo(61, -27)
          ..lineTo(71, -22)
          ..lineTo(60, -21)
          ..close();
        canvas.drawPath(beak, Paint()..color = const Color(0xFFFF85C8));
        canvas.drawPath(beak, outline);
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(55, -26), width: 6, height: 4),
          0.1,
          math.pi - 0.2,
          false,
          _outline(1.7, 0.8),
        );
        // Sculpted pink-tinted feathered wing!
        final wing = Path()
          ..moveTo(-48, 2)
          ..quadraticBezierTo(-10, -3, 24, 10)
          ..quadraticBezierTo(-10, 26, -46, 16)
          ..close();
        canvas.drawPath(wing, Paint()..color = const Color(0xFFFFD6F0));
        canvas.drawPath(wing, outline);
        canvas.drawLine(
          const Offset(-28, 8),
          const Offset(-4, 13),
          Paint()
            ..color = const Color(0xFFFF85C8)
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round,
        );
        break;

      case 5: // Viking Dragon
        final hull = Path()
          ..moveTo(-66, -18)
          ..quadraticBezierTo(-56, -4, -40, -4)
          ..lineTo(42, -4)
          ..quadraticBezierTo(58, -6, 62, -24)
          ..lineTo(70, -18)
          ..quadraticBezierTo(68, 24, 46, 29)
          ..lineTo(-50, 29)
          ..quadraticBezierTo(-70, 20, -66, -18)
          ..close();
        canvas.drawPath(hull, Paint()..color = const Color(0xFF249E6B));
        canvas.drawPath(hull, outline);
        // Friendly golden dragon prow head!
        canvas.drawCircle(
          const Offset(64, -22),
          8.0,
          Paint()..color = const Color(0xFFFFC93C),
        );
        canvas.drawCircle(const Offset(64, -22), 8.0, outline);
        canvas.drawCircle(
          const Offset(66, -24),
          2.0,
          Paint()..color = const Color(0xFF1E2942),
        );
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(66, -19), width: 7, height: 4),
          0.1,
          math.pi - 0.2,
          false,
          _outline(1.4, 0.8),
        );
        // 4 colorful round Viking shields hung along the gunwale!
        const shieldCols = <Color>[
          Color(0xFFFF595E),
          Color(0xFFFFCA3A),
          Color(0xFF22C3E6),
          Color(0xFFFF85C8),
        ];
        for (int i = 0; i < 4; i++) {
          final sx = -36.0 + i * 24.0;
          canvas.drawCircle(
            Offset(sx, 8),
            9.0,
            Paint()..color = shieldCols[i],
          );
          canvas.drawCircle(Offset(sx, 8), 9.0, outline);
          canvas.drawCircle(
            Offset(sx, 8),
            3.2,
            Paint()..color = const Color(0xFFECF4FF),
          );
        }
        break;

      case 6: // Rainbow Ferry
        final hull = Path()
          ..moveTo(-66, -6)
          ..lineTo(66, -6)
          ..quadraticBezierTo(68, 22, 50, 28)
          ..lineTo(-50, 28)
          ..quadraticBezierTo(-68, 22, -66, -6)
          ..close();
        canvas.save();
        canvas.clipPath(hull);
        const stripeH = 36.0 / 5.0;
        const fCols = <Color>[
          Color(0xFFFF6E6E),
          Color(0xFFFFC145),
          Color(0xFF66DE93),
          Color(0xFF4CC9F0),
          Color(0xFFA66BFF),
        ];
        for (int s = 0; s < 5; s++) {
          canvas.drawRect(
            Rect.fromLTWH(-70, -6 + s * stripeH, 140, stripeH + 0.8),
            Paint()..color = fCols[s],
          );
        }
        canvas.restore();
        canvas.drawPath(hull, outline);
        // 4 bright passenger windows across the ferry hull.
        for (int w = 0; w < 4; w++) {
          final wx = -39.0 + w * 26.0;
          canvas.drawCircle(
            Offset(wx, 10),
            6.2,
            Paint()..color = const Color(0xFFFFFFFF),
          );
          canvas.drawCircle(
            Offset(wx, 10),
            4.2,
            Paint()..color = const Color(0xFF72E2FF),
          );
          canvas.drawCircle(Offset(wx, 10), 6.2, _outline(1.3, 0.45));
        }
        break;

      case 7: // Dino Raft
        // Horizontal wooden logs tied with golden ropes.
        for (int l = 0; l < 3; l++) {
          final ly = -4.0 + l * 10.5;
          final indent = l == 2 ? 8.0 : 0.0;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(-64 + indent, ly, 128 - indent * 2, 11.5),
              const Radius.circular(6),
            ),
            Paint()
              ..color = l.isEven
                  ? const Color(0xFFA97142)
                  : const Color(0xFF8C5A32),
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(-64 + indent, ly, 128 - indent * 2, 11.5),
              const Radius.circular(6),
            ),
            outline,
          );
        }
        // Crisscross golden rope lashings.
        final rope = Paint()
          ..color = const Color(0xFFFFD56B)
          ..strokeWidth = 4.0
          ..strokeCap = StrokeCap.round;
        for (final rx in const <double>[-36.0, 28.0]) {
          canvas.drawLine(Offset(rx, -4), Offset(rx, 27), rope);
          canvas.drawLine(Offset(rx - 3, 2), Offset(rx + 3, 12), _outline(1.4, 0.6));
          canvas.drawLine(Offset(rx + 3, 2), Offset(rx - 3, 12), _outline(1.4, 0.6));
        }
        // Cute smiling baby-dino wooden figurehead at bow!
        canvas.drawCircle(
          const Offset(58, -1),
          11.0,
          Paint()..color = const Color(0xFF4CAF50),
        );
        canvas.drawCircle(const Offset(58, -1), 11.0, outline);
        canvas.drawCircle(
          const Offset(62, -4),
          2.2,
          Paint()..color = const Color(0xFF1E2942),
        );
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(62, 2), width: 9, height: 5),
          0.1,
          math.pi - 0.2,
          false,
          _outline(1.5, 0.8),
        );
        break;

      case 8: // Ice Cream Boat
        final cone = Path()
          ..moveTo(-66, -6)
          ..lineTo(66, -6)
          ..quadraticBezierTo(64, 24, 42, 29)
          ..lineTo(-42, 29)
          ..quadraticBezierTo(-64, 24, -66, -6)
          ..close();
        canvas.drawPath(cone, Paint()..color = const Color(0xFFE2A86B));
        // Waffle-cone crisscross scoring lines!
        canvas.save();
        canvas.clipPath(cone);
        final grid = Paint()
          ..color = const Color(0xFFC08245)
          ..strokeWidth = 1.6;
        for (double x = -80; x < 90; x += 14) {
          canvas.drawLine(Offset(x, -8), Offset(x + 28, 32), grid);
          canvas.drawLine(Offset(x, -8), Offset(x - 28, 32), grid);
        }
        canvas.restore();
        // Melting glossy pink frosting rim!
        final drip = Path()
          ..moveTo(-68, -7)
          ..lineTo(68, -7)
          ..lineTo(68, 3)
          ..quadraticBezierTo(56, 16, 46, 4)
          ..quadraticBezierTo(34, 18, 22, 5)
          ..quadraticBezierTo(8, 17, -6, 4)
          ..quadraticBezierTo(-22, 18, -36, 5)
          ..quadraticBezierTo(-52, 17, -68, 3)
          ..close();
        canvas.drawPath(drip, Paint()..color = const Color(0xFFFF8AC2));
        canvas.drawPath(cone, outline);
        canvas.drawPath(drip, outline);
        // Colorful candy sprinkles!
        const sp = <(double, double, Color)>[
          (-46, -1, Color(0xFFFFE156)),
          (-22, 2, Color(0xFF4CC9F0)),
          (4, 1, Color(0xFF4CD964)),
          (28, 3, Color(0xFFB378FF)),
          (50, -1, Color(0xFFFFE156)),
        ];
        for (final (sx, sy, c) in sp) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(sx, sy), width: 7.0, height: 3.0),
              const Radius.circular(1.5),
            ),
            Paint()..color = c,
          );
        }
        break;

      case 9: // Rescue Boat
        final hull = Path()
          ..moveTo(-66, -6)
          ..lineTo(64, -6)
          ..quadraticBezierTo(68, 22, 46, 28)
          ..lineTo(-50, 28)
          ..quadraticBezierTo(-68, 22, -66, -6)
          ..close();
        canvas.drawPath(hull, Paint()..color = const Color(0xFFFF6F26));
        canvas.save();
        canvas.clipPath(hull);
        // Bold white diagonal rescue stripe.
        final stripe = Path()
          ..moveTo(16, -8)
          ..lineTo(36, -8)
          ..lineTo(22, 30)
          ..lineTo(2, 30)
          ..close();
        canvas.drawPath(stripe, Paint()..color = Colors.white);
        canvas.drawRect(
          const Rect.fromLTWH(-70, 20, 140, 10),
          Paint()..color = const Color(0xFF23395D),
        );
        canvas.restore();
        canvas.drawPath(hull, outline);
        // Red & white life-preserver ring on the side!
        canvas.drawCircle(
          const Offset(-18, 9),
          10.5,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          const Offset(-18, 9),
          10.5,
          Paint()
            ..color = const Color(0xFFE53935)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.2,
        );
        canvas.drawCircle(
          const Offset(-18, 9),
          4.8,
          Paint()..color = const Color(0xFFFF6F26),
        );
        canvas.drawCircle(const Offset(-18, 9), 12.6, _outline(1.5, 0.55));
        break;
    }

    // Subtle sunlit top-lip gloss along the deck gunwale.
    if (index != 2 && index != 4 && index != 7 && index != 8) {
      canvas.drawLine(
        const Offset(-42, -3.5),
        const Offset(36, -3.5),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.28)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
    }
    // Unused parameter kept for consistent future wave animations.
    if (elapsedTime < -1.0) {
      canvas.drawCircle(Offset.zero, 0.1, Paint());
    }
  }

  // ---------------------------------------------------------------------------
  // 10 WAKE & SPLASH PARTICLE STYLES
  // ---------------------------------------------------------------------------
  static void paintWakeParticle(
    Canvas canvas,
    Offset pos, {
    required int wakeIndex,
    required double progress,
    required double size,
    required int colorArgb,
    required double seedAngle,
  }) {
    final safeIdx = wakeIndex.clamp(0, 9);
    final p = progress.clamp(0.0, 1.0);
    final fade = (1.0 - math.pow(p, 1.9)).toDouble().clamp(0.0, 1.0);
    if (fade <= 0.01 || size <= 0) return;

    final color = Color(colorArgb);
    final grow = 0.72 + p * 0.48;

    canvas.save();
    canvas.translate(pos.dx, pos.dy);

    switch (safeIdx) {
      case 0: // Foamy Waves
        final r = size * grow * 0.48;
        canvas.drawCircle(
          Offset(-r * 0.45, r * 0.12),
          r * 0.72,
          Paint()..color = const Color(0xFF7CE8FF).withValues(alpha: 0.85 * fade),
        );
        canvas.drawCircle(
          Offset(r * 0.42, r * 0.08),
          r * 0.65,
          Paint()..color = Colors.white.withValues(alpha: 0.92 * fade),
        );
        canvas.drawCircle(
          Offset(0, -r * 0.22),
          r * 0.82,
          Paint()..color = const Color(0xFFEAFBFF).withValues(alpha: 0.95 * fade),
        );
        break;

      case 1: // Rainbow Wake
        final w = size * grow * 1.1;
        for (int b = 0; b < 5; b++) {
          final col = _rainbowColors[b];
          canvas.drawArc(
            Rect.fromCenter(
              center: Offset(0, size * 0.2),
              width: w,
              height: w * 0.72 - b * 2.5,
            ),
            math.pi,
            math.pi,
            false,
            Paint()
              ..color = col.withValues(alpha: 0.92 * fade)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.6
              ..strokeCap = StrokeCap.round,
          );
        }
        break;

      case 2: // Giant Bubbles
        final r = size * grow * 0.56;
        canvas.drawCircle(
          Offset.zero,
          r,
          Paint()..color = const Color(0xFF9EEFFF).withValues(alpha: 0.34 * fade),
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

      case 3: // Golden Stars
        canvas.rotate(seedAngle + p * 2.4);
        final r = size * (0.50 + math.sin(p * math.pi) * 0.25);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: r,
          innerRadius: r * 0.46,
          paint: Paint()..color = const Color(0xFFFFDC3C).withValues(alpha: fade),
        );
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: r * 0.52,
          innerRadius: r * 0.24,
          paint: Paint()..color = const Color(0xFFFFF8C4).withValues(alpha: fade),
        );
        break;

      case 4: // Pink Hearts
        canvas.rotate(math.sin(seedAngle + p * 5.0) * 0.20);
        final r = size * (0.48 + p * 0.22);
        _drawHeartPath(
          canvas,
          r,
          Paint()..color = color.withValues(alpha: 0.95 * fade),
        );
        canvas.drawCircle(
          Offset(-r * 0.32, -r * 0.30),
          r * 0.16,
          Paint()..color = Colors.white.withValues(alpha: 0.72 * fade),
        );
        break;

      case 5: // Jumping Fish
        canvas.rotate(math.sin(seedAngle + p * math.pi) * -0.45);
        final s = (size / 18.0) * 0.92;
        canvas.scale(s);
        final fishCol = color.withValues(alpha: fade);
        final tail = Path()
          ..moveTo(-5, 0)
          ..lineTo(-12, -5.5)
          ..lineTo(-12, 5.5)
          ..close();
        canvas.drawPath(tail, Paint()..color = fishCol);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(1, 0), width: 15, height: 9.5),
          Paint()..color = fishCol,
        );
        canvas.drawCircle(
          const Offset(4.8, -1.2),
          1.3,
          Paint()..color = const Color(0xFF1E2942).withValues(alpha: fade),
        );
        canvas.drawCircle(
          const Offset(9, -6),
          1.8,
          Paint()..color = Colors.white.withValues(alpha: 0.85 * fade),
        );
        break;

      case 6: // Sea Glow
        final r = size * grow * 0.56;
        canvas.drawCircle(
          Offset.zero,
          r,
          Paint()
            ..color = const Color(0xFF4CFFD8).withValues(alpha: 0.45 * fade)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: r * 0.72,
          innerRadius: r * 0.28,
          paint: Paint()..color = const Color(0xFFEAFFFB).withValues(alpha: fade),
        );
        break;

      case 7: // Mini Duckies
        final s = (size / 18.0) * 0.9;
        canvas.scale(s);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-1, 3), width: 14, height: 8.5),
          Paint()..color = const Color(0xFFFFDF38).withValues(alpha: fade),
        );
        canvas.drawCircle(
          const Offset(3.5, -2.5),
          5.0,
          Paint()..color = const Color(0xFFFFDF38).withValues(alpha: fade),
        );
        final beak = Path()
          ..moveTo(7.5, -3)
          ..lineTo(12, -1)
          ..lineTo(7.5, 0.5)
          ..close();
        canvas.drawPath(
          beak,
          Paint()..color = const Color(0xFFFF8C24).withValues(alpha: fade),
        );
        canvas.drawCircle(
          const Offset(5.0, -3.5),
          1.1,
          Paint()..color = const Color(0xFF1E2942).withValues(alpha: fade),
        );
        break;

      case 8: // Flower Petals
        canvas.rotate(seedAngle + p * 3.0);
        final r = size * 0.34;
        for (int i = 0; i < 5; i++) {
          final a = i * (math.pi * 2 / 5);
          canvas.drawCircle(
            Offset(math.cos(a) * r, math.sin(a) * r),
            r * 0.68,
            Paint()..color = color.withValues(alpha: 0.92 * fade),
          );
        }
        canvas.drawCircle(
          Offset.zero,
          r * 0.52,
          Paint()..color = const Color(0xFFFFE15A).withValues(alpha: fade),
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
            WorldObjectsPainter.drawStarShape(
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

  static void _drawHeartPath(Canvas canvas, double r, Paint paint) {
    final path = Path()
      ..moveTo(0, r * 0.92)
      ..cubicTo(-r * 1.15, r * 0.15, -r * 1.1, -r * 0.85, 0, -r * 0.25)
      ..cubicTo(r * 1.1, -r * 0.85, r * 1.15, r * 0.15, 0, r * 0.92)
      ..close();
    canvas.drawPath(path, paint);
  }

  // ---------------------------------------------------------------------------
  // 40 THUMBNAILS FOR THE 5x2 BOAT BUILDER OPTION GRID
  // ---------------------------------------------------------------------------
  static void paintPartThumbnail(
    Canvas canvas,
    Size size, {
    required BoatPartArea area,
    required int index,
    required double elapsedTime,
  }) {
    final safeIdx = index.clamp(0, 9);
    final side = math.min(size.width, size.height);
    if (side <= 0) return;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);

    switch (area) {
      case BoatPartArea.hull:
        canvas.scale(side / 156.0);
        canvas.translate(0, 4);
        // Subtle water ribbon under thumbnail hull.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: const Offset(0, 27), width: 132, height: 10),
            const Radius.circular(5),
          ),
          Paint()..color = const Color(0xFF4CC9F0).withValues(alpha: 0.45),
        );
        _paintHull(canvas, safeIdx, elapsedTime);
        break;

      case BoatPartArea.sail:
        canvas.scale(side / 86.0);
        canvas.translate(18, 36);
        _paintSail(canvas, safeIdx, elapsedTime);
        break;

      case BoatPartArea.captain:
        canvas.scale(side / 35.0);
        canvas.translate(-1, 2);
        _paintCaptain(canvas, safeIdx, elapsedTime);
        break;

      case BoatPartArea.wake:
        final opt = BoatDesignCatalog.optionAt(BoatPartArea.wake, safeIdx);
        paintWakeParticle(
          canvas,
          Offset(-side * 0.16, side * 0.08),
          wakeIndex: safeIdx,
          progress: 0.35,
          size: side * 0.42,
          colorArgb: opt.accentColorArgb,
          seedAngle: 0.5,
        );
        paintWakeParticle(
          canvas,
          Offset(side * 0.12, -side * 0.06),
          wakeIndex: safeIdx,
          progress: 0.18,
          size: side * 0.52,
          colorArgb: opt.primaryColorArgb,
          seedAngle: 1.4,
        );
        break;
    }

    canvas.restore();
  }
}
