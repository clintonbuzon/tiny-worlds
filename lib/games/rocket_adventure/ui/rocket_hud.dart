import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/bouncy_button.dart';
import '../engine/rocket_sim_engine.dart';
import '../models/rocket_phase.dart';
import '../models/rocket_state.dart';

/// Toddler-friendly visual HUD overlaid on top of the Rocket Adventure canvas.
///
/// Uses oversized tactile buttons, clear iconography, zero reading required,
/// and celebrates every landing with stars and instant replay.
class RocketHud extends StatelessWidget {
  const RocketHud({
    super.key,
    required this.state,
    required this.onLaunch,
    required this.onBoostTap,
    required this.onBoostHoldStart,
    required this.onBoostHoldEnd,
    required this.onSpin,
    required this.onHorn,
    required this.onReturnHome,
    required this.onParachute,
    required this.onPlayAgain,
  });

  final RocketState state;
  final VoidCallback onLaunch;
  final VoidCallback onBoostTap;
  final VoidCallback onBoostHoldStart;
  final VoidCallback onBoostHoldEnd;
  final VoidCallback onSpin;
  final VoidCallback onHorn;
  final VoidCallback onReturnHome;
  final VoidCallback onParachute;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: false,
      child: Stack(
        children: [
          // Right-edge visual altitude journey bar.
          Positioned(
            right: 12,
            top: 96,
            bottom: 164,
            child: IgnorePointer(
              child: _AltitudeJourneyBar(altitude: state.altitude),
            ),
          ),

          // Giant bouncing countdown number (3, 2, 1).
          if (state.phase == RocketPhase.countdown)
            Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 120),
                    child: _CountdownBadge(
                      value: state.countdownValue,
                      progress: state.countdownTimer % 1.0,
                    ),
                  ),
                ),
              ),
            ),

          // Celebration banner on safe landing.
          if (state.phase == RocketPhase.landed)
            Positioned(
              left: 20,
              right: 58,
              top: 228,
              child: _LandingBanner(starsCollected: state.starsCollected),
            ),

          // Subtle non-text visual hint arrow during space float to return home.
          if (state.phase == RocketPhase.spaceFloat &&
              state.spaceTotalTime >= 1.6)
            Positioned(
              left: 0,
              right: 0,
              bottom: 128,
              child: SafeArea(
                top: false,
                child: Center(
                  child: BouncyButton(
                    color: const Color(0xFF28A9F0),
                    shadowColor: const Color(0xFF156DA8),
                    height: 58,
                    width: 206,
                    borderRadius: 99,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 6,
                    ),
                    onTap: onReturnHome,
                    semanticLabel: 'Go back to Earth',
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.public_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'GO HOME',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // Bottom phase-aware control deck.
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: _buildBottomDeck(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomDeck() {
    switch (state.phase) {
      case RocketPhase.onPad:
        return BouncyButton(
          key: const ValueKey('btn-launch'),
          color: const Color(0xFFFF594E),
          shadowColor: const Color(0xFFC42D23),
          height: 90,
          width: 296,
          borderRadius: 34,
          highlight: true,
          onTap: onLaunch,
          semanticLabel: 'Launch rocket',
          child: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 38),
                SizedBox(width: 12),
                Text(
                  'LAUNCH!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
        );

      case RocketPhase.countdown:
        return BouncyButton(
          key: const ValueKey('btn-blastoff-skip'),
          color: const Color(0xFFFFA726),
          shadowColor: const Color(0xFFC66900),
          height: 86,
          width: 268,
          borderRadius: 32,
          highlight: true,
          onTap: onLaunch,
          semanticLabel: 'Blast off now',
          child: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.flash_on_rounded, color: Colors.white, size: 36),
                SizedBox(width: 8),
                Text(
                  'GO!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        );

      case RocketPhase.ascending:
      case RocketPhase.spaceFloat:
        return Row(
          children: [
            Expanded(
              child: BouncyButton(
                key: const ValueKey('btn-boost'),
                color: const Color(0xFFFF6D3B),
                shadowColor: const Color(0xFFC43E11),
                height: 86,
                borderRadius: 28,
                highlight: state.isBoosting,
                onTap: onBoostTap,
                onHoldStart: onBoostHoldStart,
                onHoldEnd: onBoostHoldEnd,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                semanticLabel: 'Turbo boost',
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                      Text(
                        'BOOST',
                        style: TextStyle(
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
            const SizedBox(width: 12),
            Expanded(
              child: BouncyButton(
                key: const ValueKey('btn-spin'),
                color: const Color(0xFF9C5CFF),
                shadowColor: const Color(0xFF6931C9),
                height: 86,
                borderRadius: 28,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                onTap: onSpin,
                semanticLabel: 'Spin rocket',
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.refresh_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                      Text(
                        'SPIN',
                        style: TextStyle(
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
            const SizedBox(width: 12),
            Expanded(
              child: BouncyButton(
                key: const ValueKey('btn-honk'),
                color: const Color(0xFF28B9E8),
                shadowColor: const Color(0xFF127BA3),
                height: 86,
                borderRadius: 28,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                onTap: onHorn,
                semanticLabel: 'Honk space horn',
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.campaign_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                      Text(
                        'HONK',
                        style: TextStyle(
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
          ],
        );

      case RocketPhase.descending:
        return BouncyButton(
          key: const ValueKey('btn-parachute'),
          color: const Color(0xFF34C759),
          shadowColor: const Color(0xFF1E8B3B),
          height: 94,
          width: 316,
          borderRadius: 34,
          highlight: true,
          onTap: onParachute,
          semanticLabel: 'Open parachute',
          child: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.umbrella_rounded, color: Colors.white, size: 40),
                SizedBox(width: 10),
                Text(
                  'PARACHUTE!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
        );

      case RocketPhase.parachuteGlide:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 136,
              child: BouncyButton(
                key: const ValueKey('btn-wiggle'),
                color: const Color(0xFF9C5CFF),
                shadowColor: const Color(0xFF6931C9),
                height: 78,
                borderRadius: 26,
                onTap: onSpin,
                semanticLabel: 'Wiggle rocket',
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.waves_rounded, color: Colors.white, size: 30),
                      Text(
                        'WIGGLE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            SizedBox(
              width: 136,
              child: BouncyButton(
                key: const ValueKey('btn-glide-honk'),
                color: const Color(0xFF28B9E8),
                shadowColor: const Color(0xFF127BA3),
                height: 78,
                borderRadius: 26,
                onTap: onHorn,
                semanticLabel: 'Honk horn',
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.campaign_rounded, color: Colors.white, size: 30),
                      Text(
                        'HONK',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );

      case RocketPhase.landed:
        return BouncyButton(
          key: const ValueKey('btn-fly-again'),
          color: const Color(0xFF34C759),
          shadowColor: const Color(0xFF1E8B3B),
          height: 90,
          width: 300,
          borderRadius: 34,
          highlight: true,
          onTap: onPlayAgain,
          semanticLabel: 'Fly again',
          child: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 36),
                SizedBox(width: 10),
                Text(
                  'FLY AGAIN!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        );
    }
  }
}

/// Top-center golden star badge that bounces playfully when collecting stars.
class StarCounterBadge extends StatelessWidget {
  const StarCounterBadge({
    super.key,
    required this.count,
    required this.bounce,
  });

  final int count;
  final double bounce;

  @override
  Widget build(BuildContext context) {
    final scale = 1.0 + bounce * 0.25;
    return Transform.scale(
      scale: scale,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1D44).withValues(alpha: 0.50),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: const Color(0xFFFFDC4A).withValues(alpha: 0.85),
            width: 2.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: Color(0xFFFFDC4A), size: 28),
            const SizedBox(width: 6),
            Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AltitudeJourneyBar extends StatelessWidget {
  const _AltitudeJourneyBar({required this.altitude});

  final double altitude;

  @override
  Widget build(BuildContext context) {
    final frac = (altitude / RocketSimEngine.maxAltitude).clamp(0.0, 1.0);
    return SizedBox(
      width: 36,
      child: Column(
        children: [
          const Icon(Icons.nights_stay_rounded, color: Color(0xFFFFF1A8), size: 20),
          const SizedBox(height: 6),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final h = constraints.maxHeight;
                final dotTop = (1.0 - frac) * (h - 24).clamp(0.0, h);
                return Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    // Vertical pill track.
                    Container(
                      width: 10,
                      height: h,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B1736).withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                      ),
                    ),
                    // Active glowing progress fill.
                    Positioned(
                      bottom: 0,
                      child: Container(
                        width: 10,
                        height: (frac * h).clamp(6.0, h),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFFFDE59),
                              Color(0xFFFF7A59),
                              Color(0xFF56CCF2),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    // Cute Earth milestone marker mid-high.
                    Positioned(
                      top: h * 0.28,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF2FA4F2),
                        ),
                        child: const Icon(
                          Icons.public_rounded,
                          color: Color(0xFF9DF2AA),
                          size: 14,
                        ),
                      ),
                    ),
                    // Live rocket indicator pill.
                    Positioned(
                      top: dotTop,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF594E),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.28),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.rocket_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          const Icon(Icons.grass_rounded, color: Color(0xFF81F28C), size: 22),
        ],
      ),
    );
  }
}

class _CountdownBadge extends StatelessWidget {
  const _CountdownBadge({required this.value, required this.progress});

  final int value;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final popScale = 1.25 - Curves.easeOut.transform(progress.clamp(0.0, 1.0)) * 0.35;
    return Transform.scale(
      scale: popScale,
      child: Container(
        width: 136,
        height: 136,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFE156), Color(0xFFFF8F3B)],
          ),
          border: Border.all(color: Colors.white, width: 6),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFCA3A).withValues(alpha: 0.55),
              blurRadius: 28,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Center(
          child: Text(
            '$value',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 82,
              fontWeight: FontWeight.w900,
              shadows: [
                Shadow(
                  color: Color(0x88A03F00),
                  blurRadius: 6,
                  offset: Offset(0, 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LandingBanner extends StatelessWidget {
  const _LandingBanner({required this.starsCollected});

  final int starsCollected;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 288),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF102556).withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: const Color(0xFFFFDE59), width: 4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.32),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'YAY! SAFE LANDING!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: Color(0xFFFFDC4A),
                  size: 38,
                ),
                const SizedBox(width: 8),
                Text(
                  '$starsCollected Stars',
                  style: const TextStyle(
                    color: Color(0xFFFFF2A6),
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
