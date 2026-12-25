import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/audio/sound_manager.dart';
import '../../core/game_registry.dart';
import '../../core/storage/progress_store.dart';
import '../../core/widgets/top_bar_controls.dart';
import '../../games/rocket_adventure/models/planet_world.dart';
import 'game_card_widget.dart';

/// Playful storybook launcher screen for Tiny Worlds.
///
/// Features animated hero cards for all playable mini-games, a live progress
/// badge across worlds, and charming "Soon!" teaser tiles that playfully
/// wiggle when tapped.
class GameHubScreen extends StatefulWidget {
  const GameHubScreen({
    super.key,
    required this.soundManager,
    this.progress,
  });

  final SoundManager soundManager;

  /// Optional injectable persistent progress store (defaults to in-memory).
  final TinyWorldsProgress? progress;

  @override
  State<GameHubScreen> createState() => _GameHubScreenState();
}

class _GameHubScreenState extends State<GameHubScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bgController;
  late final TinyWorldsProgress _progress;
  late final bool _ownsProgress;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    if (widget.progress != null) {
      _progress = widget.progress!;
      _ownsProgress = false;
    } else {
      _progress = TinyWorldsProgress.inMemory();
      _ownsProgress = true;
    }
  }

  @override
  void dispose() {
    _bgController.dispose();
    if (_ownsProgress) {
      _progress.dispose();
    }
    super.dispose();
  }

  void _openGame(MiniGameDefinition def) {
    if (!def.isPlayable) {
      widget.soundManager.play(SoundEffect.countdownBeep);
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1E3A8A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          duration: const Duration(milliseconds: 1400),
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFFD54F)),
              const SizedBox(width: 8),
              Text(
                '${def.title} is coming soon!',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
      return;
    }

    widget.soundManager.play(SoundEffect.starChime);
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 360),
        pageBuilder: (context, animation, secondaryAnimation) => FadeTransition(
          opacity: animation,
          child: def.builder(context, widget.soundManager, _progress),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final games = GameRegistry.games;
    final playableGames = games.where((g) => g.isPlayable).toList();
    final teaserGames = games.where((g) => !g.isPlayable).toList();

    return Scaffold(
      body: Stack(
        children: [
          // Animated starry-sky-to-meadow storybook backdrop.
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgController,
              builder: (context, _) => CustomPaint(
                painter: _HubBackdropPainter(t: _bgController.value),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          const SizedBox(height: 54),
                          // Playful app title emblem.
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0E1D44)
                                  .withValues(alpha: 0.34),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.45),
                                width: 2,
                              ),
                            ),
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    color: Color(0xFFFFDE59),
                                    size: 28,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Tiny Worlds',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.4,
                                      shadows: [
                                        Shadow(
                                          color: Color(0x990D1B42),
                                          blurRadius: 8,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Cross-game live progress pill (Stars | Trophies | Worlds).
                          ListenableBuilder(
                            listenable: _progress,
                            builder: (context, _) => Container(
                              key: const ValueKey('hub-progress-badge'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0E1D44)
                                    .withValues(alpha: 0.48),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: const Color(0xFFFFDE59)
                                      .withValues(alpha: 0.72),
                                  width: 2,
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      color: Color(0xFFFFDE59),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${_progress.totalStars}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    Container(
                                      width: 1.5,
                                      height: 14,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      color:
                                          Colors.white.withValues(alpha: 0.32),
                                    ),
                                    const Icon(
                                      Icons.emoji_events_rounded,
                                      color: Color(0xFFFFB74D),
                                      size: 19,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${_progress.totalMissionsCompleted}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    Container(
                                      width: 1.5,
                                      height: 14,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      color:
                                          Colors.white.withValues(alpha: 0.32),
                                    ),
                                    const Icon(
                                      Icons.public_rounded,
                                      color: Color(0xFF7CE8FF),
                                      size: 19,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${_progress.visitedPlanets.length}/${PlanetId.values.length}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          // Playable game hero cards stacked cleanly!
                          for (int i = 0; i < playableGames.length; i++) ...[
                            if (i > 0) const SizedBox(height: 12),
                            GameCardWidget(
                              definition: playableGames[i],
                              isHero: true,
                              onTap: () => _openGame(playableGames[i]),
                            ),
                          ],
                        ],
                      ),
                      // Coming soon mini-games section.
                      Padding(
                        padding: const EdgeInsets.only(top: 18, bottom: 18),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (teaserGames.isNotEmpty) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.explore_rounded,
                                    color: Colors.white.withValues(alpha: 0.85),
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'More Worlds Coming Soon',
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.9),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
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
                              const SizedBox(height: 10),
                              ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 420),
                                child: Row(
                                  children: [
                                    for (int i = 0;
                                        i < teaserGames.length;
                                        i++) ...[
                                      if (i > 0) const SizedBox(width: 10),
                                      Expanded(
                                        child: GameCardWidget(
                                          definition: teaserGames[i],
                                          onTap: () =>
                                              _openGame(teaserGames[i]),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Top-right sound mute toggle.
          TopBarControls(soundManager: widget.soundManager),
        ],
      ),
    );
  }
}

class _HubBackdropPainter extends CustomPainter {
  _HubBackdropPainter({required this.t});

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF13245B),
          Color(0xFF2855A8),
          Color(0xFF6ABBF7),
          Color(0xFFA8E2FF),
        ],
        stops: [0.0, 0.34, 0.72, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // Twinkling stars in upper sky.
    final starPaint = Paint();
    for (int i = 0; i < 24; i++) {
      final x = ((i * 73 + 29) % 100) / 100.0 * size.width;
      final y = ((i * 41 + 13) % 42) / 100.0 * size.height;
      final twinkle = 0.45 + 0.55 * math.sin(t * math.pi * 2 + i * 1.1);
      starPaint.color = const Color(0xFFFFF7CC).withValues(alpha: twinkle);
      canvas.drawCircle(Offset(x, y), 1.8 + (i % 3) * 1.1, starPaint);
    }

    // Soft drifting clouds.
    _drawCloud(
      canvas,
      Offset(((size.width + 180) * ((t * 0.65 + 0.15) % 1.0)) - 90, size.height * 0.66),
      1.05,
    );
    _drawCloud(
      canvas,
      Offset(((size.width + 180) * ((t * 0.48 + 0.65) % 1.0)) - 90, size.height * 0.54),
      0.8,
    );

    // Rolling storybook meadow hills at bottom.
    final farHill = Path()
      ..moveTo(0, size.height * 0.88)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.80,
        size.width * 0.60,
        size.height * 0.86,
      )
      ..quadraticBezierTo(
        size.width * 0.84,
        size.height * 0.90,
        size.width,
        size.height * 0.83,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(farHill, Paint()..color = const Color(0xFF69CE70));

    final nearHill = Path()
      ..moveTo(0, size.height * 0.92)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.87,
        size.width * 0.72,
        size.height * 0.93,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.95,
        size.width,
        size.height * 0.90,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(nearHill, Paint()..color = const Color(0xFF4BB858));
  }

  void _drawCloud(Canvas canvas, Offset center, double scale) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.72);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.drawCircle(const Offset(-28, 6), 20, p);
    canvas.drawCircle(const Offset(0, -6), 26, p);
    canvas.drawCircle(const Offset(30, 5), 21, p);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-46, 2, 94, 24),
        const Radius.circular(14),
      ),
      p,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HubBackdropPainter oldDelegate) =>
      oldDelegate.t != t;
}
