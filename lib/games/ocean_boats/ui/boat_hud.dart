import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/bouncy_button.dart';
import '../models/boat_world.dart';
import '../painters/ocean_scenery_painter.dart';

/// Toddler-friendly captain HUD overlaid on Ocean Boats.
///
/// Features oversized tactile 2x3 action buttons, a 3-item visual Treasure Map
/// checklist, cheerful treasure and mood banners, and zero reading required.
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
    this.onStartNewQuest,
  });

  final BoatState state;
  final VoidCallback onSailOrTurbo;
  final VoidCallback onWaterCannon;
  final VoidCallback onTreasureScoop;
  final VoidCallback onWhaleShow;
  final VoidCallback onBigWave;
  final VoidCallback onCycleMood;
  final VoidCallback? onStartNewQuest;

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
        // Top-center compact 3-item visual Treasure Map checklist pill.
        if (state.questTargets.isNotEmpty)
          Positioned(
            left: 16,
            right: 16,
            top: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 72),
                child: IgnorePointer(
                  child: Center(
                    child: _QuestTreasureStrip(
                      key: const ValueKey('boat-quest-strip'),
                      targets: state.questTargets,
                      found: state.questFound,
                    ),
                  ),
                ),
              ),
            ),
          ),

        // Cheerful notification banner (treasure found / whale hello / mood!).
        if (state.bannerText != null && state.bannerTimer > 0)
          Positioned(
            left: 20,
            right: 20,
            top: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 118),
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
            ),
          ),

        // Joyful Treasure Island Party Card when all 3 quest treasures are found.
        if (state.questCompleted)
          Positioned(
            left: 20,
            right: 20,
            bottom: 172,
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: Container(
                    key: const ValueKey('boat-finale-card'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF136CA6), Color(0xFF0D4475)],
                      ),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: const Color(0xFFFFDE59),
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.34),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              color: Color(0xFFFFE156),
                              size: 30,
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.star_rounded,
                              color: Color(0xFFFFE156),
                              size: 36,
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.star_rounded,
                              color: Color(0xFFFFE156),
                              size: 30,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'YAY! MAP COMPLETE!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        BouncyButton(
                          key: const ValueKey('btn-boat-new-quest'),
                          color: const Color(0xFF34C759),
                          shadowColor: const Color(0xFF1E8B3B),
                          width: 240,
                          height: 58,
                          borderRadius: 22,
                          highlight: true,
                          onTap: onStartNewQuest,
                          semanticLabel: 'Start new treasure map',
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.map_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'NEW TREASURE MAP!',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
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
                            highlight: state.treasureAlignedBelow,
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

class _QuestTreasureStrip extends StatelessWidget {
  const _QuestTreasureStrip({
    super.key,
    required this.targets,
    required this.found,
  });

  final List<TreasureKind> targets;
  final List<bool> found;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1D44).withValues(alpha: 0.56),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: const Color(0xFFFFDE59).withValues(alpha: 0.85),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.map_rounded,
              color: Color(0xFFFFDE59),
              size: 18,
            ),
            const SizedBox(width: 6),
            for (int i = 0; i < targets.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              _QuestBadgeSlot(
                kind: targets[i],
                found: i < found.length && found[i],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuestBadgeSlot extends StatelessWidget {
  const _QuestBadgeSlot({
    required this.kind,
    required this.found,
  });

  final TreasureKind kind;
  final bool found;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: found ? '${kind.displayName} found' : '${kind.displayName} needed',
      child: SizedBox(
        width: 30,
        height: 30,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: found
                    ? const Color(0xFF28A745).withValues(alpha: 0.34)
                    : Colors.white.withValues(alpha: 0.14),
                border: Border.all(
                  color: found
                      ? const Color(0xFF6BE585)
                      : Colors.white.withValues(alpha: 0.45),
                  width: found ? 2.2 : 1.5,
                ),
              ),
              child: Opacity(
                opacity: found ? 1.0 : 0.48,
                child: CustomPaint(
                  painter: _TreasureQuestIconPainter(kind: kind),
                ),
              ),
            ),
            if (found)
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: const Color(0xFF34C759),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.4),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 9,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TreasureQuestIconPainter extends CustomPainter {
  const _TreasureQuestIconPainter({required this.kind});

  final TreasureKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    OceanSceneryPainter.paintTreasureIcon(
      canvas,
      Offset(size.width * 0.5, size.height * 0.5),
      kind,
      scale: 0.48,
    );
  }

  @override
  bool shouldRepaint(covariant _TreasureQuestIconPainter oldDelegate) =>
      oldDelegate.kind != kind;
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
