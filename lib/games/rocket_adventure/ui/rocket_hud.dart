import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/bouncy_button.dart';
import '../engine/rocket_sim_engine.dart';
import '../models/planet_world.dart';
import '../models/rocket_phase.dart';
import '../models/rocket_state.dart';

/// Toddler-friendly visual HUD overlaid on top of the Rocket Adventure canvas.
///
/// Features oversized tactile buttons, 9-world solar system warping, Rocket
/// Builder entry, 6 playful in-flight toy buttons, and a Planet Passport.
class RocketHud extends StatelessWidget {
  const RocketHud({
    super.key,
    required this.state,
    required this.onLaunch,
    required this.onOpenBuilder,
    required this.onBoostTap,
    required this.onBoostHoldStart,
    required this.onBoostHoldEnd,
    required this.onSpin,
    required this.onHorn,
    required this.onFireworks,
    required this.onMagicGlow,
    required this.onDance,
    required this.onTravelToPlanet,
    required this.onParachute,
    required this.onPlayAgain,
  });

  final RocketState state;
  final VoidCallback onLaunch;
  final VoidCallback onOpenBuilder;
  final VoidCallback onBoostTap;
  final VoidCallback onBoostHoldStart;
  final VoidCallback onBoostHoldEnd;
  final VoidCallback onSpin;
  final VoidCallback onHorn;
  final VoidCallback onFireworks;
  final VoidCallback onMagicGlow;
  final VoidCallback onDance;
  final ValueChanged<PlanetId> onTravelToPlanet;
  final VoidCallback onParachute;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    final targetTheme = PlanetTheme.of(state.targetPlanet);

    return Stack(
      children: [
        // Right-edge visual altitude journey bar cleared above Planet Strip & 2x3 deck.
        Positioned(
          right: 10,
          top: 86,
          bottom: 258,
          child: IgnorePointer(
            child: _AltitudeJourneyBar(
              altitude: state.altitude,
              planet: state.currentPlanet,
              phase: state.phase,
            ),
          ),
        ),

        // Visual delivery mission postcard pill on the pad and in outer space.
        if (state.phase == RocketPhase.onPad ||
            state.phase == RocketPhase.spaceFloat)
          Positioned(
            left: 14,
            right: 52,
            top: 76,
            child: SafeArea(
              bottom: false,
              child: IgnorePointer(
                child: Center(
                  child: _MissionPostcardPill(
                    key: const Key('rocket-mission-pill'),
                    mission: state.currentMission,
                  ),
                ),
              ),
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

        // Cheerful warp banner while zooming between planets!
        if (state.phase == RocketPhase.warping)
          Positioned(
            left: 20,
            right: 54,
            top: 98,
            child: IgnorePointer(
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF6B3DF5).withValues(alpha: 0.92),
                        const Color(0xFFFF59B0).withValues(alpha: 0.92),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: const Color(0xFFFFE156),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF6BCB).withValues(alpha: 0.45),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _MiniPlanetOrb(planet: state.targetPlanet, size: 26),
                        const SizedBox(width: 8),
                        Text(
                          'ZOOMING TO ${targetTheme.shortLabel}!',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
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

        // Celebration banner & Planet Passport on safe landing.
        if (state.phase == RocketPhase.landed)
          Positioned(
            left: 16,
            right: 54,
            top: 92,
            bottom: 104,
            child: Center(
              child: _LandingBanner(
                planet: state.currentPlanet,
                starsCollected: state.starsCollected,
                visitedPlanets: state.visitedPlanets,
                landingStars: state.landingStars,
                parachuteBullseyeHit: state.parachuteBullseyeHit,
                missionDeliveredThisFlight: state.missionDeliveredThisFlight,
              ),
            ),
          ),

        // Planet Destination Strip floating cleanly above the 2x3 deck in space!
        if (state.phase == RocketPhase.spaceFloat)
          Positioned(
            left: 12,
            right: 52,
            bottom: 168,
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: _PlanetDestinationStrip(
                    currentPlanet: state.currentPlanet,
                    missionTargetPlanet: state.currentMission.targetPlanet,
                    onSelectPlanet: onTravelToPlanet,
                  ),
                ),
              ),
            ),
          ),

        // Bottom phase-aware control deck.
        Positioned(
          left: 12,
          right: 12,
          bottom: 14,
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
    );
  }

  Widget _buildBottomDeck() {
    switch (state.phase) {
      case RocketPhase.onPad:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: BouncyButton(
                    key: const ValueKey('btn-build-rocket'),
                    color: const Color(0xFF9C5CFF),
                    shadowColor: const Color(0xFF6931C9),
                    height: 58,
                    borderRadius: 22,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    onTap: onOpenBuilder,
                    semanticLabel: 'Build rocket',
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.build_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'BUILD',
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
                const SizedBox(width: 8),
                Expanded(
                  child: BouncyButton(
                    key: const ValueKey('btn-pad-honk'),
                    color: const Color(0xFF28B9E8),
                    shadowColor: const Color(0xFF127BA3),
                    height: 58,
                    borderRadius: 22,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    onTap: onHorn,
                    semanticLabel: 'Honk horn',
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.campaign_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                          SizedBox(width: 4),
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
                const SizedBox(width: 8),
                Expanded(
                  child: BouncyButton(
                    key: const ValueKey('btn-fireworks'),
                    color: const Color(0xFFFF4DA6),
                    shadowColor: const Color(0xFFC22173),
                    height: 58,
                    borderRadius: 22,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    onTap: onFireworks,
                    semanticLabel: 'Launch fireworks',
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'POP',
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
            ),
            const SizedBox(height: 10),
            BouncyButton(
              key: const ValueKey('btn-launch'),
              color: const Color(0xFFFF594E),
              shadowColor: const Color(0xFFC42D23),
              height: 82,
              width: 296,
              borderRadius: 32,
              highlight: true,
              onTap: onLaunch,
              semanticLabel: 'Launch rocket',
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.rocket_launch_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                    SizedBox(width: 10),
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
            ),
          ],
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
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: _ToyTileButton(
                    key: const ValueKey('btn-boost'),
                    color: const Color(0xFFFF6D3B),
                    shadowColor: const Color(0xFFC43E11),
                    icon: Icons.local_fire_department_rounded,
                    label: 'BOOST',
                    semanticLabel: 'Turbo boost',
                    highlight: state.isBoosting,
                    onTap: onBoostTap,
                    onHoldStart: onBoostHoldStart,
                    onHoldEnd: onBoostHoldEnd,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ToyTileButton(
                    key: const ValueKey('btn-spin'),
                    color: const Color(0xFF9C5CFF),
                    shadowColor: const Color(0xFF6931C9),
                    icon: Icons.refresh_rounded,
                    label: 'SPIN',
                    semanticLabel: 'Spin rocket',
                    onTap: onSpin,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ToyTileButton(
                    key: const ValueKey('btn-honk'),
                    color: const Color(0xFF28B9E8),
                    shadowColor: const Color(0xFF127BA3),
                    icon: Icons.campaign_rounded,
                    label: 'HONK',
                    semanticLabel: 'Honk space horn',
                    onTap: onHorn,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _ToyTileButton(
                    key: const ValueKey('btn-fireworks'),
                    color: const Color(0xFFFF4DA6),
                    shadowColor: const Color(0xFFC22173),
                    icon: Icons.auto_awesome_rounded,
                    label: 'POP',
                    semanticLabel: 'Launch fireworks',
                    onTap: onFireworks,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ToyTileButton(
                    key: const ValueKey('btn-paint'),
                    color: const Color(0xFF2AC99D),
                    shadowColor: const Color(0xFF168A6B),
                    icon: Icons.auto_fix_high_rounded,
                    label: 'MAGIC',
                    semanticLabel: 'Magic glow',
                    onTap: onMagicGlow,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ToyTileButton(
                    key: const ValueKey('btn-dance'),
                    color: const Color(0xFFFFB72B),
                    shadowColor: const Color(0xFFC97F00),
                    icon: Icons.music_note_rounded,
                    label: 'DANCE',
                    semanticLabel: 'Dance party',
                    highlight: state.isDancing,
                    onTap: onDance,
                  ),
                ),
              ],
            ),
          ],
        );

      case RocketPhase.warping:
        return Row(
          children: [
            Expanded(
              child: _ToyTileButton(
                key: const ValueKey('btn-boost'),
                color: const Color(0xFFFF6D3B),
                shadowColor: const Color(0xFFC43E11),
                icon: Icons.local_fire_department_rounded,
                label: 'BOOST',
                semanticLabel: 'Turbo boost',
                highlight: true,
                height: 74,
                onTap: onBoostTap,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ToyTileButton(
                key: const ValueKey('btn-fireworks'),
                color: const Color(0xFFFF4DA6),
                shadowColor: const Color(0xFFC22173),
                icon: Icons.auto_awesome_rounded,
                label: 'POP',
                semanticLabel: 'Launch fireworks',
                height: 74,
                onTap: onFireworks,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ToyTileButton(
                key: const ValueKey('btn-honk'),
                color: const Color(0xFF28B9E8),
                shadowColor: const Color(0xFF127BA3),
                icon: Icons.campaign_rounded,
                label: 'HONK',
                semanticLabel: 'Honk horn',
                height: 74,
                onTap: onHorn,
              ),
            ),
          ],
        );

      case RocketPhase.descending:
        final inBullseye =
            state.altitude >= RocketSimEngine.bullseyeMinAltitude &&
                state.altitude <= RocketSimEngine.bullseyeMaxAltitude;
        return Container(
          decoration: inBullseye
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(38),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E676).withValues(alpha: 0.72),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                )
              : null,
          child: BouncyButton(
            key: const ValueKey('btn-parachute'),
            color:
                inBullseye ? const Color(0xFF00E676) : const Color(0xFF34C759),
            shadowColor:
                inBullseye ? const Color(0xFF00A152) : const Color(0xFF1E8B3B),
            height: 92,
            width: 316,
            borderRadius: 34,
            highlight: true,
            onTap: onParachute,
            semanticLabel: inBullseye
                ? 'Open parachute now for three stars'
                : 'Open parachute',
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.umbrella_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    inBullseye ? 'PARACHUTE! ★★★' : 'PARACHUTE!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

      case RocketPhase.parachuteGlide:
        return Row(
          children: [
            Expanded(
              child: _ToyTileButton(
                key: const ValueKey('btn-wiggle'),
                color: const Color(0xFF9C5CFF),
                shadowColor: const Color(0xFF6931C9),
                icon: Icons.waves_rounded,
                label: 'WIGGLE',
                semanticLabel: 'Wiggle rocket',
                height: 68,
                onTap: onSpin,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ToyTileButton(
                key: const ValueKey('btn-glide-honk'),
                color: const Color(0xFF28B9E8),
                shadowColor: const Color(0xFF127BA3),
                icon: Icons.campaign_rounded,
                label: 'HONK',
                semanticLabel: 'Honk horn',
                height: 68,
                onTap: onHorn,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ToyTileButton(
                key: const ValueKey('btn-fireworks'),
                color: const Color(0xFFFF4DA6),
                shadowColor: const Color(0xFFC22173),
                icon: Icons.auto_awesome_rounded,
                label: 'POP',
                semanticLabel: 'Fireworks',
                height: 68,
                onTap: onFireworks,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ToyTileButton(
                key: const ValueKey('btn-paint'),
                color: const Color(0xFF2AC99D),
                shadowColor: const Color(0xFF168A6B),
                icon: Icons.auto_fix_high_rounded,
                label: 'MAGIC',
                semanticLabel: 'Magic glow',
                height: 68,
                onTap: onMagicGlow,
              ),
            ),
          ],
        );

      case RocketPhase.landed:
        return Row(
          children: [
            Expanded(
              flex: 2,
              child: BouncyButton(
                key: const ValueKey('btn-fly-again'),
                color: const Color(0xFF34C759),
                shadowColor: const Color(0xFF1E8B3B),
                height: 78,
                borderRadius: 28,
                highlight: true,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                onTap: onPlayAgain,
                semanticLabel: 'Fly again',
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.rocket_launch_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'FLY AGAIN!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ToyTileButton(
                key: const ValueKey('btn-landed-build'),
                color: const Color(0xFF9C5CFF),
                shadowColor: const Color(0xFF6931C9),
                icon: Icons.build_rounded,
                label: 'BUILD',
                semanticLabel: 'Build rocket',
                height: 78,
                onTap: onOpenBuilder,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ToyTileButton(
                key: const ValueKey('btn-party-fireworks'),
                color: const Color(0xFFFF4DA6),
                shadowColor: const Color(0xFFC22173),
                icon: Icons.auto_awesome_rounded,
                label: 'POP!',
                semanticLabel: 'Celebration fireworks',
                height: 78,
                onTap: onFireworks,
              ),
            ),
          ],
        );
    }
  }
}

class _ToyTileButton extends StatelessWidget {
  const _ToyTileButton({
    super.key,
    required this.color,
    required this.shadowColor,
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    this.onHoldStart,
    this.onHoldEnd,
    this.highlight = false,
    this.height = 64,
  });

  final Color color;
  final Color shadowColor;
  final IconData icon;
  final String label;
  final String semanticLabel;
  final VoidCallback onTap;
  final VoidCallback? onHoldStart;
  final VoidCallback? onHoldEnd;
  final bool highlight;
  final double height;

  @override
  Widget build(BuildContext context) {
    return BouncyButton(
      color: color,
      shadowColor: shadowColor,
      height: height,
      borderRadius: 22,
      highlight: highlight,
      onTap: onTap,
      onHoldStart: onHoldStart,
      onHoldEnd: onHoldEnd,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      semanticLabel: semanticLabel,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanetDestinationStrip extends StatelessWidget {
  const _PlanetDestinationStrip({
    required this.currentPlanet,
    required this.missionTargetPlanet,
    required this.onSelectPlanet,
  });

  final PlanetId currentPlanet;
  final PlanetId missionTargetPlanet;
  final ValueChanged<PlanetId> onSelectPlanet;

  @override
  Widget build(BuildContext context) {
    final allPlanets = PlanetId.values;
    final topRow = allPlanets.sublist(0, 5); // Mercury, Venus, Earth, Moon, Mars
    final bottomRow = allPlanets.sublist(5); // Jupiter, Saturn, Uranus, Neptune

    return Container(
      key: const ValueKey('planet-destination-grid'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1638).withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.40),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (int i = 0; i < topRow.length; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Expanded(
                  child: _PlanetChipButton(
                    planet: topRow[i],
                    isCurrent: topRow[i] == currentPlanet,
                    isMissionTarget: topRow[i] == missionTargetPlanet,
                    onTap: () => onSelectPlanet(topRow[i]),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Spacer(flex: 1),
              for (int i = 0; i < bottomRow.length; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Expanded(
                  flex: 2,
                  child: _PlanetChipButton(
                    planet: bottomRow[i],
                    isCurrent: bottomRow[i] == currentPlanet,
                    isMissionTarget: bottomRow[i] == missionTargetPlanet,
                    onTap: () => onSelectPlanet(bottomRow[i]),
                  ),
                ),
              ],
              const Spacer(flex: 1),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlanetChipButton extends StatelessWidget {
  const _PlanetChipButton({
    required this.planet,
    required this.isCurrent,
    required this.isMissionTarget,
    required this.onTap,
  });

  final PlanetId planet;
  final bool isCurrent;
  final bool isMissionTarget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = PlanetTheme.of(planet);
    final baseColor = isCurrent
        ? const Color(0xFF2FA866)
        : Color(theme.badgeColorArgb).withValues(alpha: 0.92);
    final button = BouncyButton(
      key: ValueKey('btn-planet-${planet.name}'),
      color: baseColor,
      width: double.infinity,
      height: 48,
      borderRadius: 15,
      highlight: !isCurrent || isMissionTarget,
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      onTap: onTap,
      semanticLabel: isMissionTarget
          ? 'Delivery target: ${theme.name}'
          : (isCurrent ? 'Land on ${theme.name}' : 'Fly to ${theme.name}'),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _MiniPlanetOrb(planet: planet, size: 22),
            const SizedBox(height: 1),
            Text(
              isCurrent ? 'LAND' : theme.shortLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                shadows: [
                  Shadow(color: Color(0x88000000), blurRadius: 3),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (!isMissionTarget) return button;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFFFDE59),
              width: 2.6,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFDE59).withValues(alpha: 0.55),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          child: button,
        ),
        Positioned(
          top: -5,
          right: -4,
          child: IgnorePointer(
            child: Container(
              key: const ValueKey('mission-target-badge'),
              width: 19,
              height: 19,
              decoration: BoxDecoration(
                color: const Color(0xFF102556),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFFFDE59),
                  width: 1.8,
                ),
              ),
              child: const Icon(
                Icons.star_rounded,
                color: Color(0xFFFFDE59),
                size: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniPlanetOrb extends StatelessWidget {
  const _MiniPlanetOrb({required this.planet, required this.size});

  final PlanetId planet;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.25,
      height: size,
      child: CustomPaint(painter: _MiniPlanetOrbPainter(planet: planet)),
    );
  }
}

class _MiniPlanetOrbPainter extends CustomPainter {
  _MiniPlanetOrbPainter({required this.planet});

  final PlanetId planet;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final r = size.height * 0.44;
    final theme = PlanetTheme.of(planet);

    if (planet == PlanetId.saturn) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(-0.32);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 2.9, height: r * 0.85),
        Paint()
          ..color = const Color(0xFFFFE7A8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2,
      );
      canvas.restore();
    } else if (planet == PlanetId.uranus) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(-0.52);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 2.85, height: r * 0.62),
        Paint()
          ..color = const Color(0xFFC8FFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.9,
      );
      canvas.restore();
    }

    canvas.drawCircle(c, r, Paint()..color = Color(theme.globeMidArgb));
    canvas.drawCircle(
      c.translate(-r * 0.25, -r * 0.25),
      r * 0.45,
      Paint()..color = Color(theme.globeHighlightArgb).withValues(alpha: 0.7),
    );

    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: c, radius: r)),
    );
    switch (planet) {
      case PlanetId.mercury:
        final crater = Paint()..color = const Color(0xFF7D7266);
        canvas.drawCircle(c.translate(-r * 0.34, -r * 0.14), r * 0.22, crater);
        canvas.drawCircle(c.translate(r * 0.30, r * 0.24), r * 0.24, crater);
        canvas.drawCircle(c.translate(r * 0.18, -r * 0.36), r * 0.13, crater);
      case PlanetId.venus:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: c.translate(0, -r * 0.22),
              width: r * 2.0,
              height: r * 0.34,
            ),
            Radius.circular(r * 0.2),
          ),
          Paint()..color = const Color(0xFFFFE5A6).withValues(alpha: 0.75),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: c.translate(r * 0.1, r * 0.26),
              width: r * 1.9,
              height: r * 0.30,
            ),
            Radius.circular(r * 0.2),
          ),
          Paint()..color = const Color(0xFFD97E32).withValues(alpha: 0.55),
        );
      case PlanetId.earth:
        canvas.drawOval(
          Rect.fromCenter(
            center: c.translate(-r * 0.3, -r * 0.1),
            width: r * 0.9,
            height: r * 0.55,
          ),
          Paint()..color = const Color(0xFF52D17A),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: c.translate(r * 0.35, r * 0.28),
            width: r * 0.75,
            height: r * 0.5,
          ),
          Paint()..color = const Color(0xFF47BC6B),
        );
      case PlanetId.moon:
        canvas.drawCircle(
          c.translate(-r * 0.3, -r * 0.15),
          r * 0.22,
          Paint()..color = const Color(0xFFBFB594),
        );
        canvas.drawCircle(
          c.translate(r * 0.32, r * 0.25),
          r * 0.2,
          Paint()..color = const Color(0xFFBFB594),
        );
      case PlanetId.mars:
        canvas.drawCircle(
          c.translate(-r * 0.28, r * 0.18),
          r * 0.24,
          Paint()..color = const Color(0xFFB53D20),
        );
      case PlanetId.jupiter:
        canvas.drawRect(
          Rect.fromLTWH(c.dx - r, c.dy - r * 0.52, r * 2, r * 0.28),
          Paint()..color = const Color(0xFFFFE4C4).withValues(alpha: 0.85),
        );
        canvas.drawRect(
          Rect.fromLTWH(c.dx - r, c.dy - r * 0.10, r * 2, r * 0.30),
          Paint()..color = const Color(0xFFC46442).withValues(alpha: 0.82),
        );
        canvas.drawRect(
          Rect.fromLTWH(c.dx - r, c.dy + r * 0.36, r * 2, r * 0.26),
          Paint()..color = const Color(0xFFFFD6B0).withValues(alpha: 0.78),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: c.translate(r * 0.26, r * 0.18),
            width: r * 0.58,
            height: r * 0.34,
          ),
          Paint()..color = const Color(0xFFD94A38),
        );
      case PlanetId.saturn:
        canvas.drawRect(
          Rect.fromLTWH(c.dx - r, c.dy - r * 0.20, r * 2, r * 0.22),
          Paint()..color = const Color(0xFFFFEAB5).withValues(alpha: 0.52),
        );
      case PlanetId.uranus:
        canvas.drawRect(
          Rect.fromLTWH(c.dx - r, c.dy - r * 0.25, r * 2, r * 0.24),
          Paint()..color = const Color(0xFFC7FFFF).withValues(alpha: 0.55),
        );
      case PlanetId.neptune:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: c.translate(0, -r * 0.12),
              width: r * 2.0,
              height: r * 0.28,
            ),
            Radius.circular(r * 0.16),
          ),
          Paint()..color = const Color(0xFF7BE8FF).withValues(alpha: 0.72),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: c.translate(-r * 0.24, r * 0.30),
            width: r * 0.56,
            height: r * 0.30,
          ),
          Paint()..color = const Color(0xFF102A80).withValues(alpha: 0.72),
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MiniPlanetOrbPainter oldDelegate) =>
      oldDelegate.planet != planet;
}

/// Top-center compact pill showing the current planet and golden star count.
class StarCounterBadge extends StatelessWidget {
  const StarCounterBadge({
    super.key,
    required this.count,
    required this.bounce,
    required this.planet,
  });

  final int count;
  final double bounce;
  final PlanetId planet;

  @override
  Widget build(BuildContext context) {
    final theme = PlanetTheme.of(planet);
    final scale = 1.0 + bounce * 0.22;
    return Transform.scale(
      scale: scale,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1D44).withValues(alpha: 0.58),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: const Color(0xFFFFDC4A).withValues(alpha: 0.85),
              width: 2.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MiniPlanetOrb(planet: planet, size: 22),
              const SizedBox(width: 4),
              Text(
                theme.shortLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Container(
                width: 1.5,
                height: 18,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: Colors.white.withValues(alpha: 0.35),
              ),
              const Icon(
                Icons.star_rounded,
                color: Color(0xFFFFDC4A),
                size: 24,
              ),
              const SizedBox(width: 3),
              Text(
                '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissionPostcardPill extends StatelessWidget {
  const _MissionPostcardPill({
    super.key,
    required this.mission,
  });

  final RocketMission mission;

  IconData _cargoIcon(SpaceCargoKind cargo) {
    switch (cargo) {
      case SpaceCargoKind.cake:
        return Icons.cake_rounded;
      case SpaceCargoKind.teddy:
        return Icons.toys_rounded;
      case SpaceCargoKind.pizza:
        return Icons.local_pizza_rounded;
      case SpaceCargoKind.gift:
        return Icons.card_giftcard_rounded;
      case SpaceCargoKind.iceCream:
        return Icons.icecream_rounded;
    }
  }

  Color _cargoColor(SpaceCargoKind cargo) {
    switch (cargo) {
      case SpaceCargoKind.cake:
        return const Color(0xFFFF79B0);
      case SpaceCargoKind.teddy:
        return const Color(0xFFFFC166);
      case SpaceCargoKind.pizza:
        return const Color(0xFFFF8A4C);
      case SpaceCargoKind.gift:
        return const Color(0xFFB388FF);
      case SpaceCargoKind.iceCream:
        return const Color(0xFF5CE1E6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final targetTheme = PlanetTheme.of(mission.targetPlanet);
    final cargoColor = _cargoColor(mission.cargo);
    return Semantics(
      label:
          'Mission: deliver ${mission.cargo.displayName} to ${targetTheme.name}',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1D44).withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: const Color(0xFFFFDE59),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: cargoColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.8),
                  ),
                  child: Icon(
                    _cargoIcon(mission.cargo),
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  mission.cargo.shortLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFFFFDE59),
                    size: 20,
                  ),
                ),
                _MiniPlanetOrb(planet: mission.targetPlanet, size: 24),
                const SizedBox(width: 5),
                Text(
                  targetTheme.shortLabel,
                  style: const TextStyle(
                    color: Color(0xFFFFF2A6),
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AltitudeJourneyBar extends StatelessWidget {
  const _AltitudeJourneyBar({
    required this.altitude,
    required this.planet,
    required this.phase,
  });

  final double altitude;
  final PlanetId planet;
  final RocketPhase phase;

  @override
  Widget build(BuildContext context) {
    final frac = (altitude / RocketSimEngine.maxAltitude).clamp(0.0, 1.0);
    final theme = PlanetTheme.of(planet);
    final showBullseye = phase == RocketPhase.descending;
    final inBullseye = showBullseye &&
        altitude >= RocketSimEngine.bullseyeMinAltitude &&
        altitude <= RocketSimEngine.bullseyeMaxAltitude;
    final minFrac = (RocketSimEngine.bullseyeMinAltitude /
            RocketSimEngine.maxAltitude)
        .clamp(0.0, 1.0);
    final maxFrac = (RocketSimEngine.bullseyeMaxAltitude /
            RocketSimEngine.maxAltitude)
        .clamp(0.0, 1.0);

    return SizedBox(
      width: 34,
      child: Column(
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            color: Color(0xFFFFF1A8),
            size: 18,
          ),
          const SizedBox(height: 5),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final h = constraints.maxHeight;
                final dotTop = (1.0 - frac) * (h - 22).clamp(0.0, h);
                final bullseyeBottom = minFrac * h;
                final bullseyeHeight = ((maxFrac - minFrac) * h).clamp(0.0, h);
                return Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Container(
                      width: 9,
                      height: h,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B1736).withValues(alpha: 0.38),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.4),
                          width: 1.4,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      child: Container(
                        width: 9,
                        height: (frac * h).clamp(6.0, h),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              const Color(0xFFFFDE59),
                              const Color(0xFFFF7A59),
                              Color(theme.badgeColorArgb),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    if (showBullseye)
                      Positioned(
                        bottom: bullseyeBottom,
                        child: Container(
                          key: const ValueKey('parachute-bullseye-band'),
                          width: 18,
                          height: bullseyeHeight,
                          decoration: BoxDecoration(
                            color: const Color(0xFF00E676)
                                .withValues(alpha: inBullseye ? 0.78 : 0.48),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: const Color(0xFF69F0AE),
                              width: 2.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00E676).withValues(
                                  alpha: inBullseye ? 0.88 : 0.52,
                                ),
                                blurRadius: inBullseye ? 14 : 8,
                                spreadRadius: inBullseye ? 2 : 0.5,
                              ),
                            ],
                          ),
                        ),
                      ),
                    Positioned(
                      top: dotTop,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF594E),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.rocket_rounded,
                          color: Colors.white,
                          size: 13,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 5),
          _MiniPlanetOrb(planet: planet, size: 22),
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
    final popScale =
        1.25 - Curves.easeOut.transform(progress.clamp(0.0, 1.0)) * 0.35;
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
  const _LandingBanner({
    required this.planet,
    required this.starsCollected,
    required this.visitedPlanets,
    required this.landingStars,
    required this.parachuteBullseyeHit,
    required this.missionDeliveredThisFlight,
  });

  final PlanetId planet;
  final int starsCollected;
  final Set<PlanetId> visitedPlanets;
  final int landingStars;
  final bool parachuteBullseyeHit;
  final bool missionDeliveredThisFlight;

  @override
  Widget build(BuildContext context) {
    final theme = PlanetTheme.of(planet);
    final earnedStars = landingStars.clamp(0, 3);
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 312),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF102556).withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: const Color(0xFFFFDE59), width: 3.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.34),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'YAY! ${theme.landingTitle}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            const SizedBox(height: 6),
            // 1-3 earned landing stars!
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < 3; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Icon(
                        Icons.star_rounded,
                        size: 32,
                        color: i < earnedStars
                            ? const Color(0xFFFFDC4A)
                            : Colors.white.withValues(alpha: 0.24),
                      ),
                    ),
                ],
              ),
            ),
            if (parachuteBullseyeHit) ...[
              const SizedBox(height: 6),
              Container(
                key: const ValueKey('pill-perfect-parachute'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF00C853),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: const Color(0xFFB9F6CA),
                    width: 2,
                  ),
                ),
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'PERFECT PARACHUTE!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
            if (missionDeliveredThisFlight) ...[
              const SizedBox(height: 6),
              Container(
                key: const ValueKey('pill-delivery-complete'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD54F), Color(0xFFFFA726)],
                  ),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'DELIVERY COMPLETE! +3 ★',
                    style: TextStyle(
                      color: Color(0xFF3E2200),
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: Color(0xFFFFDC4A),
                    size: 28,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$starsCollected Stars',
                    style: const TextStyle(
                      color: Color(0xFFFFF2A6),
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // 9-world Solar System Passport Stamps!
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${visitedPlanets.length} / ${PlanetId.values.length} WORLDS',
                      style: const TextStyle(
                        color: Color(0xFFFFF2A6),
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final id in PlanetId.values)
                        Opacity(
                          opacity: visitedPlanets.contains(id) ? 1.0 : 0.3,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _MiniPlanetOrb(planet: id, size: 24),
                              Icon(
                                visitedPlanets.contains(id)
                                    ? Icons.check_circle_rounded
                                    : Icons.circle_outlined,
                                color: visitedPlanets.contains(id)
                                    ? const Color(0xFF69F0AE)
                                    : Colors.white54,
                                size: 13,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
