import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/bouncy_button.dart';
import '../engine/choo_choo_sim_engine.dart';
import '../models/train_world.dart';

/// Toddler-friendly conductor HUD overlaid on Choo-Choo Express.
///
/// Features oversized tactile 2x3 action buttons, playful animal-boarding and
/// biome banners, and zero reading required.
class ChooChooHud extends StatelessWidget {
  const ChooChooHud({
    super.key,
    required this.state,
    required this.onStop,
    required this.onGoOrTurbo,
    required this.onJump,
    required this.onWhistle,
    required this.onBalloonShower,
    required this.onCycleBiome,
  });

  final TrainState state;
  final VoidCallback onStop;
  final VoidCallback onGoOrTurbo;
  final VoidCallback onJump;
  final VoidCallback onWhistle;
  final VoidCallback onBalloonShower;
  final VoidCallback onCycleBiome;

  @override
  Widget build(BuildContext context) {
    final isStopped = state.speedMode == TrainSpeedMode.stopped;
    final isTurbo = state.speedMode == TrainSpeedMode.turbo;
    final ahead = state.nextStation != null
        ? state.nextStation!.worldX - state.distance
        : double.infinity;
    final nearStation = state.nextStation != null &&
        !state.nextStation!.boarded &&
        ahead <= ChooChooSimEngine.stationSlowdownDistance &&
        ahead >= -40;
    final showStationPill =
        state.isStationSlowdown || (nearStation && state.isMoving);

    return Stack(
      children: [
        // Cheerful notification banner (animal hopped on / new world!).
        if (state.bannerText != null && state.bannerTimer > 0)
          Positioned(
            left: 20,
            right: 20,
            top: 88,
            child: IgnorePointer(
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E3A8A), Color(0xFF4F46E5)],
                    ),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: const Color(0xFFFFDE59),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: Color(0xFFFFDE59),
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          state.bannerText!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

        // Gentle visual cue when approaching a station with a waiting animal!
        if (showStationPill)
          Positioned(
            left: 16,
            right: 16,
            bottom: 168,
            child: IgnorePointer(
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF1565C0).withValues(alpha: 0.94),
                        const Color(0xFF0284C7).withValues(alpha: 0.94),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: const Color(0xFFFFCA28),
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.24),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          state.isStationSlowdown
                              ? Icons.train_rounded
                              : Icons.pets_rounded,
                          color: const Color(0xFFFFDE59),
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          state.isStationSlowdown
                              ? 'SLOWING FOR STATION!'
                              : 'STOP FOR FRIEND!',
                          style: const TextStyle(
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
            ),
          ),

        // Bottom 2x3 conductor arcade control deck.
        Positioned(
          left: 12,
          right: 12,
          bottom: 14,
          child: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _TrainDeckButton(
                            key: const ValueKey('btn-train-stop'),
                            color: const Color(0xFFE54D42),
                            shadowColor: const Color(0xFFA8271E),
                            icon: Icons.stop_rounded,
                            label: 'STOP',
                            semanticLabel: 'Stop train',
                            highlight: nearStation && state.isMoving,
                            onTap: onStop,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _TrainDeckButton(
                            key: const ValueKey('btn-train-go'),
                            color: isStopped
                                ? const Color(0xFF34C759)
                                : (isTurbo
                                    ? const Color(0xFFFF7A29)
                                    : const Color(0xFFFFB72B)),
                            shadowColor: isStopped
                                ? const Color(0xFF1E8B3B)
                                : (isTurbo
                                    ? const Color(0xFFC44600)
                                    : const Color(0xFFC97F00)),
                            icon: isStopped
                                ? Icons.play_arrow_rounded
                                : Icons.bolt_rounded,
                            label: isStopped
                                ? 'GO!'
                                : (isTurbo ? 'TURBO!' : 'FAST!'),
                            semanticLabel: isStopped
                                ? 'Start train'
                                : 'Speed up train',
                            highlight: isStopped || isTurbo,
                            onTap: onGoOrTurbo,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _TrainDeckButton(
                            key: const ValueKey('btn-train-jump'),
                            color: const Color(0xFF9C5CFF),
                            shadowColor: const Color(0xFF6931C9),
                            icon: Icons.arrow_upward_rounded,
                            label: 'HOP!',
                            semanticLabel: 'Hop train',
                            onTap: onJump,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _TrainDeckButton(
                            key: const ValueKey('btn-train-whistle'),
                            color: const Color(0xFF28B9E8),
                            shadowColor: const Color(0xFF127BA3),
                            icon: Icons.campaign_rounded,
                            label: 'TOOT!',
                            semanticLabel: 'Blow train whistle',
                            onTap: onWhistle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _TrainDeckButton(
                            key: const ValueKey('btn-train-balloons'),
                            color: const Color(0xFFFF4DA6),
                            shadowColor: const Color(0xFFC22173),
                            icon: Icons.celebration_rounded,
                            label: 'POP!',
                            semanticLabel: 'Drop balloons',
                            onTap: onBalloonShower,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _TrainDeckButton(
                            key: const ValueKey('btn-train-biome'),
                            color: Color(
                              TrainBiomeTheme.of(state.biome).badgeColorArgb,
                            ),
                            shadowColor: const Color(0xFF1D3B5E),
                            icon: Icons.landscape_rounded,
                            label: 'WORLD!',
                            semanticLabel: 'Switch world',
                            onTap: onCycleBiome,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TrainDeckButton extends StatelessWidget {
  const _TrainDeckButton({
    super.key,
    required this.color,
    required this.shadowColor,
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    this.highlight = false,
  });

  final Color color;
  final Color shadowColor;
  final IconData icon;
  final String label;
  final String semanticLabel;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return BouncyButton(
      color: color,
      shadowColor: shadowColor,
      height: 66,
      borderRadius: 22,
      highlight: highlight,
      onTap: onTap,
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

/// Compact top-center status pill showing biome, animal friends aboard, and balloons popped.
class TrainStatusPill extends StatelessWidget {
  const TrainStatusPill({
    super.key,
    required this.biome,
    required this.passengersCount,
    required this.balloonsPopped,
  });

  final TrainBiome biome;
  final int passengersCount;
  final int balloonsPopped;

  @override
  Widget build(BuildContext context) {
    final theme = TrainBiomeTheme.of(biome);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1D44).withValues(alpha: 0.56),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: const Color(0xFFFFDE59).withValues(alpha: 0.8),
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _iconForBiome(biome),
              color: Color(theme.badgeColorArgb),
              size: 20,
            ),
            const SizedBox(width: 6),
            const Icon(Icons.pets_rounded, color: Color(0xFFFFD54F), size: 18),
            const SizedBox(width: 3),
            Text(
              '$passengersCount',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            Container(
              width: 1.5,
              height: 16,
              margin: const EdgeInsets.symmetric(horizontal: 7),
              color: Colors.white.withValues(alpha: 0.35),
            ),
            const Icon(
              Icons.bubble_chart_rounded,
              color: Color(0xFFFF85C0),
              size: 19,
            ),
            const SizedBox(width: 2),
            Text(
              '$balloonsPopped',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForBiome(TrainBiome b) {
    switch (b) {
      case TrainBiome.sunnyMeadow:
        return Icons.park_rounded;
      case TrainBiome.beachBoardwalk:
        return Icons.beach_access_rounded;
      case TrainBiome.snowyMountain:
        return Icons.ac_unit_rounded;
      case TrainBiome.starryNight:
        return Icons.nights_stay_rounded;
    }
  }
}
