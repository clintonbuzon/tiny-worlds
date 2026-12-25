import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/bouncy_button.dart';
import '../models/boat_world.dart';

/// Toddler-friendly captain HUD overlaid on Ocean Boats.
///
/// Features oversized tactile 2x3 action buttons, cheerful treasure and mood
/// banners, and zero reading required.
class BoatHud extends StatelessWidget {
  const BoatHud({
    super.key,
    required this.state,
    required this.onSailOrTurbo,
    required this.onWaterCannon,
    required this.onTreasureScoop,
    required this.onWhaleShow,
    required this.onBigWave,
    required this.onCycleMood,
  });

  final BoatState state;
  final VoidCallback onSailOrTurbo;
  final VoidCallback onWaterCannon;
  final VoidCallback onTreasureScoop;
  final VoidCallback onWhaleShow;
  final VoidCallback onBigWave;
  final VoidCallback onCycleMood;

  @override
  Widget build(BuildContext context) {
    final speedMode = state.speedMode;
    final Color sailColor;
    final Color sailShadow;
    final IconData sailIcon;
    final String sailLabel;
    final String sailSemantic;

    switch (speedMode) {
      case BoatSpeedMode.bobbing:
        sailColor = const Color(0xFF34C759);
        sailShadow = const Color(0xFF1E8B3B);
        sailIcon = Icons.sailing_rounded;
        sailLabel = 'SAIL!';
        sailSemantic = 'Sail boat forward';
      case BoatSpeedMode.sailing:
        sailColor = const Color(0xFFFF8F2B);
        sailShadow = const Color(0xFFC45500);
        sailIcon = Icons.bolt_rounded;
        sailLabel = 'TURBO!';
        sailSemantic = 'Turbo speed boost';
      case BoatSpeedMode.turbo:
        sailColor = const Color(0xFF16A6B6);
        sailShadow = const Color(0xFF0B6874);
        sailIcon = Icons.anchor_rounded;
        sailLabel = 'DRIFT';
        sailSemantic = 'Drift gently';
    }

    final moodTheme = OceanMoodTheme.of(state.mood);

    return Stack(
      children: [
        // Cheerful notification banner (treasure found / whale hello / mood!).
        if (state.bannerText != null && state.bannerTimer > 0)
          Positioned(
            left: 20,
            right: 20,
            top: 86,
            child: IgnorePointer(
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0E4D8C), Color(0xFF1D8AB8)],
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

        // Bottom 2x3 boat arcade control deck.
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
                          child: _BoatDeckButton(
                            key: const ValueKey('btn-boat-sail'),
                            color: sailColor,
                            shadowColor: sailShadow,
                            icon: sailIcon,
                            label: sailLabel,
                            semanticLabel: sailSemantic,
                            highlight: speedMode == BoatSpeedMode.bobbing ||
                                speedMode == BoatSpeedMode.turbo,
                            onTap: onSailOrTurbo,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _BoatDeckButton(
                            key: const ValueKey('btn-boat-cannon'),
                            color: const Color(0xFF28B9E8),
                            shadowColor: const Color(0xFF127BA3),
                            icon: Icons.water_drop_rounded,
                            label: 'SPRAY!',
                            semanticLabel: 'Spray water cannon',
                            onTap: onWaterCannon,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _BoatDeckButton(
                            key: const ValueKey('btn-boat-scoop'),
                            color: const Color(0xFFFFB72B),
                            shadowColor: const Color(0xFFC97F00),
                            icon: Icons.card_giftcard_rounded,
                            label: 'SCOOP!',
                            semanticLabel: 'Scoop ocean treasure',
                            onTap: onTreasureScoop,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _BoatDeckButton(
                            key: const ValueKey('btn-boat-whale'),
                            color: const Color(0xFFFF5C8A),
                            shadowColor: const Color(0xFFBD2956),
                            icon: Icons.waves_rounded,
                            label: 'WHALE!',
                            semanticLabel: 'Call friendly whale',
                            onTap: onWhaleShow,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _BoatDeckButton(
                            key: const ValueKey('btn-boat-wave'),
                            color: const Color(0xFF9C5CFF),
                            shadowColor: const Color(0xFF6931C9),
                            icon: Icons.surfing_rounded,
                            label: 'WAVE!',
                            semanticLabel: 'Ride big wave',
                            onTap: onBigWave,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _BoatDeckButton(
                            key: const ValueKey('btn-boat-sea'),
                            color: Color(moodTheme.badgeColorArgb),
                            shadowColor: const Color(0xFF16375E),
                            icon: _iconForMood(state.mood),
                            label: 'SEA!',
                            semanticLabel: 'Switch ocean mood',
                            onTap: onCycleMood,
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

  IconData _iconForMood(OceanMood mood) {
    switch (mood) {
      case OceanMood.sunnyLagoon:
        return Icons.wb_sunny_rounded;
      case OceanMood.goldenSunset:
        return Icons.wb_twilight_rounded;
      case OceanMood.rainbowShowers:
        return Icons.filter_drama_rounded;
      case OceanMood.starryGlow:
        return Icons.nights_stay_rounded;
    }
  }
}

class _BoatDeckButton extends StatelessWidget {
  const _BoatDeckButton({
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

/// Compact top-center status pill showing mood, treasures found, and splashes made.
class BoatStatusPill extends StatelessWidget {
  const BoatStatusPill({
    super.key,
    required this.mood,
    required this.treasuresCollected,
    required this.splashesCount,
  });

  final OceanMood mood;
  final int treasuresCollected;
  final int splashesCount;

  @override
  Widget build(BuildContext context) {
    final theme = OceanMoodTheme.of(mood);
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
              _iconForMood(mood),
              color: Color(theme.badgeColorArgb),
              size: 20,
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.star_rounded,
              color: Color(0xFFFFD54F),
              size: 19,
            ),
            const SizedBox(width: 2),
            Text(
              '$treasuresCollected',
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
              Icons.water_drop_rounded,
              color: Color(0xFF7CE8FF),
              size: 18,
            ),
            const SizedBox(width: 2),
            Text(
              '$splashesCount',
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

  IconData _iconForMood(OceanMood m) {
    switch (m) {
      case OceanMood.sunnyLagoon:
        return Icons.wb_sunny_rounded;
      case OceanMood.goldenSunset:
        return Icons.wb_twilight_rounded;
      case OceanMood.rainbowShowers:
        return Icons.filter_drama_rounded;
      case OceanMood.starryGlow:
        return Icons.nights_stay_rounded;
    }
  }
}
