import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/game_registry.dart';

/// Illustrated animated card for a mini-game on the Tiny Worlds hub.
class GameCardWidget extends StatefulWidget {
  const GameCardWidget({
    super.key,
    required this.definition,
    required this.onTap,
    this.isHero = false,
  });

  final MiniGameDefinition definition;
  final VoidCallback onTap;
  final bool isHero;

  @override
  State<GameCardWidget> createState() => _GameCardWidgetState();
}

class _GameCardWidgetState extends State<GameCardWidget>
    with TickerProviderStateMixin {
  late final AnimationController _idleController;
  late final AnimationController _wiggleController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _wiggleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
  }

  @override
  void dispose() {
    _idleController.dispose();
    _wiggleController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!widget.definition.isPlayable) {
      _wiggleController.forward(from: 0);
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final def = widget.definition;

    return AnimatedBuilder(
      animation: Listenable.merge([_idleController, _wiggleController]),
      builder: (context, _) {
        final bob = math.sin(_idleController.value * math.pi) *
            (widget.isHero ? 6.0 : 2.0);
        final wiggle = def.isPlayable
            ? 0.0
            : math.sin(_wiggleController.value * math.pi * 4) *
                0.09 *
                (1.0 - _wiggleController.value);
        final scale = _pressed
            ? 0.95
            : (widget.isHero ? 1.0 + _idleController.value * 0.015 : 1.0);

        return Transform.rotate(
          angle: wiggle,
          child: Transform.scale(
            scale: scale,
            child: GestureDetector(
              onTapDown: (_) => setState(() => _pressed = true),
              onTapUp: (_) {
                setState(() => _pressed = false);
                _handleTap();
              },
              onTapCancel: () => setState(() => _pressed = false),
              child: widget.isHero
                  ? _buildHeroCard(def, bob)
                  : _buildTeaserCard(def),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeroCard(MiniGameDefinition def, double bob) {
    final isTrain = def.iconKind == MiniGameIconKind.chooTrain;
    final isBoat = def.iconKind == MiniGameIconKind.oceanSub;
    final isPlane = def.iconKind == MiniGameIconKind.skyPlane;
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 420),
      height: 144,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isTrain
              ? const [
                  Color(0xFF269DF0),
                  Color(0xFF5FC6FF),
                  Color(0xFFA7E8FF),
                ]
              : isBoat
                  ? const [
                      Color(0xFF1F93EB),
                      Color(0xFF47C5F5),
                      Color(0xFF9DEEFF),
                    ]
                  : isPlane
                      ? const [
                          Color(0xFF2485E8),
                          Color(0xFF66C7FF),
                          Color(0xFFC5F2FF),
                        ]
                      : [
                          def.secondaryColor,
                          const Color(0xFF284DA8),
                          const Color(0xFF3E8BE6),
                        ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.78),
          width: 3.5,
        ),
        boxShadow: [
          BoxShadow(
            color: (isTrain
                    ? const Color(0xFF69F0AE)
                    : isBoat
                        ? const Color(0xFF40E0FF)
                        : isPlane
                            ? const Color(0xFFFFDE59)
                            : const Color(0xFFFFB74D))
                .withValues(alpha: 0.30),
            blurRadius: 16,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Illustrated mini animated preview canvas.
            Positioned.fill(
              child: CustomPaint(
                painter: isTrain
                    ? _HeroTrainCardPainter(
                        phase: _idleController.value,
                        bob: bob,
                      )
                    : isBoat
                        ? _HeroBoatCardPainter(
                            phase: _idleController.value,
                            bob: bob,
                          )
                        : isPlane
                            ? _HeroPlaneCardPainter(
                                phase: _idleController.value,
                                bob: bob,
                              )
                            : _HeroRocketCardPainter(
                                phase: _idleController.value,
                                bob: bob,
                              ),
              ),
            ),
            // Subtle bottom gradient scrim so titles read crisply on all cards.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 92,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        const Color(0xFF0A1432).withValues(alpha: 0.68),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Top-left cute badge.
            Positioned(
              left: 16,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFC93C),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: Color(0xFF8C4A00),
                      size: 16,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'PLAY',
                      style: TextStyle(
                        color: Color(0xFF6B3400),
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.9,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom title ribbon + huge playful circular Play button.
            Positioned(
              left: 16,
              right: 16,
              bottom: 12,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            def.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              height: 1.05,
                              fontWeight: FontWeight.w900,
                              shadows: [
                                Shadow(
                                  color: Color(0xB3071026),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          def.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.95),
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            shadows: const [
                              Shadow(
                                color: Color(0x99071026),
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFF886A), Color(0xFFFF5242)],
                      ),
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.28),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeaserCard(MiniGameDefinition def) {
    return Opacity(
      opacity: 0.90,
      child: Container(
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              def.accentColor.withValues(alpha: 0.72),
              def.secondaryColor.withValues(alpha: 0.88),
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.52),
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                _iconForKind(def.iconKind),
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      def.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(
                    'Coming Soon!',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(99),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_clock_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'SOON',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForKind(MiniGameIconKind kind) {
    switch (kind) {
      case MiniGameIconKind.rocket:
        return Icons.rocket_launch_rounded;
      case MiniGameIconKind.oceanSub:
        return Icons.directions_boat_rounded;
      case MiniGameIconKind.dinoDig:
        return Icons.pets_rounded;
      case MiniGameIconKind.chooTrain:
        return Icons.train_rounded;
      case MiniGameIconKind.skyPlane:
        return Icons.flight_rounded;
    }
  }
}

class _HeroRocketCardPainter extends CustomPainter {
  _HeroRocketCardPainter({required this.phase, required this.bob});

  final double phase;
  final double bob;

  @override
  void paint(Canvas canvas, Size size) {
    // Twinkling stars.
    final starPaint = Paint()..color = const Color(0xFFFFF8D6);
    const starSpots = <Offset>[
      Offset(0.14, 0.28),
      Offset(0.28, 0.16),
      Offset(0.42, 0.34),
      Offset(0.76, 0.15),
      Offset(0.86, 0.30),
      Offset(0.68, 0.44),
      Offset(0.20, 0.52),
      Offset(0.90, 0.50),
    ];
    for (int i = 0; i < starSpots.length; i++) {
      final p = Offset(starSpots[i].dx * size.width, starSpots[i].dy * size.height);
      final twinkle = 0.55 + 0.45 * math.sin(phase * math.pi * 2 + i * 1.4);
      starPaint.color = Colors.white.withValues(alpha: twinkle);
      canvas.drawCircle(p, 2.5 + (i % 3) * 1.4, starPaint);
    }

    // Little ringed planet top-right.
    final saturnCenter = Offset(size.width * 0.80, size.height * 0.27);
    canvas.save();
    canvas.translate(saturnCenter.dx, saturnCenter.dy);
    canvas.rotate(-0.32);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 64, height: 18),
      Paint()
        ..color = const Color(0xFFFFD885).withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    canvas.restore();
    canvas.drawCircle(
      saturnCenter,
      19,
      Paint()..color = const Color(0xFFFFB469),
    );
    canvas.drawCircle(
      saturnCenter.translate(-6, -5),
      6,
      Paint()..color = Colors.white.withValues(alpha: 0.28),
    );

    // Curved glowing Earth at bottom.
    final earthCenter = Offset(size.width * 0.5, size.height * 1.85);
    final earthRadius = size.width * 0.82;
    canvas.drawCircle(
      earthCenter,
      earthRadius + 14,
      Paint()
        ..color = const Color(0xFF66DCFF).withValues(alpha: 0.42)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawCircle(
      earthCenter,
      earthRadius,
      Paint()..color = const Color(0xFF2FA4F2),
    );
    // Cute green continents.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.30, size.height * 0.90),
        width: 110,
        height: 44,
      ),
      Paint()..color = const Color(0xFF53CE76),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.72, size.height * 0.94),
        width: 120,
        height: 50,
      ),
      Paint()..color = const Color(0xFF47BC6B),
    );

    // Bobbing storybook rocket.
    canvas.save();
    canvas.translate(size.width * 0.56, size.height * 0.39 - bob * 0.6);
    canvas.rotate(0.45);
    canvas.scale(0.84);
    _drawMiniRocket(canvas, phase);
    canvas.restore();
  }

  void _drawMiniRocket(Canvas canvas, double phase) {
    final flameLen = 38.0 + math.sin(phase * math.pi * 6) * 8.0;
    final outerFlame = Path()
      ..moveTo(-16, 40)
      ..lineTo(16, 40)
      ..lineTo(0, 40 + flameLen)
      ..close();
    canvas.drawPath(outerFlame, Paint()..color = const Color(0xFFFF7A2F));

    final innerFlame = Path()
      ..moveTo(-9, 40)
      ..lineTo(9, 40)
      ..lineTo(0, 40 + flameLen * 0.65)
      ..close();
    canvas.drawPath(innerFlame, Paint()..color = const Color(0xFFFFDC4A));

    // Fins.
    final finPaint = Paint()..color = const Color(0xFFFF594E);
    canvas.drawPath(
      Path()
        ..moveTo(-22, 16)
        ..lineTo(-46, 48)
        ..lineTo(-16, 40)
        ..close(),
      finPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(22, 16)
        ..lineTo(46, 48)
        ..lineTo(16, 40)
        ..close(),
      finPaint,
    );

    // Body.
    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-28, -50, 56, 92),
      const Radius.circular(28),
    );
    canvas.save();
    canvas.clipRRect(bodyRect);
    canvas.drawRect(
      const Rect.fromLTWH(-32, -55, 64, 100),
      Paint()..color = const Color(0xFFFFFAF0),
    );
    // Coral nose.
    canvas.drawRect(
      const Rect.fromLTWH(-32, -56, 64, 34),
      Paint()..color = const Color(0xFFFF594E),
    );
    // Yellow stripe.
    canvas.drawRect(
      const Rect.fromLTWH(-32, 22, 64, 10),
      Paint()..color = const Color(0xFFFFD63B),
    );
    canvas.restore();

    // Porthole with cute smiling face.
    canvas.drawCircle(
      const Offset(0, -4),
      18,
      Paint()..color = const Color(0xFF3976E0),
    );
    canvas.drawCircle(
      const Offset(0, -4),
      14,
      Paint()..color = const Color(0xFF8BE2FF),
    );
    canvas.drawCircle(
      const Offset(0, -2),
      8,
      Paint()..color = const Color(0xFFFFD8B5),
    );
    final eyePaint = Paint()..color = const Color(0xFF283044);
    canvas.drawCircle(const Offset(-3, -3.5), 1.6, eyePaint);
    canvas.drawCircle(const Offset(3, -3.5), 1.6, eyePaint);
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, -1), width: 7, height: 5),
      0.1,
      math.pi - 0.2,
      false,
      Paint()
        ..color = const Color(0xFF283044)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroRocketCardPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.bob != bob;
}

class _HeroTrainCardPainter extends CustomPainter {
  _HeroTrainCardPainter({required this.phase, required this.bob});

  final double phase;
  final double bob;

  @override
  void paint(Canvas canvas, Size size) {
    // Smiling golden sun upper-right.
    final sunC = Offset(size.width * 0.84, size.height * 0.24);
    canvas.drawCircle(
      sunC,
      28,
      Paint()
        ..color = const Color(0xFFFFF08A).withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawCircle(sunC, 20, Paint()..color = const Color(0xFFFFD54F));

    // Rolling sunny green hills.
    final farHill = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.28, size.height * 0.50, size.width * 0.58, size.height * 0.70)
      ..quadraticBezierTo(size.width * 0.82, size.height * 0.52, size.width, size.height * 0.66)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(farHill, Paint()..color = const Color(0xFF63D06E));

    final nearHill = Path()
      ..moveTo(0, size.height * 0.76)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.68, size.width, size.height * 0.74)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(nearHill, Paint()..color = const Color(0xFF3EAB51));

    // Railroad tracks & sleepers lifted above bottom title scrim.
    final railY = size.height * 0.50;
    canvas.drawRect(
      Rect.fromLTWH(0, railY, size.width, 7),
      Paint()..color = const Color(0xFF7D5A3B),
    );
    canvas.drawLine(
      Offset(0, railY),
      Offset(size.width, railY),
      Paint()
        ..color = const Color(0xFFDDE5F0)
        ..strokeWidth = 2.6,
    );

    // Mini animated chugging steam train facing right.
    final chugY = railY - 20 - bob * 0.3;
    final tx = size.width * 0.56;
    canvas.save();
    canvas.translate(tx, chugY);
    canvas.scale(0.84);

    // Rising fluffy puff clouds.
    for (int i = 0; i < 4; i++) {
      final p = ((phase + i * 0.25) % 1.0);
      final px = 42 - p * 90;
      final py = -42 - p * 30;
      canvas.drawCircle(
        Offset(px, py),
        8 + p * 12,
        Paint()..color = Colors.white.withValues(alpha: (1.0 - p) * 0.85),
      );
    }

    // Blue trailing passenger car.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-108, -14, 72, 34),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFF2FA4F2),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-112, -20, 80, 9),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFFFD54F),
    );
    // Cute bear head peeking from car window!
    canvas.drawCircle(const Offset(-72, -1), 11, Paint()..color = const Color(0xFFB5E8FF));
    canvas.drawCircle(const Offset(-72, 1), 7.5, Paint()..color = const Color(0xFF9C6644));
    canvas.drawCircle(const Offset(-78, -5), 3, Paint()..color = const Color(0xFF9C6644));
    canvas.drawCircle(const Offset(-66, -5), 3, Paint()..color = const Color(0xFF9C6644));
    canvas.drawCircle(const Offset(-74.5, 0), 1.4, Paint()..color = const Color(0xFF282828));
    canvas.drawCircle(const Offset(-69.5, 0), 1.4, Paint()..color = const Color(0xFF282828));

    // Coupler.
    canvas.drawRect(const Rect.fromLTWH(-38, 6, 18, 6), Paint()..color = const Color(0xFF2F3E5C));

    // Classic coral-red engine.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-22, -24, 34, 44),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFE6483B),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-27, -30, 44, 10),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFFFCA3A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(8, -10, 56, 30),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFFE6483B),
    );
    // Cab window.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-15, -18, 20, 16),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFB5ECFF),
    );
    // Smokestack.
    canvas.drawRect(const Rect.fromLTWH(38, -32, 14, 24), Paint()..color = const Color(0xFF2F3E5C));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(34, -36, 22, 8),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFFCA3A),
    );
    // Spinning wheels.
    for (final wx in [-90.0, -54.0, -6.0, 24.0, 50.0]) {
      final r = wx > 10 ? 11.0 : 9.0;
      canvas.drawCircle(Offset(wx, 20), r, Paint()..color = const Color(0xFF2F3E5C));
      canvas.drawCircle(Offset(wx, 20), r * 0.45, Paint()..color = const Color(0xFFFFCA3A));
      final ang = phase * math.pi * 4;
      canvas.drawCircle(
        Offset(wx + math.cos(ang) * r * 0.55, 20 + math.sin(ang) * r * 0.55),
        2.0,
        Paint()..color = Colors.white,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HeroTrainCardPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.bob != bob;
}

class _HeroBoatCardPainter extends CustomPainter {
  _HeroBoatCardPainter({required this.phase, required this.bob});

  final double phase;
  final double bob;

  @override
  void paint(Canvas canvas, Size size) {
    // Smiling golden sun upper-right.
    final sunC = Offset(size.width * 0.84, size.height * 0.25);
    canvas.drawCircle(
      sunC,
      28,
      Paint()
        ..color = const Color(0xFFFFF08A).withValues(alpha: 0.48)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawCircle(sunC, 19, Paint()..color = const Color(0xFFFFD54F));

    // Tiny gliding seagulls.
    final gullPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 2; i++) {
      final gx = size.width * (0.28 + i * 0.14) + math.sin(phase * math.pi * 2 + i) * 10;
      final gy = size.height * (0.22 + i * 0.08);
      final flap = math.sin(phase * math.pi * 4 + i * 1.4) * 3.5;
      final p = Path()
        ..moveTo(gx - 9, gy - flap)
        ..quadraticBezierTo(gx - 4, gy - 6, gx, gy)
        ..quadraticBezierTo(gx + 4, gy - 6, gx + 9, gy - flap);
      canvas.drawPath(p, gullPaint);
    }

    // Back ocean wave band.
    final waterY = size.height * 0.54;
    final backWave = Path()..moveTo(0, waterY);
    for (double x = 0; x <= size.width; x += 12) {
      final wy = waterY - 4 + math.sin(x * 0.035 + phase * math.pi * 2) * 4.5;
      backWave.lineTo(x, wy);
    }
    backWave
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backWave, Paint()..color = const Color(0xFF1BB3D6));

    // Bobbing tugboat with striped sail & smiling bear!
    final bx = size.width * 0.58;
    final by = waterY - 12 - bob * 0.55;
    final rock = math.sin(phase * math.pi * 2) * 0.07;

    // Splash wake orbs behind stern.
    for (int i = 0; i < 3; i++) {
      final p = (phase + i * 0.33) % 1.0;
      final wx = bx - 52 - p * 54;
      final wy = waterY + 2 - math.sin(p * math.pi) * 8;
      canvas.drawCircle(
        Offset(wx, wy),
        5 + p * 7,
        Paint()..color = Colors.white.withValues(alpha: (1.0 - p) * 0.8),
      );
    }

    canvas.save();
    canvas.translate(bx, by);
    canvas.rotate(rock);
    canvas.scale(0.82);

    // Mast & billowing red/white striped sail.
    canvas.drawRect(
      const Rect.fromLTWH(-4, -68, 7, 66),
      Paint()..color = const Color(0xFF6E472B),
    );
    final sail = Path()
      ..moveTo(2, -64)
      ..quadraticBezierTo(44, -44, 34, -14)
      ..lineTo(2, -14)
      ..close();
    canvas.save();
    canvas.clipPath(sail);
    canvas.drawRect(const Rect.fromLTWH(0, -68, 50, 58), Paint()..color = Colors.white);
    for (double sy = -58; sy < -10; sy += 16) {
      canvas.drawRect(
        Rect.fromLTWH(0, sy, 50, 8),
        Paint()..color = const Color(0xFFFF594E),
      );
    }
    canvas.restore();
    // Sail flag pennant.
    canvas.drawPath(
      Path()
        ..moveTo(-2, -70)
        ..lineTo(-22, -64)
        ..lineTo(-2, -58)
        ..close(),
      Paint()..color = const Color(0xFFFFD54F),
    );

    // Cute waving sailor bear head peeking on deck.
    canvas.drawCircle(const Offset(-20, -14), 10, Paint()..color = const Color(0xFF9C6644));
    canvas.drawCircle(const Offset(-28, -21), 3.6, Paint()..color = const Color(0xFF9C6644));
    canvas.drawCircle(const Offset(-12, -21), 3.6, Paint()..color = const Color(0xFF9C6644));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-27, -27, 14, 7),
        const Radius.circular(3),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(const Offset(-23, -15), 1.5, Paint()..color = const Color(0xFF282828));
    canvas.drawCircle(const Offset(-17, -15), 1.5, Paint()..color = const Color(0xFF282828));

    // Rounded coral-red & cream boat hull.
    final hull = Path()
      ..moveTo(-58, -6)
      ..lineTo(62, -6)
      ..quadraticBezierTo(54, 24, 32, 26)
      ..lineTo(-42, 26)
      ..quadraticBezierTo(-56, 22, -58, -6)
      ..close();
    canvas.drawPath(hull, Paint()..color = const Color(0xFFE6483B));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-56, -8, 116, 10),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFFFF5E1),
    );
    // Brass portholes.
    for (final px in [-28.0, 0.0, 28.0]) {
      canvas.drawCircle(Offset(px, 11), 6, Paint()..color = const Color(0xFFFFD54F));
      canvas.drawCircle(Offset(px, 11), 3.8, Paint()..color = const Color(0xFF8BE2FF));
    }

    canvas.restore();

    // Front sparkling ocean wave band + white foam highlight.
    final frontWave = Path()..moveTo(0, waterY + 6);
    final foamPath = Path();
    for (double x = 0; x <= size.width; x += 10) {
      final wy = waterY + 6 + math.sin(x * 0.042 - phase * math.pi * 2) * 5.0;
      frontWave.lineTo(x, wy);
      if (x == 0) {
        foamPath.moveTo(x, wy);
      } else {
        foamPath.lineTo(x, wy);
      }
    }
    frontWave
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontWave, Paint()..color = const Color(0xFF0A7FB3));
    canvas.drawPath(
      foamPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.78)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    // Tiny cute swimming orange fish underwater preview right side.
    final fx = size.width * 0.78 - phase * 26;
    final fy = size.height * 0.77;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(fx, fy), width: 18, height: 11),
      Paint()..color = const Color(0xFFFF9240),
    );
    canvas.drawPath(
      Path()
        ..moveTo(fx + 8, fy)
        ..lineTo(fx + 15, fy - 5)
        ..lineTo(fx + 15, fy + 5)
        ..close(),
      Paint()..color = const Color(0xFFFF9240),
    );
  }

  @override
  bool shouldRepaint(covariant _HeroBoatCardPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.bob != bob;
}

class _HeroPlaneCardPainter extends CustomPainter {
  _HeroPlaneCardPainter({required this.phase, required this.bob});

  final double phase;
  final double bob;

  @override
  void paint(Canvas canvas, Size size) {
    // Warm smiling sun in the upper-right sky.
    final sunCenter = Offset(size.width * 0.87, size.height * 0.24);
    canvas.drawCircle(
      sunCenter,
      28 + math.sin(phase * math.pi * 2) * 2.5,
      Paint()..color = const Color(0xFFFFF59D).withValues(alpha: 0.26),
    );
    canvas.drawCircle(
      sunCenter,
      18,
      Paint()..color = const Color(0xFFFFE066),
    );
    // Tiny cute sun smile & eyes.
    final facePaint = Paint()..color = const Color(0xFF9B5A00);
    canvas.drawCircle(sunCenter + const Offset(-5, -3), 1.8, facePaint);
    canvas.drawCircle(sunCenter + const Offset(5, -3), 1.8, facePaint);
    canvas.drawArc(
      Rect.fromCenter(center: sunCenter + const Offset(0, 1), width: 10, height: 7),
      0.2,
      math.pi - 0.4,
      false,
      Paint()
        ..color = const Color(0xFF9B5A00)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );

    // Drifting puffy clouds in background.
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.82);
    final drift = phase * size.width;
    for (int i = 0; i < 3; i++) {
      final rawX = ((size.width * (0.2 + i * 0.36) - drift * (0.45 + i * 0.12)) %
              (size.width + 90)) -
          45;
      final cy = size.height * (0.24 + (i % 2) * 0.50);
      canvas.drawCircle(Offset(rawX - 14, cy + 4), 11, cloudPaint);
      canvas.drawCircle(Offset(rawX, cy), 15, cloudPaint);
      canvas.drawCircle(Offset(rawX + 15, cy + 4), 11, cloudPaint);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(rawX - 24, cy + 2, 48, 12),
          const Radius.circular(6),
        ),
        cloudPaint,
      );
    }

    // Glowing golden airshow hoop ahead on the right.
    final hoopCenter = Offset(size.width * 0.78, size.height * 0.56);
    final hoopPulse = 1.0 + math.sin(phase * math.pi * 2) * 0.05;
    canvas.save();
    canvas.translate(hoopCenter.dx, hoopCenter.dy);
    canvas.scale(hoopPulse);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 22, height: 56),
      Paint()
        ..color = const Color(0xFFFFE066).withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 20, height: 54),
      Paint()
        ..color = const Color(0xFFFFC107)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 16, height: 48),
      Paint()
        ..color = const Color(0xFFFFF8C5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.restore();

    // Plane center with playful bobbing motion.
    final px = size.width * 0.56;
    final py = size.height * 0.54 + bob * 4.5;

    // Rainbow ribbon contrail flowing behind the biplane.
    const ribbonColors = <Color>[
      Color(0xFFFF5E7E),
      Color(0xFFFFC93C),
      Color(0xFF4BE296),
      Color(0xFF56CCF2),
    ];
    for (int i = 0; i < ribbonColors.length; i++) {
      final yOffset = (i - 1.5) * 3.8;
      final path = Path();
      for (int s = 0; s <= 12; s++) {
        final t = s / 12.0;
        final rx = px - 32 - t * 115;
        final ry = py +
            yOffset +
            math.sin(t * 5.0 + phase * math.pi * 2 + i * 0.3) * 5.0;
        if (s == 0) {
          path.moveTo(rx, ry);
        } else {
          path.lineTo(rx, ry);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = ribbonColors[i].withValues(alpha: 0.78)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.6
          ..strokeCap = StrokeCap.round,
      );
    }

    // Animated red-and-cream storybook biplane.
    canvas.save();
    canvas.translate(px, py);
    canvas.rotate(math.sin(phase * math.pi * 2) * 0.055);

    // Landing gear wheels.
    final strutPaint = Paint()
      ..color = const Color(0xFF5A3B2E)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(4, 10), const Offset(10, 22), strutPaint);
    canvas.drawLine(const Offset(-4, 10), const Offset(10, 22), strutPaint);
    canvas.drawCircle(const Offset(10, 24), 5.5, Paint()..color = const Color(0xFF2B2D42));
    canvas.drawCircle(const Offset(10, 24), 2.3, Paint()..color = const Color(0xFFFFE066));

    // Tail fin + stabilizer.
    final tailFin = Path()
      ..moveTo(-36, 0)
      ..lineTo(-46, -18)
      ..quadraticBezierTo(-34, -20, -26, -4)
      ..close();
    canvas.drawPath(tailFin, Paint()..color = const Color(0xFFE63946));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-46, -4, 18, 6),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFFF5E1),
    );

    // Cute bear pilot in the open cockpit.
    canvas.drawCircle(const Offset(-7, -14), 3.6, Paint()..color = const Color(0xFF9C5E35));
    canvas.drawCircle(const Offset(3, -14), 3.6, Paint()..color = const Color(0xFF9C5E35));
    canvas.drawCircle(const Offset(-2, -10), 7.5, Paint()..color = const Color(0xFFBA7341));
    // Aviator goggles.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -13, 12, 5.2),
        const Radius.circular(2.6),
      ),
      Paint()..color = const Color(0xFF7BE8FF),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -13, 12, 5.2),
        const Radius.circular(2.6),
      ),
      Paint()
        ..color = const Color(0xFF4E342E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Rounded fuselage body.
    final fuselage = Path()
      ..moveTo(-38, -2)
      ..quadraticBezierTo(-10, -14, 28, -9)
      ..quadraticBezierTo(38, -6, 38, 2)
      ..quadraticBezierTo(38, 12, 24, 13)
      ..lineTo(-34, 8)
      ..quadraticBezierTo(-42, 4, -38, -2)
      ..close();
    canvas.drawPath(fuselage, Paint()..color = const Color(0xFFE63946));

    // Cream racing stripe along fuselage.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-28, 0, 56, 5),
        const Radius.circular(2.5),
      ),
      Paint()..color = const Color(0xFFFFF5E1),
    );

    // Biplane wing struts + upper & lower wings.
    canvas.drawLine(const Offset(0, -18), const Offset(0, 8), strutPaint);
    canvas.drawLine(const Offset(16, -18), const Offset(16, 8), strutPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-8, -23, 34, 7.5),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFFD166),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-6, 5, 30, 7.5),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFFF5E1),
    );

    // Spinning propeller blur & golden nose spinner.
    final propHeight = 20.0 + math.sin(phase * math.pi * 16).abs() * 14.0;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(41, 2), width: 5.5, height: propHeight),
      Paint()..color = Colors.white.withValues(alpha: 0.72),
    );
    canvas.drawCircle(
      const Offset(39, 2),
      5.5,
      Paint()..color = const Color(0xFFFFD166),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HeroPlaneCardPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.bob != bob;
}

