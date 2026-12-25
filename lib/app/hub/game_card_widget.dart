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
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 420),
      height: 290,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            def.secondaryColor,
            const Color(0xFF284DA8),
            const Color(0xFF3E8BE6),
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.78),
          width: 4,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFB74D).withValues(alpha: 0.35),
            blurRadius: 24,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.32),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          children: [
            // Illustrated mini space + curved Earth + bobbing rocket canvas.
            Positioned.fill(
              child: CustomPaint(
                painter: _HeroRocketCardPainter(
                  phase: _idleController.value,
                  bob: bob,
                ),
              ),
            ),
            // Top-left cute badge.
            Positioned(
              left: 18,
              top: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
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
                      size: 18,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'PLAY',
                      style: TextStyle(
                        color: Color(0xFF6B3400),
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom title ribbon + huge playful circular Play button.
            Positioned(
              left: 18,
              right: 18,
              bottom: 16,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          def.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            height: 1.05,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(
                                color: Color(0x880B1840),
                                blurRadius: 8,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          def.subtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            shadows: const [
                              Shadow(
                                color: Color(0x660B1840),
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
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFF886A), Color(0xFFFF5242)],
                      ),
                      border: Border.all(color: Colors.white, width: 3.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 46,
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
      opacity: 0.86,
      child: Container(
        height: 112,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              def.accentColor.withValues(alpha: 0.65),
              def.secondaryColor.withValues(alpha: 0.8),
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.48),
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_clock_rounded,
                  color: Colors.white70,
                  size: 14,
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _iconForKind(def.iconKind),
                      color: Colors.white.withValues(alpha: 0.92),
                      size: 36,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      def.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      def.subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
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
    canvas.translate(size.width * 0.52, size.height * 0.42 - bob);
    canvas.rotate(0.45);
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
