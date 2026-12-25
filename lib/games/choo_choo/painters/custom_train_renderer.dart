import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../rocket_adventure/painters/world_objects_painter.dart';
import '../models/train_design.dart';
import '../models/train_world.dart';

/// Shared storybook vector renderer for customizable trains across the Depot
/// creator, option thumbnail grid, and Choo-Choo Express gameplay canvas.
///
/// Canonical train coordinate frame centered around `(0, 0)`, facing RIGHT:
/// - Bottom of all wheels sits at `y = +40`
/// - Engine center at `x = +78`, front near `x = +132..+142`
/// - Smokestack nozzle rim near `(104, -34)` (`engineCenterX + 26, -34`)
/// - Car 1 center at `x = -26`
/// - Car 2 center at `x = -126` (rear bumper near `x = -172`)
class CustomTrainRenderer {
  const CustomTrainRenderer._();

  static const double engineCenterX = 78.0;
  static const double car1CenterX = -26.0;
  static const double car2CenterX = -126.0;
  static const double railLineY = 40.0;
  static const Offset smokestackTipOffset = Offset(engineCenterX + 26.0, -34.0);

  static const List<Color> _rainbowColors = <Color>[
    Color(0xFFFF595E),
    Color(0xFFFF924C),
    Color(0xFFFFCA3A),
    Color(0xFF8AC926),
    Color(0xFF1982C4),
    Color(0xFF9B5DE5),
  ];

  /// Paints the complete custom train facing RIGHT centered around `(0, 0)`.
  static void paintTrain(
    Canvas canvas, {
    required TrainDesign design,
    required double wheelAngle,
    required double elapsedTime,
    required List<AnimalFriend> passengers,
    List<double> carHopOffsets = const <double>[0.0, 0.0],
    double engineHopOffset = 0.0,
    double whistleSquash = 0.0,
    bool headlightOn = false,
    bool showSmokePreview = false,
  }) {
    final engineIdx = design.engineIndex.clamp(0, 9);
    final carIdx = design.carIndex.clamp(0, 9);
    final wheelsIdx = design.wheelsIndex.clamp(0, 9);
    final smokeIdx = design.smokeIndex.clamp(0, 9);

    final car1Hop = carHopOffsets.isNotEmpty ? carHopOffsets[0] : 0.0;
    final car2Hop = carHopOffsets.length > 1 ? carHopOffsets[1] : 0.0;
    final squash = whistleSquash.clamp(0.0, 1.0);

    // Subtle ground contact shadow beneath the train on the rails.
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(-14, railLineY + 2),
        width: 312,
        height: 11,
      ),
      Paint()
        ..color = const Color(0xFF101828).withValues(alpha: 0.24)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // 1. Optional warm golden headlight cone projecting ahead of the engine.
    if (headlightOn) {
      _paintHeadlightCone(canvas, engineHopOffset);
    }

    // 2. Soft animated chimney smoke preview (used on the Depot creator stage).
    if (showSmokePreview) {
      _paintSmokePreview(
        canvas,
        smokeIndex: smokeIdx,
        elapsedTime: elapsedTime,
        engineHopOffset: engineHopOffset,
      );
    }

    // 3. Bouncy dark couplers connecting Car 2 <-> Car 1 <-> Engine.
    _paintCoupler(
      canvas,
      leftAttach: Offset(car2CenterX + 41, 13 - car2Hop),
      rightAttach: Offset(car1CenterX - 41, 13 - car1Hop),
    );
    _paintCoupler(
      canvas,
      leftAttach: Offset(car1CenterX + 41, 13 - car1Hop),
      rightAttach: Offset(engineCenterX - 45, 13 - engineHopOffset),
    );

    // Distribute passengers cleanly across the two carriages.
    final car1Passengers = <AnimalFriend>[];
    final car2Passengers = <AnimalFriend>[];
    if (passengers.length == 1) {
      car1Passengers.add(passengers[0]);
    } else if (passengers.length == 2) {
      car1Passengers.add(passengers[0]);
      car2Passengers.add(passengers[1]);
    } else {
      for (int i = 0; i < passengers.length && i < 6; i++) {
        if (i.isEven) {
          car1Passengers.add(passengers[i]);
        } else {
          car2Passengers.add(passengers[i]);
        }
      }
    }

    // 4. Car 2 (rear carriage at x = -126).
    canvas.save();
    canvas.translate(car2CenterX, -car2Hop);
    _paintCarriage(
      canvas,
      carIndex: carIdx,
      wheelsIndex: wheelsIdx,
      wheelAngle: wheelAngle,
      elapsedTime: elapsedTime,
      passengers: car2Passengers,
      carSlot: 1,
    );
    canvas.restore();

    // 5. Car 1 (middle carriage at x = -26).
    canvas.save();
    canvas.translate(car1CenterX, -car1Hop);
    _paintCarriage(
      canvas,
      carIndex: carIdx,
      wheelsIndex: wheelsIdx,
      wheelAngle: wheelAngle,
      elapsedTime: elapsedTime,
      passengers: car1Passengers,
      carSlot: 0,
    );
    canvas.restore();

    // 6. Engine (front locomotive at x = +78) with optional whistle squash.
    canvas.save();
    canvas.translate(engineCenterX, railLineY - engineHopOffset);
    if (squash > 0) {
      final sx = 1.0 + math.sin(squash * math.pi) * 0.08;
      final sy = 1.0 - math.sin(squash * math.pi) * 0.09;
      canvas.scale(sx, sy);
    }
    canvas.translate(0, -railLineY);
    _paintEngine(
      canvas,
      engineIndex: engineIdx,
      wheelsIndex: wheelsIdx,
      wheelAngle: wheelAngle,
      elapsedTime: elapsedTime,
      headlightOn: headlightOn,
    );
    canvas.restore();
  }

  /// Paints a charming, unmistakable face for any of the 8 [AnimalFriend]s,
  /// with an optional waving little paw driven by [wavePhase].
  static void paintAnimalFace(
    Canvas canvas,
    Offset center, {
    required AnimalFriend animal,
    required double radius,
    double wavePhase = 0.0,
  }) {
    if (radius <= 0) return;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final s = radius / 12.0;
    canvas.scale(s);

    final outline = Paint()
      ..color = const Color(0xFF2B2233).withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final darkEye = Paint()..color = const Color(0xFF221E29);
    final eyeShine = Paint()..color = Colors.white;
    final cheekPaint = Paint()
      ..color = const Color(0xFFFF8AA6).withValues(alpha: 0.55);

    // Subtle waving little paw on the right side.
    final pawColor = _pawColorFor(animal);
    if (wavePhase != 0.0) {
      final waveY = math.sin(wavePhase) * 3.0;
      canvas.drawLine(
        const Offset(9, 4),
        Offset(14, -1 + waveY),
        Paint()
          ..color = pawColor
          ..strokeWidth = 4.0
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(Offset(14.5, -1.5 + waveY), 2.3, Paint()..color = pawColor);
    }

    switch (animal) {
      case AnimalFriend.bear:
        // Round bear ears.
        for (final side in const <double>[-1.0, 1.0]) {
          canvas.drawCircle(Offset(side * 8.5, -8.5), 4.5, Paint()..color = const Color(0xFF9C6239));
          canvas.drawCircle(Offset(side * 8.5, -8.5), 4.5, outline);
          canvas.drawCircle(Offset(side * 8.5, -8.5), 2.4, Paint()..color = const Color(0xFFE6B98E));
        }
        canvas.drawCircle(Offset.zero, 11.2, Paint()..color = const Color(0xFFAD7144));
        canvas.drawCircle(Offset.zero, 11.2, outline);
        // Cream muzzle.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 3.8), width: 10.5, height: 7.4),
          Paint()..color = const Color(0xFFF6D9B5),
        );
        // Eyes & cheeks.
        canvas.drawCircle(const Offset(-4.2, -1.8), 1.8, darkEye);
        canvas.drawCircle(const Offset(4.2, -1.8), 1.8, darkEye);
        canvas.drawCircle(const Offset(-4.7, -2.4), 0.7, eyeShine);
        canvas.drawCircle(const Offset(3.7, -2.4), 0.7, eyeShine);
        canvas.drawCircle(const Offset(-7.2, 2.2), 2.1, cheekPaint);
        canvas.drawCircle(const Offset(7.2, 2.2), 2.1, cheekPaint);
        // Nose & smile.
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 2.0), width: 4.0, height: 2.8),
          darkEye,
        );
        _drawMiniSmile(canvas, const Offset(0, 4.0), 4.8);
        break;

      case AnimalFriend.bunny:
        // Tall floppy bunny ears.
        for (final side in const <double>[-1.0, 1.0]) {
          canvas.save();
          canvas.translate(side * 5.4, -12.8);
          canvas.rotate(side * 0.16);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 5.8, height: 12.6),
            Paint()..color = const Color(0xFFFFFBFE),
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 5.8, height: 12.6),
            outline,
          );
          canvas.drawOval(
            Rect.fromCenter(center: const Offset(0, 0.4), width: 2.8, height: 8.0),
            Paint()..color = const Color(0xFFFFB2C8),
          );
          canvas.restore();
        }
        canvas.drawCircle(Offset.zero, 11.0, Paint()..color = const Color(0xFFFFFBFE));
        canvas.drawCircle(Offset.zero, 11.0, outline);
        canvas.drawCircle(const Offset(-4.0, -1.6), 1.8, darkEye);
        canvas.drawCircle(const Offset(4.0, -1.6), 1.8, darkEye);
        canvas.drawCircle(const Offset(-4.5, -2.2), 0.7, eyeShine);
        canvas.drawCircle(const Offset(3.5, -2.2), 0.7, eyeShine);
        canvas.drawCircle(const Offset(-6.8, 2.4), 2.3, cheekPaint);
        canvas.drawCircle(const Offset(6.8, 2.4), 2.3, cheekPaint);
        // Little pink triangle nose.
        final bNose = Path()
          ..moveTo(-2.1, 1.0)
          ..lineTo(2.1, 1.0)
          ..lineTo(0, 3.2)
          ..close();
        canvas.drawPath(bNose, Paint()..color = const Color(0xFFFF7AA2));
        _drawMiniSmile(canvas, const Offset(0, 3.6), 4.8);
        break;

      case AnimalFriend.fox:
        // Pointed fox ears with dark tips.
        for (final side in const <double>[-1.0, 1.0]) {
          final ear = Path()
            ..moveTo(side * 2.5, -8.0)
            ..lineTo(side * 10.8, -14.5)
            ..lineTo(side * 10.0, -2.0)
            ..close();
          canvas.drawPath(ear, Paint()..color = const Color(0xFFF2762E));
          canvas.drawPath(ear, outline);
          final tip = Path()
            ..moveTo(side * 7.8, -12.1)
            ..lineTo(side * 10.8, -14.5)
            ..lineTo(side * 10.4, -9.2)
            ..close();
          canvas.drawPath(tip, Paint()..color = const Color(0xFF3A2B28));
        }
        canvas.drawCircle(Offset.zero, 11.0, Paint()..color = const Color(0xFFF2762E));
        canvas.drawCircle(Offset.zero, 11.0, outline);
        // White cheek tufts.
        final cheeks = Path()
          ..moveTo(-11.0, 1.0)
          ..quadraticBezierTo(-5.0, 1.5, 0, -0.5)
          ..quadraticBezierTo(5.0, 1.5, 11.0, 1.0)
          ..quadraticBezierTo(8.5, 11.0, 0, 11.2)
          ..quadraticBezierTo(-8.5, 11.0, -11.0, 1.0)
          ..close();
        canvas.drawPath(cheeks, Paint()..color = const Color(0xFFFFF8EE));
        canvas.drawCircle(const Offset(-4.2, -2.0), 1.8, darkEye);
        canvas.drawCircle(const Offset(4.2, -2.0), 1.8, darkEye);
        canvas.drawCircle(const Offset(-4.7, -2.6), 0.7, eyeShine);
        canvas.drawCircle(const Offset(3.7, -2.6), 0.7, eyeShine);
        canvas.drawCircle(const Offset(-7.0, 3.0), 2.0, cheekPaint);
        canvas.drawCircle(const Offset(7.0, 3.0), 2.0, cheekPaint);
        canvas.drawCircle(const Offset(0, 2.2), 2.1, darkEye);
        _drawMiniSmile(canvas, const Offset(0, 4.4), 4.8);
        break;

      case AnimalFriend.panda:
        // Black round panda ears.
        for (final side in const <double>[-1.0, 1.0]) {
          canvas.drawCircle(Offset(side * 8.6, -8.5), 4.4, Paint()..color = const Color(0xFF282B36));
        }
        canvas.drawCircle(Offset.zero, 11.2, Paint()..color = const Color(0xFFFFFFFF));
        canvas.drawCircle(Offset.zero, 11.2, outline);
        // Classic tilted black eye patches.
        for (final side in const <double>[-1.0, 1.0]) {
          canvas.save();
          canvas.translate(side * 4.6, -1.6);
          canvas.rotate(side * -0.22);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 6.2, height: 4.8),
            Paint()..color = const Color(0xFF282B36),
          );
          canvas.restore();
          canvas.drawCircle(Offset(side * 4.4, -1.7), 1.3, eyeShine);
          canvas.drawCircle(Offset(side * 4.4, -1.7), 0.65, darkEye);
        }
        canvas.drawCircle(const Offset(-7.4, 2.8), 2.0, cheekPaint);
        canvas.drawCircle(const Offset(7.4, 2.8), 2.0, cheekPaint);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 2.2), width: 3.6, height: 2.5),
          darkEye,
        );
        _drawMiniSmile(canvas, const Offset(0, 4.2), 4.5);
        break;

      case AnimalFriend.lion:
        // Fluffy scalloped golden-orange mane.
        final manePaint = Paint()..color = const Color(0xFFD97925);
        for (int i = 0; i < 10; i++) {
          final a = i * (math.pi * 2 / 10);
          canvas.drawCircle(Offset(math.cos(a) * 11.2, math.sin(a) * 11.2), 4.4, manePaint);
        }
        canvas.drawCircle(Offset.zero, 10.6, Paint()..color = const Color(0xFFFFCA42));
        canvas.drawCircle(Offset.zero, 10.6, outline);
        canvas.drawCircle(const Offset(-3.8, -1.8), 1.7, darkEye);
        canvas.drawCircle(const Offset(3.8, -1.8), 1.7, darkEye);
        canvas.drawCircle(const Offset(-4.3, -2.3), 0.65, eyeShine);
        canvas.drawCircle(const Offset(3.3, -2.3), 0.65, eyeShine);
        canvas.drawCircle(const Offset(-6.5, 2.4), 2.0, cheekPaint);
        canvas.drawCircle(const Offset(6.5, 2.4), 2.0, cheekPaint);
        final lNose = Path()
          ..moveTo(-2.4, 1.0)
          ..lineTo(2.4, 1.0)
          ..lineTo(0, 3.4)
          ..close();
        canvas.drawPath(lNose, Paint()..color = const Color(0xFF75401C));
        _drawMiniSmile(canvas, const Offset(0, 3.8), 5.0);
        break;

      case AnimalFriend.frog:
        // Big happy bulging eyes on top of head.
        for (final side in const <double>[-1.0, 1.0]) {
          canvas.drawCircle(Offset(side * 6.0, -9.2), 4.6, Paint()..color = const Color(0xFF5AD65A));
          canvas.drawCircle(Offset(side * 6.0, -9.2), 4.6, outline);
          canvas.drawCircle(Offset(side * 6.0, -9.2), 2.8, Paint()..color = Colors.white);
          canvas.drawCircle(Offset(side * 6.0, -9.0), 1.6, darkEye);
          canvas.drawCircle(Offset(side * 6.5, -9.6), 0.6, eyeShine);
        }
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 1.0), width: 22.8, height: 18.8),
          Paint()..color = const Color(0xFF5AD65A),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 1.0), width: 22.8, height: 18.8),
          outline,
        );
        canvas.drawCircle(const Offset(-7.2, 2.8), 2.4, cheekPaint);
        canvas.drawCircle(const Offset(7.2, 2.8), 2.4, cheekPaint);
        _drawMiniSmile(canvas, const Offset(0, 2.2), 9.6);
        break;

      case AnimalFriend.penguin:
        canvas.drawCircle(Offset.zero, 11.2, Paint()..color = const Color(0xFF283952));
        canvas.drawCircle(Offset.zero, 11.2, outline);
        // Cute white heart-shaped inner face.
        canvas.drawCircle(const Offset(-3.8, 0.2), 5.8, Paint()..color = Colors.white);
        canvas.drawCircle(const Offset(3.8, 0.2), 5.8, Paint()..color = Colors.white);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 3.8), width: 15.2, height: 11.5),
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(const Offset(-4.2, -1.6), 1.8, darkEye);
        canvas.drawCircle(const Offset(4.2, -1.6), 1.8, darkEye);
        canvas.drawCircle(const Offset(-4.7, -2.2), 0.7, eyeShine);
        canvas.drawCircle(const Offset(3.7, -2.2), 0.7, eyeShine);
        canvas.drawCircle(const Offset(-7.0, 2.8), 2.1, cheekPaint);
        canvas.drawCircle(const Offset(7.0, 2.8), 2.1, cheekPaint);
        // Orange diamond beak.
        final beak = Path()
          ..moveTo(0, 0.6)
          ..lineTo(3.2, 3.1)
          ..lineTo(0, 5.4)
          ..lineTo(-3.2, 3.1)
          ..close();
        canvas.drawPath(beak, Paint()..color = const Color(0xFFFF982E));
        break;

      case AnimalFriend.kitty:
        // Pointy kitty ears with pink inner triangles.
        for (final side in const <double>[-1.0, 1.0]) {
          final ear = Path()
            ..moveTo(side * 2.5, -8.5)
            ..lineTo(side * 10.2, -14.2)
            ..lineTo(side * 9.8, -2.5)
            ..close();
          canvas.drawPath(ear, Paint()..color = const Color(0xFFFFB56B));
          canvas.drawPath(ear, outline);
          final inner = Path()
            ..moveTo(side * 4.8, -8.2)
            ..lineTo(side * 8.6, -11.5)
            ..lineTo(side * 8.3, -4.8)
            ..close();
          canvas.drawPath(inner, Paint()..color = const Color(0xFFFFA5C0));
        }
        canvas.drawCircle(Offset.zero, 11.0, Paint()..color = const Color(0xFFFFC182));
        canvas.drawCircle(Offset.zero, 11.0, outline);
        // Forehead tabby stripes.
        final stripe = Paint()
          ..color = const Color(0xFFD97D32)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(0, -10.0), const Offset(0, -6.2), stripe);
        canvas.drawLine(const Offset(-3.2, -9.2), const Offset(-2.6, -6.2), stripe);
        canvas.drawLine(const Offset(3.2, -9.2), const Offset(2.6, -6.2), stripe);
        canvas.drawCircle(const Offset(-4.2, -1.6), 1.8, darkEye);
        canvas.drawCircle(const Offset(4.2, -1.6), 1.8, darkEye);
        canvas.drawCircle(const Offset(-4.7, -2.2), 0.7, eyeShine);
        canvas.drawCircle(const Offset(3.7, -2.2), 0.7, eyeShine);
        canvas.drawCircle(const Offset(-6.8, 2.4), 2.0, cheekPaint);
        canvas.drawCircle(const Offset(6.8, 2.4), 2.0, cheekPaint);
        // Delicate whiskers.
        final whisker = Paint()
          ..color = const Color(0xFF5A3D28)
          ..strokeWidth = 0.9
          ..strokeCap = StrokeCap.round;
        for (final side in const <double>[-1.0, 1.0]) {
          canvas.drawLine(Offset(side * 5.8, 1.8), Offset(side * 12.2, 0.4), whisker);
          canvas.drawLine(Offset(side * 5.8, 3.2), Offset(side * 12.4, 3.2), whisker);
          canvas.drawLine(Offset(side * 5.8, 4.6), Offset(side * 12.0, 6.0), whisker);
        }
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 1.8), width: 3.2, height: 2.2),
          Paint()..color = const Color(0xFFFF7AA2),
        );
        _drawMiniSmile(canvas, const Offset(0, 3.5), 4.8);
        break;
    }

    canvas.restore();
  }

  static Color _pawColorFor(AnimalFriend animal) {
    switch (animal) {
      case AnimalFriend.bear:
        return const Color(0xFFAD7144);
      case AnimalFriend.bunny:
        return const Color(0xFFFFFBFE);
      case AnimalFriend.fox:
        return const Color(0xFFF2762E);
      case AnimalFriend.panda:
        return const Color(0xFF282B36);
      case AnimalFriend.lion:
        return const Color(0xFFFFCA42);
      case AnimalFriend.frog:
        return const Color(0xFF5AD65A);
      case AnimalFriend.penguin:
        return const Color(0xFF283952);
      case AnimalFriend.kitty:
        return const Color(0xFFFFC182);
    }
  }

  static void _drawMiniSmile(Canvas canvas, Offset center, double width) {
    canvas.drawArc(
      Rect.fromCenter(center: center, width: width, height: 4.0),
      0.15,
      math.pi - 0.30,
      false,
      Paint()
        ..color = const Color(0xFF2B2233)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
  }

  /// Paints any of the 10 animated chimney smoke styles at [pos].
  static void paintSmokeParticle(
    Canvas canvas,
    Offset pos, {
    required int smokeIndex,
    required double progress,
    required double size,
    required int colorArgb,
    required double seedAngle,
  }) {
    final safeIdx = smokeIndex.clamp(0, 9);
    final p = progress.clamp(0.0, 1.0);
    final fade = (1.0 - math.pow(p, 1.85)).toDouble().clamp(0.0, 1.0);
    if (fade <= 0.01 || size <= 0) return;

    final grow = 0.65 + p * 0.72;
    final color = Color(colorArgb);

    canvas.save();
    canvas.translate(pos.dx, pos.dy);

    switch (safeIdx) {
      case 0: // Fluffy Clouds
        final r = size * grow * 0.52;
        final puff = Paint()..color = Colors.white.withValues(alpha: 0.90 * fade);
        final tint = Paint()
          ..color = const Color(0xFFCDE8FF).withValues(alpha: 0.72 * fade);
        canvas.drawCircle(Offset(0, r * 0.18), r * 0.95, tint);
        canvas.drawCircle(Offset(-r * 0.55, r * 0.10), r * 0.72, puff);
        canvas.drawCircle(Offset(r * 0.55, r * 0.12), r * 0.70, puff);
        canvas.drawCircle(Offset(0, -r * 0.25), r * 0.85, puff);
        break;

      case 1: // Rainbow Puffs
        final hueIdx = ((seedAngle.abs() * 3.0).floor()) % _rainbowColors.length;
        final c1 = _rainbowColors[hueIdx];
        final c2 = _rainbowColors[(hueIdx + 2) % _rainbowColors.length];
        final r = size * grow * 0.50;
        canvas.drawCircle(
          Offset(-r * 0.45, r * 0.15),
          r * 0.78,
          Paint()..color = c2.withValues(alpha: 0.78 * fade),
        );
        canvas.drawCircle(
          Offset(r * 0.42, r * 0.10),
          r * 0.74,
          Paint()..color = color.withValues(alpha: 0.84 * fade),
        );
        canvas.drawCircle(
          Offset(0, -r * 0.24),
          r * 0.86,
          Paint()..color = c1.withValues(alpha: 0.88 * fade),
        );
        canvas.drawCircle(
          Offset(-r * 0.18, -r * 0.42),
          r * 0.28,
          Paint()..color = Colors.white.withValues(alpha: 0.55 * fade),
        );
        break;

      case 2: // Soap Bubbles
        final r = size * grow * 0.56;
        canvas.drawCircle(
          Offset.zero,
          r,
          Paint()..color = const Color(0xFF9EEFFF).withValues(alpha: 0.30 * fade),
        );
        canvas.drawCircle(
          Offset.zero,
          r,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.90 * fade)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: r * 0.86),
          math.pi * 0.2,
          math.pi * 0.45,
          false,
          Paint()
            ..color = const Color(0xFFFFB2EE).withValues(alpha: 0.75 * fade)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(
          Offset(-r * 0.34, -r * 0.34),
          r * 0.24,
          Paint()..color = Colors.white.withValues(alpha: 0.92 * fade),
        );
        break;

      case 3: // Golden Stars
        canvas.rotate(seedAngle + p * 2.2);
        final r = size * (0.52 + math.sin(p * math.pi) * 0.28);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: r,
          innerRadius: r * 0.48,
          paint: Paint()..color = const Color(0xFFFFD83B).withValues(alpha: fade),
        );
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: r * 0.56,
          innerRadius: r * 0.26,
          paint: Paint()..color = const Color(0xFFFFF8C4).withValues(alpha: fade),
        );
        break;

      case 4: // Pink Hearts
        canvas.rotate(math.sin(seedAngle + p * 6.0) * 0.22);
        final r = size * (0.48 + p * 0.32);
        final heartColor = Color.lerp(
          const Color(0xFFFF5C9D),
          const Color(0xFFFF9EC4),
          (math.sin(seedAngle) * 0.5 + 0.5),
        )!;
        _drawHeartPath(canvas, r, Paint()..color = heartColor.withValues(alpha: 0.94 * fade));
        canvas.drawCircle(
          Offset(-r * 0.34, -r * 0.34),
          r * 0.16,
          Paint()..color = Colors.white.withValues(alpha: 0.65 * fade),
        );
        break;

      case 5: // Music Notes
        canvas.rotate(math.sin(seedAngle + p * 5.0) * 0.20);
        final s = (size / 20.0) * (0.78 + p * 0.32);
        canvas.scale(s);
        final noteCol = color.withValues(alpha: fade);
        final halo = Paint()
          ..color = Colors.white.withValues(alpha: 0.92 * fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        final stroke = Paint()
          ..color = noteCol
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        final stem = Path()
          ..moveTo(2.0, 5.0)
          ..lineTo(2.0, -9.5)
          ..quadraticBezierTo(9.5, -6.5, 8.0, 0.5);
        canvas.drawPath(stem, halo);
        canvas.drawCircle(const Offset(-2.6, 5.8), 5.6, Paint()..color = Colors.white.withValues(alpha: 0.92 * fade));
        canvas.drawPath(stem, stroke);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-2.6, 5.8), width: 8.6, height: 6.4),
          Paint()..color = noteCol,
        );
        break;

      case 6: // Mini Fireworks
        final radius = size * (0.28 + p * 0.78);
        final rays = 8;
        for (int i = 0; i < rays; i++) {
          final a = seedAngle + i * (math.pi * 2 / rays);
          final rayColor = _rainbowColors[i % _rainbowColors.length];
          final inner = radius * 0.28;
          canvas.drawLine(
            Offset(math.cos(a) * inner, math.sin(a) * inner),
            Offset(math.cos(a) * radius, math.sin(a) * radius),
            Paint()
              ..color = rayColor.withValues(alpha: fade)
              ..strokeWidth = 2.4
              ..strokeCap = StrokeCap.round,
          );
          canvas.drawCircle(
            Offset(math.cos(a) * radius, math.sin(a) * radius),
            2.2,
            Paint()..color = Colors.white.withValues(alpha: 0.92 * fade),
          );
        }
        canvas.drawCircle(
          Offset.zero,
          3.0,
          Paint()..color = const Color(0xFFFFE156).withValues(alpha: fade),
        );
        break;

      case 7: // Flapping Butterflies
        final flap = 0.42 + 0.58 * math.sin(p * 18.0 + seedAngle).abs();
        final tilt = math.sin(seedAngle + p * 5.0) * 0.25;
        canvas.rotate(tilt);
        final s = (size / 22.0) * (0.85 + p * 0.30);
        canvas.scale(s);
        final wingColor = _rainbowColors[(seedAngle.abs() * 2).floor() % _rainbowColors.length];
        final wingColor2 = color == wingColor ? const Color(0xFFFFE156) : color;
        for (final side in const <double>[-1.0, 1.0]) {
          canvas.save();
          canvas.scale(side * flap, 1.0);
          canvas.drawOval(
            Rect.fromCenter(center: const Offset(5.6, -3.4), width: 10.6, height: 8.6),
            Paint()..color = wingColor.withValues(alpha: 0.95 * fade),
          );
          canvas.drawOval(
            Rect.fromCenter(center: const Offset(4.4, 3.6), width: 7.4, height: 6.4),
            Paint()..color = wingColor2.withValues(alpha: 0.92 * fade),
          );
          canvas.drawCircle(
            const Offset(6.2, -3.8),
            1.8,
            Paint()..color = Colors.white.withValues(alpha: 0.72 * fade),
          );
          canvas.restore();
        }
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 2.6, height: 10.5),
            const Radius.circular(2),
          ),
          Paint()..color = const Color(0xFF3E2D4C).withValues(alpha: fade),
        );
        break;

      case 8: // Cotton Candy swirls
        final r = size * grow * 0.56;
        canvas.rotate(p * 1.4 + seedAngle * 0.4);
        canvas.drawCircle(
          Offset(-r * 0.34, r * 0.14),
          r * 0.74,
          Paint()..color = const Color(0xFFFFA6D6).withValues(alpha: 0.88 * fade),
        );
        canvas.drawCircle(
          Offset(r * 0.34, -r * 0.10),
          r * 0.74,
          Paint()..color = const Color(0xFF9EE4FF).withValues(alpha: 0.88 * fade),
        );
        canvas.drawCircle(
          Offset(0, -r * 0.22),
          r * 0.58,
          Paint()..color = const Color(0xFFFFF4FA).withValues(alpha: 0.85 * fade),
        );
        // Cute candy spiral line.
        final swirl = Path();
        for (double t = 0.0; t < math.pi * 2.5; t += 0.28) {
          final sr = (t / (math.pi * 2.5)) * r * 0.72;
          final pt = Offset(math.cos(t) * sr, math.sin(t) * sr);
          if (t == 0.0) {
            swirl.moveTo(pt.dx, pt.dy);
          } else {
            swirl.lineTo(pt.dx, pt.dy);
          }
        }
        canvas.drawPath(
          swirl,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.78 * fade)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.round,
        );
        break;

      case 9: // Party Confetti
        final spread = size * (0.28 + p * 0.58);
        for (int i = 0; i < 4; i++) {
          final a = seedAngle + i * (math.pi * 0.52);
          final pt = Offset(math.cos(a) * spread, math.sin(a) * spread * 0.72);
          final pieceColor = _rainbowColors[(i + (seedAngle.abs() * 2).floor()) % _rainbowColors.length];
          canvas.save();
          canvas.translate(pt.dx, pt.dy);
          canvas.rotate(a + p * 5.0 * (i.isEven ? 1 : -1));
          if (i == 0) {
            WorldObjectsPainter.drawStarShape(
              canvas,
              outerRadius: size * 0.28,
              innerRadius: size * 0.13,
              paint: Paint()..color = pieceColor.withValues(alpha: fade),
            );
          } else {
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(center: Offset.zero, width: size * 0.36, height: size * 0.18),
                const Radius.circular(1.5),
              ),
              Paint()..color = pieceColor.withValues(alpha: fade),
            );
          }
          canvas.restore();
        }
        break;
    }

    canvas.restore();
  }

  /// Paints a crisp, unmistakable mini icon for the 5×2 Creator option grid.
  static void paintPartThumbnail(
    Canvas canvas,
    Size size, {
    required TrainPartArea area,
    required int index,
    required double elapsedTime,
  }) {
    final safeIdx = index.clamp(0, 9);
    final side = math.min(size.width, size.height);
    if (side <= 0) return;

    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.5);

    switch (area) {
      case TrainPartArea.engine:
        final s = side / 124.0;
        canvas.scale(s);
        canvas.translate(-8.0, 2.0);
        _paintEngine(
          canvas,
          engineIndex: safeIdx,
          wheelsIndex: 0,
          wheelAngle: elapsedTime * 2.2,
          elapsedTime: elapsedTime,
          headlightOn: false,
        );
        break;

      case TrainPartArea.cars:
        final s = side / 108.0;
        canvas.scale(s);
        canvas.translate(0.0, 4.0);
        _paintCarriage(
          canvas,
          carIndex: safeIdx,
          wheelsIndex: 0,
          wheelAngle: elapsedTime * 2.0,
          elapsedTime: elapsedTime,
          passengers: <AnimalFriend>[AnimalFriend.values[safeIdx % AnimalFriend.values.length]],
          carSlot: safeIdx,
        );
        break;

      case TrainPartArea.wheels:
        final r = side * 0.39;
        _paintWheel(
          canvas,
          center: Offset.zero,
          radius: r,
          wheelsIndex: safeIdx,
          angle: elapsedTime * 1.9,
        );
        break;

      case TrainPartArea.smoke:
        final opt = TrainDesignCatalog.optionAt(TrainPartArea.smoke, safeIdx);
        final phase = (elapsedTime * 0.55) % 1.0;
        paintSmokeParticle(
          canvas,
          Offset(-side * 0.14, side * 0.16),
          smokeIndex: safeIdx,
          progress: 0.25 + phase * 0.18,
          size: side * 0.42,
          colorArgb: opt.secondaryColorArgb,
          seedAngle: 0.6,
        );
        paintSmokeParticle(
          canvas,
          Offset(side * 0.12, -side * 0.14),
          smokeIndex: safeIdx,
          progress: 0.12 + ((phase + 0.5) % 1.0) * 0.24,
          size: side * 0.48,
          colorArgb: opt.primaryColorArgb,
          seedAngle: 2.1,
        );
        break;
    }

    canvas.restore();
  }

  static void _paintHeadlightCone(Canvas canvas, double engineHopOffset) {
    final origin = Offset(engineCenterX + 52, -4 - engineHopOffset);
    final conePath = Path()
      ..moveTo(origin.dx, origin.dy - 5)
      ..lineTo(origin.dx + 165, origin.dy - 68)
      ..lineTo(origin.dx + 165, origin.dy + 54)
      ..lineTo(origin.dx, origin.dy + 6)
      ..close();

    canvas.drawPath(
      conePath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            const Color(0xFFFFF4A3).withValues(alpha: 0.55),
            const Color(0xFFFFE156).withValues(alpha: 0.18),
            Colors.transparent,
          ],
          stops: const <double>[0.0, 0.55, 1.0],
        ).createShader(Rect.fromLTWH(origin.dx, origin.dy - 68, 165, 122)),
    );
  }

  static void _paintSmokePreview(
    Canvas canvas, {
    required int smokeIndex,
    required double elapsedTime,
    required double engineHopOffset,
  }) {
    final opt = TrainDesignCatalog.optionAt(TrainPartArea.smoke, smokeIndex);
    final palette = <int>[
      opt.primaryColorArgb,
      opt.secondaryColorArgb,
      opt.accentColorArgb,
    ];
    final stackX = smokestackTipOffset.dx;
    final stackY = smokestackTipOffset.dy - 6 - engineHopOffset;

    for (int i = 0; i < 5; i++) {
      final cycle = ((elapsedTime * 0.58) + i / 5.0) % 1.0;
      final driftX = -cycle * 96.0 + math.sin(cycle * 6.0 + i) * 6.0;
      final driftY = -cycle * 66.0;
      paintSmokeParticle(
        canvas,
        Offset(stackX + driftX, stackY + driftY),
        smokeIndex: smokeIndex,
        progress: cycle,
        size: 16.0 + cycle * 12.0,
        colorArgb: palette[i % palette.length],
        seedAngle: i * 1.37 + 0.4,
      );
    }
  }

  static void _paintCoupler(
    Canvas canvas, {
    required Offset leftAttach,
    required Offset rightAttach,
  }) {
    canvas.drawLine(
      leftAttach,
      rightAttach,
      Paint()
        ..color = const Color(0xFF232B3A)
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      leftAttach,
      rightAttach,
      Paint()
        ..color = const Color(0xFF606E88)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
    final mid = Offset.lerp(leftAttach, rightAttach, 0.5)!;
    canvas.drawCircle(mid, 4.0, Paint()..color = const Color(0xFF39465C));
    canvas.drawCircle(mid, 1.8, Paint()..color = const Color(0xFFFFD54F));
  }

  // ===========================================================================
  // ENGINE (10 DISTINCT DESIGNS)
  // ===========================================================================

  static void _paintEngine(
    Canvas canvas, {
    required int engineIndex,
    required int wheelsIndex,
    required double wheelAngle,
    required double elapsedTime,
    required bool headlightOn,
  }) {
    final opt = TrainDesignCatalog.optionAt(TrainPartArea.engine, engineIndex);
    final primary = Color(opt.primaryColorArgb);
    final secondary = Color(opt.secondaryColorArgb);
    final accent = Color(opt.accentColorArgb);
    final outline = Paint()
      ..color = const Color(0xFF1F273B).withValues(alpha: 0.34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    // 1. Rear-back cowcatcher / front bumper.
    final cowcatcher = Path()
      ..moveTo(46, 12)
      ..lineTo(64, 29)
      ..lineTo(44, 29)
      ..close();
    canvas.drawPath(cowcatcher, Paint()..color = secondary);
    canvas.drawPath(cowcatcher, outline);
    for (int i = 0; i < 3; i++) {
      final lx = 48.0 + i * 5.0;
      canvas.drawLine(
        Offset(lx, 15 + i * 3.0),
        Offset(lx + 4, 28),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35)
          ..strokeWidth = 1.6,
      );
    }

    // 2. Smokestack near (+26, -34) in engine-local coordinates.
    _paintSmokestack(canvas, engineIndex, primary, secondary, accent, outline);

    // 3. Engine boiler & cab silhouette depending on style.
    if (engineIndex == 2) {
      // Blue Bullet: sleek aerodynamic streamlined locomotive.
      final bulletPath = Path()
        ..moveTo(-44, 16)
        ..lineTo(-44, -26)
        ..quadraticBezierTo(-42, -34, -28, -34)
        ..lineTo(2, -34)
        ..cubicTo(24, -34, 48, -14, 56, 4)
        ..quadraticBezierTo(58, 16, 44, 16)
        ..close();
      canvas.drawPath(bulletPath, Paint()..color = primary);
      canvas.save();
      canvas.clipPath(bulletPath);
      canvas.drawRect(
        const Rect.fromLTWH(-46, 0, 108, 7),
        Paint()..color = accent,
      );
      canvas.drawRect(
        const Rect.fromLTWH(-46, 7, 108, 10),
        Paint()..color = secondary,
      );
      canvas.drawRect(
        const Rect.fromLTWH(-46, -34, 108, 6),
        Paint()..color = Colors.white.withValues(alpha: 0.32),
      );
      canvas.restore();
      canvas.drawPath(bulletPath, outline);

      // Wrap-around sleek windshield & engineer window.
      final glass = Path()
        ..moveTo(8, -28)
        ..quadraticBezierTo(28, -26, 38, -8)
        ..lineTo(14, -8)
        ..lineTo(8, -18)
        ..close();
      canvas.drawPath(glass, Paint()..color = const Color(0xFF0E2A4F));
      canvas.drawLine(
        const Offset(15, -24),
        const Offset(26, -12),
        Paint()
          ..color = const Color(0xFF9DF2FF).withValues(alpha: 0.72)
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round,
      );
      _paintEngineerWindow(canvas, const Rect.fromLTWH(-34, -24, 30, 20), elapsedTime, accent);
    } else {
      // Classic sturdy locomotive chassis + boiler + tall cozy cab.
      final cabRect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-44, -34, 40, 50),
        const Radius.circular(6),
      );
      canvas.drawRRect(cabRect, Paint()..color = secondary);
      canvas.drawRRect(cabRect, outline);

      // Cab roof overhang.
      final roofRect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-48, -40, 48, 9),
        const Radius.circular(4.5),
      );
      canvas.drawRRect(roofRect, Paint()..color = engineIndex == 9 ? const Color(0xFFFF80B5) : primary);
      canvas.drawRRect(roofRect, outline);

      // Main boiler barrel.
      final boilerRect = RRect.fromRectAndCorners(
        const Rect.fromLTWH(-6, -20, 54, 36),
        topRight: Radius.circular(engineIndex == 1 ? 18 : 10),
        bottomRight: Radius.circular(engineIndex == 1 ? 18 : 10),
      );
      canvas.drawRRect(boilerRect, Paint()..color = primary);
      canvas.save();
      canvas.clipPath(Path()..addRRect(boilerRect));
      _paintEngineBodyPattern(canvas, engineIndex, primary, secondary, accent, elapsedTime);
      // Soft cylindrical shine.
      canvas.drawRect(
        const Rect.fromLTWH(-8, -20, 60, 10),
        Paint()..color = Colors.white.withValues(alpha: 0.22),
      );
      canvas.restore();
      canvas.drawRRect(boilerRect, outline);

      // Boiler front nose plate.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(41, -18, 9, 32),
          const Radius.circular(4.5),
        ),
        Paint()..color = engineIndex == 1 ? accent : secondary,
      );

      // Happy engineer conductor peeking from the cab window!
      _paintEngineerWindow(canvas, const Rect.fromLTWH(-36, -26, 24, 21), elapsedTime, accent);
    }

    // 4. Unique silhouette toppers & front face accents for all 10 engines.
    _paintEngineTopperAndDetails(canvas, engineIndex, primary, secondary, accent, elapsedTime, outline);

    // 5. Heavy dark chassis running board underneath.
    final chassis = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-46, 13, 98, 9),
      const Radius.circular(4),
    );
    canvas.drawRRect(chassis, Paint()..color = const Color(0xFF232C3F));
    canvas.drawRect(
      const Rect.fromLTWH(-42, 14, 90, 2.5),
      Paint()..color = accent.withValues(alpha: 0.85),
    );

    // 6. Front brass headlight lamp (glows warmly when headlightOn).
    final lampCenter = const Offset(51, -4);
    if (headlightOn) {
      canvas.drawCircle(
        lampCenter,
        11.0,
        Paint()
          ..color = const Color(0xFFFFF199).withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: lampCenter, width: 7, height: 11),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF313B4F),
    );
    canvas.drawCircle(
      lampCenter.translate(2.5, 0),
      3.5,
      Paint()..color = headlightOn ? const Color(0xFFFFFFB8) : const Color(0xFFFFD54F),
    );

    // 7. Three animated wheels under the engine (bottoms all at y = +40!).
    const rearDrive = Offset(-24, 23); // r=17 -> 23+17 = 40
    const frontDrive = Offset(14, 23); // r=17 -> 23+17 = 40
    const guideWheel = Offset(43, 29); // r=11 -> 29+11 = 40
    _paintWheel(canvas, center: rearDrive, radius: 17, wheelsIndex: wheelsIndex, angle: wheelAngle);
    _paintWheel(canvas, center: frontDrive, radius: 17, wheelsIndex: wheelsIndex, angle: wheelAngle);
    _paintWheel(canvas, center: guideWheel, radius: 11, wheelsIndex: wheelsIndex, angle: wheelAngle * 1.45);

    // 8. Animated brass piston connecting rod driven by wheelAngle!
    final crankOffset = Offset(math.cos(wheelAngle) * 8.2, math.sin(wheelAngle) * 8.2);
    final rodLeft = rearDrive + crankOffset;
    final rodRight = frontDrive + crankOffset;
    // Piston housing cylinder above front guide wheel.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(27, 17, 16, 10),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF475570),
    );
    // Connecting shaft into piston housing.
    canvas.drawLine(
      rodRight,
      const Offset(34, 22),
      Paint()
        ..color = const Color(0xFFD5DEE8)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
    // Brass coupling bar between the two drive wheels.
    canvas.drawLine(
      rodLeft,
      rodRight,
      Paint()
        ..color = const Color(0xFF7D5310)
        ..strokeWidth = 7.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      rodLeft,
      rodRight,
      Paint()
        ..color = const Color(0xFFFFD54F)
        ..strokeWidth = 4.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(rodLeft, 3.6, Paint()..color = const Color(0xFFE6483B));
    canvas.drawCircle(rodRight, 3.6, Paint()..color = const Color(0xFFE6483B));
    canvas.drawCircle(rodLeft, 1.4, Paint()..color = Colors.white);
    canvas.drawCircle(rodRight, 1.4, Paint()..color = Colors.white);
  }

  static void _paintSmokestack(
    Canvas canvas,
    int engineIndex,
    Color primary,
    Color secondary,
    Color accent,
    Paint outline,
  ) {
    final stackColor = engineIndex == 9 ? const Color(0xFFFF6E9E) : secondary;
    final rimColor = accent;

    if (engineIndex == 2) {
      // Sleek low vent on Blue Bullet.
      final vent = RRect.fromRectAndRadius(
        const Rect.fromLTWH(16, -34, 20, 9),
        const Radius.circular(4),
      );
      canvas.drawRRect(vent, Paint()..color = secondary);
      canvas.drawRRect(vent, outline);
      return;
    }

    final stack = Path()
      ..moveTo(19, -18)
      ..lineTo(33, -18)
      ..lineTo(36, -34)
      ..lineTo(16, -34)
      ..close();
    canvas.drawPath(stack, Paint()..color = stackColor);
    if (engineIndex == 9) {
      // Candy cane stripes on smokestack.
      canvas.drawLine(
        const Offset(18, -28),
        const Offset(34, -22),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 3.5,
      );
    }
    canvas.drawPath(stack, outline);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(14, -37, 24, 6),
        const Radius.circular(3),
      ),
      Paint()..color = rimColor,
    );
  }

  static void _paintEngineBodyPattern(
    Canvas canvas,
    int engineIndex,
    Color primary,
    Color secondary,
    Color accent,
    double elapsedTime,
  ) {
    switch (engineIndex) {
      case 0: // Classic Steam brass bands
        canvas.drawRect(const Rect.fromLTWH(6, -22, 4.5, 40), Paint()..color = accent);
        canvas.drawRect(const Rect.fromLTWH(24, -22, 4.5, 40), Paint()..color = accent);
        break;
      case 1: // Sunny Express orange race stripe & sun rays
        canvas.drawRect(const Rect.fromLTWH(-8, 2, 60, 7), Paint()..color = secondary);
        canvas.drawCircle(const Offset(18, -5), 8.0, Paint()..color = accent);
        break;
      case 3: // Dino scale spots
        for (final pt in const <Offset>[Offset(6, 4), Offset(18, -4), Offset(28, 6), Offset(35, -5)]) {
          canvas.drawCircle(pt, 4.6, Paint()..color = secondary.withValues(alpha: 0.65));
        }
        break;
      case 4: // Unicorn pastel rainbow sweep
        for (int i = 0; i < 4; i++) {
          canvas.drawRect(
            Rect.fromLTWH(-6, -12.0 + i * 6.0, 56, 4.5),
            Paint()..color = _rainbowColors[i].withValues(alpha: 0.65),
          );
        }
        break;
      case 5: // Rainbow Circus vertical bands
        for (int i = 0; i < 6; i++) {
          canvas.drawRect(
            Rect.fromLTWH(-6 + i * 9.5, -22, 9.5, 40),
            Paint()..color = _rainbowColors[i % _rainbowColors.length],
          );
        }
        break;
      case 6: // Ocean Shark white belly & gill lines
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(20, 18), width: 64, height: 22),
          Paint()..color = accent,
        );
        for (int i = 0; i < 3; i++) {
          canvas.drawLine(
            Offset(4.0 + i * 5.0, -7),
            Offset(2.0 + i * 5.0, 5),
            Paint()
              ..color = secondary
              ..strokeWidth = 2.0
              ..strokeCap = StrokeCap.round,
          );
        }
        break;
      case 7: // Bumblebee bold charcoal stripes
        for (int i = 0; i < 3; i++) {
          canvas.drawRect(
            Rect.fromLTWH(2.0 + i * 14.0, -22, 7.0, 40),
            Paint()..color = secondary,
          );
        }
        break;
      case 8: // Galaxy Star twinkling golden stars & dots
        for (final pt in const <Offset>[Offset(6, -8), Offset(22, 4), Offset(34, -9), Offset(12, 8)]) {
          canvas.drawCircle(pt, 1.5, Paint()..color = Colors.white.withValues(alpha: 0.78));
        }
        canvas.save();
        canvas.translate(18, -2);
        canvas.rotate(elapsedTime * 0.6);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 6.5,
          innerRadius: 3.0,
          paint: Paint()..color = accent,
        );
        canvas.restore();
        break;
      case 9: // Candy Mint peppermint swirl badge
        canvas.drawCircle(const Offset(18, -2), 11, Paint()..color = Colors.white);
        for (int i = 0; i < 6; i++) {
          final a = i * (math.pi / 3) + elapsedTime * 0.8;
          canvas.drawArc(
            Rect.fromCircle(center: const Offset(18, -2), radius: 10),
            a,
            math.pi / 6,
            true,
            Paint()..color = secondary,
          );
        }
        canvas.drawCircle(const Offset(18, -2), 3.4, Paint()..color = Colors.white);
        break;
    }
  }

  static void _paintEngineTopperAndDetails(
    Canvas canvas,
    int engineIndex,
    Color primary,
    Color secondary,
    Color accent,
    double elapsedTime,
    Paint outline,
  ) {
    switch (engineIndex) {
      case 0: // Classic Steam: brass dome + swinging golden bell
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(6, -20), width: 18, height: 18),
          math.pi,
          math.pi,
          true,
          Paint()..color = accent,
        );
        // Cute brass bell.
        final bellSwing = math.sin(elapsedTime * 4.0) * 0.14;
        canvas.save();
        canvas.translate(10, -29);
        canvas.rotate(bellSwing);
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(0, 1), width: 10, height: 10),
          math.pi,
          math.pi,
          true,
          Paint()..color = const Color(0xFFFFE156),
        );
        canvas.drawCircle(const Offset(0, 2), 1.8, Paint()..color = const Color(0xFFB57C14));
        canvas.restore();
        break;

      case 1: // Sunny Express: beaming happy sun emblem + front eyes
        _drawCuteFrontEyes(canvas, const Offset(39, -9));
        break;

      case 2: // Blue Bullet: subtle glowing speed tail fin
        final fin = Path()
          ..moveTo(-40, -34)
          ..lineTo(-48, -44)
          ..lineTo(-26, -34)
          ..close();
        canvas.drawPath(fin, Paint()..color = accent);
        canvas.drawPath(fin, outline);
        break;

      case 3: // Dino Engine: row of bright amber dorsal spikes + grinning teeth!
        for (int i = 0; i < 4; i++) {
          final sx = -38.0 + i * 16.0;
          final sy = i == 0 ? -40.0 : -20.0;
          final spike = Path()
            ..moveTo(sx, sy)
            ..lineTo(sx + 6, sy - 11)
            ..lineTo(sx + 12, sy)
            ..close();
          canvas.drawPath(spike, Paint()..color = accent);
          canvas.drawPath(spike, outline);
        }
        _drawCuteFrontEyes(canvas, const Offset(38, -11));
        _drawFriendlyGrinTeeth(canvas, const Offset(39, 3), width: 16);
        break;

      case 4: // Unicorn Royal: sparkling golden horn, cute ears & rainbow mane!
        final horn = Path()
          ..moveTo(35, -18)
          ..lineTo(48, -43)
          ..lineTo(43, -15)
          ..close();
        canvas.drawPath(horn, Paint()..color = accent);
        canvas.drawPath(horn, outline);
        // Cute unicorn ear.
        final ear = Path()
          ..moveTo(3, -20)
          ..lineTo(8, -32)
          ..lineTo(14, -20)
          ..close();
        canvas.drawPath(ear, Paint()..color = Colors.white);
        canvas.drawPath(ear, outline);
        // Flowing rainbow mane along cab roof!
        for (int i = 0; i < 4; i++) {
          canvas.drawCircle(
            Offset(-40.0 + i * 9.0, -40.0 + math.sin(elapsedTime * 5 + i) * 1.5),
            6.2,
            Paint()..color = _rainbowColors[i],
          );
        }
        _drawCuteFrontEyes(canvas, const Offset(38, -8));
        break;

      case 5: // Rainbow Circus: scalloped colorful roof canopy & flag
        canvas.drawLine(
          const Offset(-24, -40),
          const Offset(-24, -52),
          Paint()
            ..color = const Color(0xFFFFD54F)
            ..strokeWidth = 2.6,
        );
        final flag = Path()
          ..moveTo(-24, -52)
          ..lineTo(-10, -47)
          ..lineTo(-24, -42)
          ..close();
        canvas.drawPath(flag, Paint()..color = const Color(0xFFFF595E));
        for (int i = 0; i < 5; i++) {
          canvas.drawCircle(
            Offset(-42.0 + i * 9.0, -32),
            5.2,
            Paint()..color = _rainbowColors[i],
          );
        }
        break;

      case 6: // Ocean Shark: prominent curved dorsal fin & friendly teeth grin!
        final dorsal = Path()
          ..moveTo(-1, -20)
          ..quadraticBezierTo(6, -42, 20, -28)
          ..quadraticBezierTo(15, -24, 15, -20)
          ..close();
        canvas.drawPath(dorsal, Paint()..color = secondary);
        canvas.drawPath(dorsal, outline);
        _drawCuteFrontEyes(canvas, const Offset(37, -10));
        _drawFriendlyGrinTeeth(canvas, const Offset(38, 4), width: 19);
        break;

      case 7: // Bumblebee: bobbing antennae & fluttering translucent wing!
        final bob = math.sin(elapsedTime * 7.0) * 2.5;
        final antPaint = Paint()
          ..color = secondary
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(36, -18), Offset(41, -34 + bob), antPaint);
        canvas.drawLine(const Offset(42, -16), Offset(48, -31 - bob), antPaint);
        canvas.drawCircle(Offset(41, -34 + bob), 3.4, Paint()..color = primary);
        canvas.drawCircle(Offset(48, -31 - bob), 3.4, Paint()..color = primary);
        // Fluttering bee wing on boiler top.
        final flutter = math.sin(elapsedTime * 16.0) * 0.14;
        canvas.save();
        canvas.translate(8, -20);
        canvas.rotate(-0.35 + flutter);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-6, -10), width: 22, height: 12),
          Paint()..color = Colors.white.withValues(alpha: 0.78),
        );
        canvas.restore();
        _drawCuteFrontEyes(canvas, const Offset(37, -7));
        break;

      case 8: // Galaxy Star: clear starry dome with mini crescent moon!
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(4, -20), width: 22, height: 22),
          math.pi,
          math.pi,
          true,
          Paint()..color = const Color(0xFF9DF2FF).withValues(alpha: 0.65),
        );
        canvas.save();
        canvas.translate(4, -25);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 5.5,
          innerRadius: 2.6,
          paint: Paint()..color = accent,
        );
        canvas.restore();
        // Little moon floating above roof.
        canvas.drawCircle(const Offset(-24, -47), 6.2, Paint()..color = accent);
        canvas.drawCircle(const Offset(-21.5, -48.5), 5.0, Paint()..color = secondary);
        break;

      case 9: // Candy Mint: frosted roof icing & cherry finial!
        for (int i = 0; i < 5; i++) {
          canvas.drawCircle(
            Offset(-43.0 + i * 9.5, -31),
            5.0,
            Paint()..color = Colors.white,
          );
        }
        canvas.drawCircle(const Offset(-24, -44), 5.6, Paint()..color = const Color(0xFFFF3860));
        canvas.drawCircle(const Offset(-25.8, -45.8), 1.6, Paint()..color = Colors.white);
        break;
    }
  }

  static void _drawCuteFrontEyes(Canvas canvas, Offset pos) {
    canvas.drawCircle(pos, 5.2, Paint()..color = Colors.white);
    canvas.drawCircle(pos.translate(1.4, 0.2), 2.8, Paint()..color = const Color(0xFF1F273B));
    canvas.drawCircle(pos.translate(0.5, -1.2), 1.2, Paint()..color = Colors.white);
  }

  static void _drawFriendlyGrinTeeth(Canvas canvas, Offset pos, {required double width}) {
    final grin = Path()
      ..moveTo(pos.dx - width * 0.5, pos.dy)
      ..quadraticBezierTo(pos.dx, pos.dy + 9.0, pos.dx + width * 0.5, pos.dy - 1.5)
      ..close();
    canvas.drawPath(grin, Paint()..color = const Color(0xFF282033));
    for (int i = 0; i < 3; i++) {
      final tx = pos.dx - width * 0.30 + i * (width * 0.28);
      final tooth = Path()
        ..moveTo(tx - 2.2, pos.dy + 0.2)
        ..lineTo(tx + 2.2, pos.dy + 0.2)
        ..lineTo(tx, pos.dy + 4.4)
        ..close();
      canvas.drawPath(tooth, Paint()..color = Colors.white);
    }
  }

  static void _paintEngineerWindow(
    Canvas canvas,
    Rect rect,
    double elapsedTime,
    Color accent,
  ) {
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(6));
    canvas.drawRRect(rrect, Paint()..color = const Color(0xFF1C2942));
    canvas.save();
    canvas.clipRRect(rrect);
    // Warm cab interior glow.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF7BE8FF).withValues(alpha: 0.45), const Color(0xFFFFF4C2).withValues(alpha: 0.25)],
        ).createShader(rect),
    );
    // Cute waving engineer bear/driver inside!
    final center = Offset(rect.center.dx - 1, rect.bottom - 7.5);
    paintAnimalFace(
      canvas,
      center,
      animal: AnimalFriend.bear,
      radius: 7.2,
      wavePhase: elapsedTime * 6.5,
    );
    // Tiny conductor cap on engineer!
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center.translate(0, -6.5), width: 14, height: 5),
        const Radius.circular(2.5),
      ),
      Paint()..color = const Color(0xFF2858B8),
    );
    canvas.drawRect(
      Rect.fromLTWH(center.dx - 4, center.dy - 5.0, 12, 2.2),
      Paint()..color = const Color(0xFF162C5B),
    );
    canvas.restore();
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  // ===========================================================================
  // CARRIAGES (10 DISTINCT DESIGNS)
  // ===========================================================================

  static void _paintCarriage(
    Canvas canvas, {
    required int carIndex,
    required int wheelsIndex,
    required double wheelAngle,
    required double elapsedTime,
    required List<AnimalFriend> passengers,
    required int carSlot,
  }) {
    final opt = TrainDesignCatalog.optionAt(TrainPartArea.cars, carIndex);
    final primary = Color(opt.primaryColorArgb);
    final secondary = Color(opt.secondaryColorArgb);
    final accent = Color(opt.accentColorArgb);
    final outline = Paint()
      ..color = const Color(0xFF1F273B).withValues(alpha: 0.34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    // 1. Roof & toppers drawn behind peeking open-top friends if needed.
    _paintCarriageRoof(canvas, carIndex, primary, secondary, accent, elapsedTime, outline);

    // 2. Main carriage body box (-41 .. +41, -22 .. +18).
    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-41, -22, 82, 40),
      Radius.circular(carIndex == 9 ? 6 : 9),
    );
    canvas.drawRRect(bodyRect, Paint()..color = carIndex == 3 ? secondary : primary);

    // Clip interior patterns & windows cleanly to carriage body.
    canvas.save();
    canvas.clipRRect(bodyRect);
    _paintCarriageBodyPattern(canvas, carIndex, primary, secondary, accent, elapsedTime);
    // Subtle top sheen.
    canvas.drawRect(
      const Rect.fromLTWH(-41, -22, 82, 8),
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );
    canvas.restore();
    canvas.drawRRect(bodyRect, outline);

    // 3. Cute windows & waving peeking AnimalFriend passengers!
    _paintCarriagePassengers(canvas, carIndex, passengers, elapsedTime, secondary, accent);

    // 4. Zoo bars overlaid in front for Safari Zoo car.
    if (carIndex == 1) {
      for (int i = -2; i <= 2; i++) {
        canvas.drawLine(
          Offset(i * 13.0, -18),
          Offset(i * 13.0, 2),
          Paint()
            ..color = secondary.withValues(alpha: 0.55)
            ..strokeWidth = 2.0,
        );
      }
    }

    // 5. Fish Tank swimming orange fish & rising bubbles inside glass!
    if (carIndex == 6) {
      final fishOffset = math.sin(elapsedTime * 2.2 + carSlot * 1.4) * 18.0;
      final facingRight = math.cos(elapsedTime * 2.2 + carSlot * 1.4) >= 0;
      canvas.save();
      canvas.translate(fishOffset, 8.0);
      if (!facingRight) canvas.scale(-1, 1);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 12, height: 7.5),
        Paint()..color = accent,
      );
      final tail = Path()
        ..moveTo(-5, 0)
        ..lineTo(-10, -4)
        ..lineTo(-10, 4)
        ..close();
      canvas.drawPath(tail, Paint()..color = accent);
      canvas.drawCircle(const Offset(3, -1), 1.1, Paint()..color = const Color(0xFF1F273B));
      canvas.restore();
      for (int b = 0; b < 3; b++) {
        final by = 12.0 - ((elapsedTime * 16 + b * 10) % 24);
        canvas.drawCircle(
          Offset(-24.0 + b * 24.0, by),
          2.2,
          Paint()..color = Colors.white.withValues(alpha: 0.72),
        );
      }
    }

    // 6. Dark chassis beam underneath the car.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-43, 15, 86, 7),
        const Radius.circular(3.5),
      ),
      Paint()..color = const Color(0xFF232C3F),
    );

    // 7. Two animated spinning wheels (bottoms at y = 27 + 13 = +40!).
    _paintWheel(
      canvas,
      center: const Offset(-22, 27),
      radius: 13,
      wheelsIndex: wheelsIndex,
      angle: wheelAngle * 1.25,
    );
    _paintWheel(
      canvas,
      center: const Offset(22, 27),
      radius: 13,
      wheelsIndex: wheelsIndex,
      angle: wheelAngle * 1.25,
    );
  }

  static void _paintCarriageRoof(
    Canvas canvas,
    int carIndex,
    Color primary,
    Color secondary,
    Color accent,
    double elapsedTime,
    Paint outline,
  ) {
    switch (carIndex) {
      case 0: // Cozy Coach rounded roof
        final roof = RRect.fromRectAndRadius(
          const Rect.fromLTWH(-45, -28, 90, 9),
          const Radius.circular(4.5),
        );
        canvas.drawRRect(roof, Paint()..color = const Color(0xFFFFF4DC));
        canvas.drawRRect(roof, outline);
        break;

      case 1: // Safari Zoo bamboo roof
        final roof = RRect.fromRectAndRadius(
          const Rect.fromLTWH(-46, -29, 92, 9),
          const Radius.circular(4),
        );
        canvas.drawRRect(roof, Paint()..color = secondary);
        canvas.drawRRect(roof, outline);
        break;

      case 2: // Circus Wagon scalloped tent canopy & pennant flag
        final tent = Path()
          ..moveTo(-45, -22)
          ..quadraticBezierTo(0, -45, 45, -22)
          ..close();
        canvas.drawPath(tent, Paint()..color = primary);
        canvas.drawPath(tent, outline);
        canvas.drawLine(
          const Offset(0, -35),
          const Offset(0, -47),
          Paint()
            ..color = secondary
            ..strokeWidth = 2.4,
        );
        final flag = Path()
          ..moveTo(0, -47)
          ..lineTo(13, -43)
          ..lineTo(0, -39)
          ..close();
        canvas.drawPath(flag, Paint()..color = secondary);
        for (int i = 0; i < 6; i++) {
          canvas.drawCircle(
            Offset(-36.0 + i * 14.4, -22),
            5.2,
            Paint()..color = i.isEven ? secondary : Colors.white,
          );
        }
        break;

      case 3: // Ice Cream double scoop topper!
        canvas.drawCircle(const Offset(-11, -26), 14, Paint()..color = const Color(0xFF9DF2D6));
        canvas.drawCircle(const Offset(-11, -26), 14, outline);
        canvas.drawCircle(const Offset(11, -26), 14, Paint()..color = primary);
        canvas.drawCircle(const Offset(11, -26), 14, outline);
        canvas.drawCircle(const Offset(0, -34), 12, Paint()..color = const Color(0xFFFFF6DC));
        canvas.drawCircle(const Offset(0, -34), 12, outline);
        // Cute cherry on top.
        canvas.drawCircle(const Offset(0, -46), 4.6, Paint()..color = const Color(0xFFFF3860));
        break;

      case 4: // Dino Nest speckled eggs & leafy rim!
        for (final ex in const <double>[-24, 0, 24]) {
          canvas.drawOval(
            Rect.fromCenter(center: Offset(ex, -26), width: 14, height: 18),
            Paint()..color = accent,
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset(ex, -26), width: 14, height: 18),
            outline,
          );
          canvas.drawCircle(Offset(ex - 2.5, -28), 2.0, Paint()..color = primary);
          canvas.drawCircle(Offset(ex + 2.8, -24), 1.6, Paint()..color = secondary);
        }
        for (int i = 0; i < 7; i++) {
          canvas.drawCircle(
            Offset(-38.0 + i * 12.6, -21),
            6.5,
            Paint()..color = i.isEven ? const Color(0xFF42C462) : primary,
          );
        }
        break;

      case 5: // Rainbow Caboose cupola cabin on top!
        final cupola = RRect.fromRectAndRadius(
          const Rect.fromLTWH(-20, -38, 40, 18),
          const Radius.circular(5),
        );
        canvas.drawRRect(cupola, Paint()..color = primary);
        canvas.drawRRect(cupola, outline);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-24, -42, 48, 6),
            const Radius.circular(3),
          ),
          Paint()..color = accent,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-12, -33, 24, 9),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFF9EEFFF),
        );
        break;

      case 6: // Fish Tank brass rim cap
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-44, -27, 88, 7),
            const Radius.circular(3.5),
          ),
          Paint()..color = const Color(0xFFFFCA3A),
        );
        break;

      case 7: // Toy Blocks stacked colorful cubes!
        const colors = <Color>[Color(0xFFFFD53B), Color(0xFF56CCF2), Color(0xFFFF595E)];
        for (int i = 0; i < 3; i++) {
          final bx = -30.0 + i * 20.0;
          final rect = Rect.fromLTWH(bx, -36 - (i == 1 ? 6.0 : 0.0), 18, 16);
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(3)),
            Paint()..color = colors[i],
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(3)),
            outline,
          );
        }
        break;

      case 8: // Royal Carriage shining golden crown roof!
        final crown = Path()
          ..moveTo(-22, -22)
          ..lineTo(-26, -40)
          ..lineTo(-11, -30)
          ..lineTo(0, -44)
          ..lineTo(11, -30)
          ..lineTo(26, -40)
          ..lineTo(22, -22)
          ..close();
        canvas.drawPath(crown, Paint()..color = secondary);
        canvas.drawPath(crown, outline);
        for (final pt in const <Offset>[Offset(-26, -40), Offset(0, -44), Offset(26, -40)]) {
          canvas.drawCircle(pt, 3.0, Paint()..color = accent);
        }
        break;

      case 9: // Cupcake Car fluffy frosting swirls & bright cherry!
        for (int i = 0; i < 5; i++) {
          canvas.drawCircle(
            Offset(-30.0 + i * 15.0, -24 + (i == 2 ? -6.0 : (i == 1 || i == 3 ? -3.0 : 0.0))),
            12.5,
            Paint()..color = primary,
          );
        }
        // Colorful sprinkles.
        final sp = Paint()
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(-20, -24), const Offset(-14, -27), sp..color = accent);
        canvas.drawLine(const Offset(12, -27), const Offset(19, -23), sp..color = const Color(0xFFFFE156));
        canvas.drawLine(const Offset(-5, -33), const Offset(2, -31), sp..color = Colors.white);
        // Cherry!
        canvas.drawCircle(const Offset(0, -42), 6.2, Paint()..color = const Color(0xFFFF2F5A));
        canvas.drawCircle(const Offset(-1.8, -44), 1.8, Paint()..color = Colors.white);
        break;
    }
  }

  static void _paintCarriageBodyPattern(
    Canvas canvas,
    int carIndex,
    Color primary,
    Color secondary,
    Color accent,
    double elapsedTime,
  ) {
    switch (carIndex) {
      case 0: // Cozy Coach yellow trim band
        canvas.drawRect(const Rect.fromLTWH(-42, 4, 84, 6), Paint()..color = secondary);
        break;
      case 1: // Safari Zoo bamboo trim & leaf accents
        canvas.drawRect(const Rect.fromLTWH(-42, 6, 84, 12), Paint()..color = secondary);
        break;
      case 2: // Circus Wagon vertical stripes
        for (int i = 0; i < 7; i++) {
          canvas.drawRect(
            Rect.fromLTWH(-42 + i * 12.0, -22, 6.0, 42),
            Paint()..color = Colors.white.withValues(alpha: 0.25),
          );
        }
        break;
      case 3: // Ice Cream wafer cone criss-cross & pink frosting drips!
        final line = Paint()
          ..color = const Color(0xFFD99E64)
          ..strokeWidth = 1.6;
        for (int i = -4; i < 6; i++) {
          canvas.drawLine(Offset(i * 14.0, -22), Offset(i * 14.0 + 34, 18), line);
          canvas.drawLine(Offset(i * 14.0 + 34, -22), Offset(i * 14.0, 18), line);
        }
        canvas.drawRect(const Rect.fromLTWH(-42, -22, 84, 11), Paint()..color = primary);
        for (int i = 0; i < 6; i++) {
          canvas.drawCircle(Offset(-35.0 + i * 14.0, -11), 6.0, Paint()..color = primary);
        }
        break;
      case 4: // Dino Nest woven twigs
        canvas.drawRect(const Rect.fromLTWH(-42, -22, 84, 42), Paint()..color = secondary);
        final twig = Paint()
          ..color = const Color(0xFF734926)
          ..strokeWidth = 2.6;
        for (int y = -14; y <= 14; y += 8) {
          canvas.drawLine(Offset(-42, y.toDouble()), Offset(42, y - 3.0), twig);
        }
        break;
      case 5: // Rainbow Caboose horizontal rainbow stripes
        for (int i = 0; i < 6; i++) {
          canvas.drawRect(
            Rect.fromLTWH(-42, -22 + i * 6.8, 84, 6.8),
            Paint()..color = _rainbowColors[i],
          );
        }
        break;
      case 6: // Fish Tank bright translucent water gradient
        canvas.drawRect(
          const Rect.fromLTWH(-42, -22, 84, 42),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF8BEFFF), Color(0xFF1E9AE0)],
            ).createShader(const Rect.fromLTWH(-42, -22, 84, 42)),
        );
        // Gentle swaying green seaweed.
        final weed = Paint()
          ..color = const Color(0xFF34C769)
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round;
        final sway = math.sin(elapsedTime * 3.0) * 3.0;
        canvas.drawLine(const Offset(-28, 18), Offset(-28 + sway, 4), weed);
        canvas.drawLine(const Offset(28, 18), Offset(28 - sway, 3), weed);
        break;
      case 7: // Toy Blocks playful colored squares
        canvas.drawRect(const Rect.fromLTWH(-42, -22, 42, 42), Paint()..color = primary);
        canvas.drawRect(const Rect.fromLTWH(0, -22, 42, 42), Paint()..color = secondary);
        canvas.drawRect(const Rect.fromLTWH(-42, 8, 84, 10), Paint()..color = accent);
        break;
      case 8: // Royal Carriage heart emblem & gold sash
        canvas.drawRect(const Rect.fromLTWH(-42, 6, 84, 5), Paint()..color = secondary);
        canvas.save();
        canvas.translate(0, 12);
        _drawHeartPath(canvas, 5.5, Paint()..color = accent);
        canvas.restore();
        break;
      case 9: // Cupcake Car fluted baking wrapper ribs
        canvas.drawRect(const Rect.fromLTWH(-42, -22, 84, 42), Paint()..color = secondary);
        for (int i = -4; i <= 4; i++) {
          canvas.drawLine(
            Offset(i * 9.0, -22),
            Offset(i * 8.2, 18),
            Paint()
              ..color = const Color(0xFFD99A60)
              ..strokeWidth = 2.0,
          );
        }
        break;
    }
  }

  static void _paintCarriagePassengers(
    Canvas canvas,
    int carIndex,
    List<AnimalFriend> passengers,
    double elapsedTime,
    Color secondary,
    Color accent,
  ) {
    final slotXs = passengers.length <= 1
        ? const <double>[0.0]
        : passengers.length == 2
            ? const <double>[-18.0, 18.0]
            : const <double>[-24.0, 0.0, 24.0];

    // Always draw cozy carriage windows on closed cars so empty cars look charming.
    final windowRects = const <Rect>[
      Rect.fromLTWH(-31, -15, 24, 18),
      Rect.fromLTWH(7, -15, 24, 18),
    ];
    for (final w in windowRects) {
      final rr = RRect.fromRectAndRadius(w, const Radius.circular(6));
      canvas.drawRRect(rr, Paint()..color = const Color(0xFF1E3254).withValues(alpha: carIndex == 6 ? 0.30 : 0.85));
      canvas.drawRRect(
        rr,
        Paint()
          ..color = carIndex == 8 ? secondary : Colors.white.withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    for (int i = 0; i < passengers.length && i < slotXs.length; i++) {
      final px = slotXs[i];
      final bob = math.sin(elapsedTime * 5.0 + i * 1.9) * 1.6;
      paintAnimalFace(
        canvas,
        Offset(px, -6.5 + bob),
        animal: passengers[i],
        radius: passengers.length >= 3 ? 8.2 : 9.4,
        wavePhase: elapsedTime * 6.0 + i * 1.7,
      );
    }
  }

  // ===========================================================================
  // WHEELS (10 DISTINCT ANIMATED STYLES)
  // ===========================================================================

  static void _paintWheel(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required int wheelsIndex,
    required double angle,
  }) {
    final safeIdx = wheelsIndex.clamp(0, 9);
    final opt = TrainDesignCatalog.optionAt(TrainPartArea.wheels, safeIdx);
    final primary = Color(opt.primaryColorArgb);
    final secondary = Color(opt.secondaryColorArgb);
    final accent = Color(opt.accentColorArgb);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    switch (safeIdx) {
      case 0: // Brass Spokes
        canvas.drawCircle(Offset.zero, radius, Paint()..color = primary);
        canvas.drawCircle(Offset.zero, radius * 0.76, Paint()..color = const Color(0xFF1D2433));
        for (int i = 0; i < 6; i++) {
          final a = i * (math.pi / 3);
          canvas.drawLine(
            Offset.zero,
            Offset(math.cos(a) * radius * 0.78, math.sin(a) * radius * 0.78),
            Paint()
              ..color = secondary
              ..strokeWidth = radius * 0.16
              ..strokeCap = StrokeCap.round,
          );
        }
        canvas.drawCircle(
          Offset.zero,
          radius,
          Paint()
            ..color = accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = radius * 0.14,
        );
        canvas.drawCircle(Offset.zero, radius * 0.28, Paint()..color = secondary);
        break;

      case 1: // Golden Stars
        canvas.drawCircle(Offset.zero, radius, Paint()..color = accent);
        canvas.drawCircle(
          Offset.zero,
          radius * 0.90,
          Paint()
            ..color = primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = radius * 0.18,
        );
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: radius * 0.86,
          innerRadius: radius * 0.42,
          paint: Paint()..color = primary,
        );
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: radius * 0.46,
          innerRadius: radius * 0.22,
          paint: Paint()..color = secondary,
        );
        break;

      case 2: // Rainbow Spin
        for (int i = 0; i < 6; i++) {
          canvas.drawArc(
            Rect.fromCircle(center: Offset.zero, radius: radius),
            i * (math.pi / 3),
            math.pi / 3,
            true,
            Paint()..color = _rainbowColors[i],
          );
        }
        canvas.drawCircle(
          Offset.zero,
          radius,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = radius * 0.14,
        );
        canvas.drawCircle(Offset.zero, radius * 0.26, Paint()..color = Colors.white);
        break;

      case 3: // Peppermint
        canvas.drawCircle(Offset.zero, radius, Paint()..color = secondary);
        for (int i = 0; i < 6; i++) {
          canvas.drawArc(
            Rect.fromCircle(center: Offset.zero, radius: radius * 0.95),
            i * (math.pi / 3),
            math.pi / 6,
            true,
            Paint()..color = primary,
          );
        }
        canvas.drawCircle(
          Offset.zero,
          radius,
          Paint()
            ..color = primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = radius * 0.12,
        );
        canvas.drawCircle(Offset.zero, radius * 0.22, Paint()..color = accent);
        break;

      case 4: // Daisy Flowers
        canvas.drawCircle(Offset.zero, radius * 0.94, Paint()..color = accent);
        for (int i = 0; i < 7; i++) {
          final a = i * (math.pi * 2 / 7);
          canvas.drawCircle(
            Offset(math.cos(a) * radius * 0.56, math.sin(a) * radius * 0.56),
            radius * 0.34,
            Paint()..color = primary,
          );
        }
        canvas.drawCircle(Offset.zero, radius * 0.36, Paint()..color = secondary);
        break;

      case 5: // Monster Tires
        // Chunky outer tire lugs.
        final lugPaint = Paint()..color = primary;
        for (int i = 0; i < 10; i++) {
          final a = i * (math.pi * 2 / 10);
          canvas.drawCircle(
            Offset(math.cos(a) * radius * 0.88, math.sin(a) * radius * 0.88),
            radius * 0.20,
            lugPaint,
          );
        }
        canvas.drawCircle(Offset.zero, radius * 0.88, lugPaint);
        canvas.drawCircle(
          Offset.zero,
          radius * 0.60,
          Paint()
            ..color = secondary
            ..style = PaintingStyle.stroke
            ..strokeWidth = radius * 0.16,
        );
        for (int i = 0; i < 4; i++) {
          final a = i * (math.pi / 2);
          canvas.drawLine(
            Offset.zero,
            Offset(math.cos(a) * radius * 0.56, math.sin(a) * radius * 0.56),
            Paint()
              ..color = accent
              ..strokeWidth = radius * 0.18
              ..strokeCap = StrokeCap.round,
          );
        }
        canvas.drawCircle(Offset.zero, radius * 0.22, Paint()..color = secondary);
        break;

      case 6: // Neon Rings
        canvas.drawCircle(Offset.zero, radius, Paint()..color = accent);
        canvas.drawCircle(
          Offset.zero,
          radius * 0.88,
          Paint()
            ..color = primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = radius * 0.20,
        );
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: radius * 0.56),
          0,
          math.pi * 1.15,
          false,
          Paint()
            ..color = secondary
            ..style = PaintingStyle.stroke
            ..strokeWidth = radius * 0.18
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(Offset(radius * 0.56, 0), radius * 0.13, Paint()..color = Colors.white);
        canvas.drawCircle(Offset.zero, radius * 0.20, Paint()..color = primary);
        break;

      case 7: // Soap Bubbles
        canvas.drawCircle(Offset.zero, radius, Paint()..color = primary.withValues(alpha: 0.72));
        canvas.drawCircle(
          Offset.zero,
          radius * 0.92,
          Paint()
            ..color = secondary
            ..style = PaintingStyle.stroke
            ..strokeWidth = radius * 0.14,
        );
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: radius * 0.74),
          0.3,
          1.4,
          false,
          Paint()
            ..color = accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = radius * 0.18
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(Offset(-radius * 0.32, -radius * 0.32), radius * 0.22, Paint()..color = Colors.white);
        break;

      case 8: // Pink Hearts
        canvas.drawCircle(Offset.zero, radius, Paint()..color = secondary);
        canvas.drawCircle(
          Offset.zero,
          radius * 0.92,
          Paint()
            ..color = primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = radius * 0.16,
        );
        for (int i = 0; i < 4; i++) {
          canvas.save();
          canvas.rotate(i * (math.pi / 2));
          canvas.translate(0, -radius * 0.46);
          _drawHeartPath(canvas, radius * 0.32, Paint()..color = primary);
          canvas.restore();
        }
        canvas.drawCircle(Offset.zero, radius * 0.20, Paint()..color = accent);
        break;

      case 9: // Smiley Suns
        for (int i = 0; i < 8; i++) {
          final a = i * (math.pi / 4);
          canvas.drawCircle(
            Offset(math.cos(a) * radius * 0.78, math.sin(a) * radius * 0.78),
            radius * 0.24,
            Paint()..color = secondary,
          );
        }
        canvas.drawCircle(Offset.zero, radius * 0.78, Paint()..color = primary);
        canvas.drawCircle(Offset(-radius * 0.24, -radius * 0.12), radius * 0.11, Paint()..color = accent);
        canvas.drawCircle(Offset(radius * 0.24, -radius * 0.12), radius * 0.11, Paint()..color = accent);
        canvas.drawArc(
          Rect.fromCenter(center: Offset(0, radius * 0.08), width: radius * 0.62, height: radius * 0.44),
          0.15,
          math.pi - 0.3,
          false,
          Paint()
            ..color = accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = radius * 0.12
            ..strokeCap = StrokeCap.round,
        );
        break;
    }

    canvas.restore();
  }

  static void _drawHeartPath(Canvas canvas, double r, Paint paint) {
    final path = Path()
      ..moveTo(0, r * 0.90)
      ..cubicTo(-r * 1.25, r * 0.15, -r * 1.15, -r * 0.95, 0, -r * 0.32)
      ..cubicTo(r * 1.15, -r * 0.95, r * 1.25, r * 0.15, 0, r * 0.90)
      ..close();
    canvas.drawPath(path, paint);
  }
}
