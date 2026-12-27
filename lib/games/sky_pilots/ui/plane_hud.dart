import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/bouncy_button.dart';
import '../models/plane_world.dart';
import '../painters/sky_scenery_painter.dart';

/// Toddler-friendly pilot HUD overlaid on Sky Pilots.
///
/// Features a 3-delivery picture checklist, celebratory Grand Airshow Finale
/// card, and oversized tactile 2x3 arcade controls with zero reading required.
class PlaneHud extends StatelessWidget {
  const PlaneHud({
    super.key,
    required this.state,
    required this.onClimbUp,
    required this.onDiveDown,
    required this.onAirDrop,
    required this.onLoop,
    required this.onTurbo,
    required this.onCycleMood,
    this.onStartNewFlight,
  });

  final PlaneState state;
  final VoidCallback onClimbUp;
  final VoidCallback onDiveDown;
  final VoidCallback onAirDrop;
  final VoidCallback onLoop;
  final VoidCallback onTurbo;
  final VoidCallback onCycleMood;
  final VoidCallback? onStartNewFlight;

  @override
  Widget build(BuildContext context) {
    final moodTheme = SkyMoodTheme.of(state.mood);

    return Stack(
      children: [
        // Top 3-delivery picture mission checklist pill.
        if (state.missionTargets.isNotEmpty)
          Positioned(
            left: 16,
            right: 16,
            top: 72,
            child: SafeArea(
              bottom: false,
              child: IgnorePointer(
                child: Center(
                  child: _PlaneMissionStrip(
                    targets: state.missionTargets,
                    found: state.missionFound,
                  ),
                ),
              ),
            ),
          ),

        // Cheerful transient notification banner below the checklist.
        if (state.bannerText != null && state.bannerTimer > 0)
          Positioned(
            left: 20,
            right: 20,
            top: 120,
            child: SafeArea(
              bottom: false,
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E3A8A), Color(0xFF288CE8)],
                      ),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: const Color(0xFFFFDE59),
                        width: 2.8,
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
                            size: 22,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            state.bannerText!,
                            style: const TextStyle(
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
                ),
              ),
            ),
          ),

        // Celebratory Grand Airshow Finale card when all 3 deliveries complete!
        if (state.flightCompleted)
          Positioned(
            left: 20,
            right: 20,
            top: 166,
            bottom: 166,
            child: Center(
              child: Container(
                key: const ValueKey('plane-finale-card'),
                constraints: const BoxConstraints(maxWidth: 320),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF102556).withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: const Color(0xFFFFDE59),
                    width: 3.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.36),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'YAY! SKY HERO!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFFFDE59),
                            size: 26,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${state.flightStars} Stars',
                            style: const TextStyle(
                              color: Color(0xFFFFF2A6),
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.radio_button_checked_rounded,
                            color: Color(0xFF7CE8FF),
                            size: 22,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${state.ringsCleared} Rings',
                            style: const TextStyle(
                              color: Color(0xFFB5F2FF),
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    BouncyButton(
                      key: const ValueKey('btn-plane-new-flight'),
                      color: const Color(0xFF34C759),
                      shadowColor: const Color(0xFF1E8B3B),
                      width: 236,
                      height: 56,
                      borderRadius: 24,
                      highlight: true,
                      onTap: onStartNewFlight ?? () {},
                      semanticLabel: 'Fly new route',
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.flight_takeoff_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'FLY NEW ROUTE!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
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

        // Bottom 2x3 pilot arcade control deck.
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
                          child: _PlaneDeckButton(
                            key: const ValueKey('btn-plane-up'),
                            color: const Color(0xFF28A9F5),
                            shadowColor: const Color(0xFF106CB0),
                            icon: Icons.arrow_upward_rounded,
                            label: 'UP!',
                            semanticLabel: 'Climb up',
                            onTap: onClimbUp,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _PlaneDeckButton(
                            key: const ValueKey('btn-plane-down'),
                            color: const Color(0xFF1FB8AE),
                            shadowColor: const Color(0xFF0E7A73),
                            icon: Icons.arrow_downward_rounded,
                            label: 'DOWN!',
                            semanticLabel: 'Swoop down',
                            onTap: onDiveDown,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _PlaneDeckButton(
                            key: const ValueKey('btn-plane-drop'),
                            color: state.dropAlignedBelow
                                ? const Color(0xFF34C759)
                                : const Color(0xFFFFB72B),
                            shadowColor: state.dropAlignedBelow
                                ? const Color(0xFF1E8B3B)
                                : const Color(0xFFC97F00),
                            icon: Icons.card_giftcard_rounded,
                            label: 'DROP!',
                            semanticLabel: 'Drop parachute gift',
                            highlight: state.dropAlignedBelow,
                            onTap: onAirDrop,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _PlaneDeckButton(
                            key: const ValueKey('btn-plane-loop'),
                            color: const Color(0xFF9C5CFF),
                            shadowColor: const Color(0xFF6931C9),
                            icon: Icons.loop_rounded,
                            label: 'LOOP!',
                            semanticLabel: 'Do airshow loop',
                            highlight: state.isLooping,
                            onTap: onLoop,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _PlaneDeckButton(
                            key: const ValueKey('btn-plane-turbo'),
                            color: const Color(0xFFFF6D3B),
                            shadowColor: const Color(0xFFC43E11),
                            icon: Icons.bolt_rounded,
                            label: 'TURBO!',
                            semanticLabel: 'Supersonic turbo boost',
                            highlight: state.isTurbo,
                            onTap: onTurbo,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _PlaneDeckButton(
                            key: const ValueKey('btn-plane-sky'),
                            color: Color(moodTheme.badgeColorArgb),
                            shadowColor: const Color(0xFF16375E),
                            icon: _iconForMood(state.mood),
                            label: 'SKY!',
                            semanticLabel: 'Switch sky mood',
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

  IconData _iconForMood(SkyMood mood) {
    switch (mood) {
      case SkyMood.sunnySkies:
        return Icons.wb_sunny_rounded;
      case SkyMood.sunsetClouds:
        return Icons.wb_twilight_rounded;
      case SkyMood.rainbowStorm:
        return Icons.filter_drama_rounded;
      case SkyMood.starryAurora:
        return Icons.nights_stay_rounded;
    }
  }
}

class _PlaneMissionStrip extends StatelessWidget {
  const _PlaneMissionStrip({
    required this.targets,
    required this.found,
  });

  final List<DropTargetKind> targets;
  final List<bool> found;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('plane-mission-strip'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1D44).withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: const Color(0xFFFFDE59).withValues(alpha: 0.78),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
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
            const Icon(
              Icons.card_giftcard_rounded,
              color: Color(0xFFFFDE59),
              size: 18,
            ),
            const SizedBox(width: 6),
            for (int i = 0; i < targets.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              _MissionHouseBadge(
                kind: targets[i],
                completed: i < found.length && found[i],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MissionHouseBadge extends StatelessWidget {
  const _MissionHouseBadge({
    required this.kind,
    required this.completed,
  });

  final DropTargetKind kind;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 30,
          height: 30,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: completed
                ? const Color(0xFF2FA866).withValues(alpha: 0.35)
                : Colors.white.withValues(alpha: 0.14),
            shape: BoxShape.circle,
            border: Border.all(
              color: completed
                  ? const Color(0xFF69F0AE)
                  : Colors.white.withValues(alpha: 0.45),
              width: 1.8,
            ),
          ),
          child: Opacity(
            opacity: completed ? 1.0 : 0.75,
            child: CustomPaint(
              painter: _HouseIconPainter(kind: kind),
            ),
          ),
        ),
        if (completed)
          Positioned(
            right: -3,
            bottom: -3,
            child: Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: Color(0xFF34C759),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 10,
              ),
            ),
          ),
      ],
    );
  }
}

class _HouseIconPainter extends CustomPainter {
  _HouseIconPainter({required this.kind});

  final DropTargetKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    SkySceneryPainter.paintHouseIcon(canvas, size, kind);
  }

  @override
  bool shouldRepaint(covariant _HouseIconPainter oldDelegate) =>
      oldDelegate.kind != kind;
}

class _PlaneDeckButton extends StatelessWidget {
  const _PlaneDeckButton({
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
      height: 64,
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

/// Compact top-center status pill showing sky mood, rings cleared, and stars.
class PlaneStatusPill extends StatelessWidget {
  const PlaneStatusPill({
    super.key,
    required this.mood,
    required this.ringsCleared,
    required this.flightStars,
  });

  final SkyMood mood;
  final int ringsCleared;
  final int flightStars;

  @override
  Widget build(BuildContext context) {
    final theme = SkyMoodTheme.of(mood);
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
              Icons.radio_button_checked_rounded,
              color: Color(0xFF7CE8FF),
              size: 18,
            ),
            const SizedBox(width: 2),
            Text(
              '$ringsCleared',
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
              Icons.star_rounded,
              color: Color(0xFFFFDE59),
              size: 19,
            ),
            const SizedBox(width: 2),
            Text(
              '$flightStars',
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

  IconData _iconForMood(SkyMood m) {
    switch (m) {
      case SkyMood.sunnySkies:
        return Icons.wb_sunny_rounded;
      case SkyMood.sunsetClouds:
        return Icons.wb_twilight_rounded;
      case SkyMood.rainbowStorm:
        return Icons.filter_drama_rounded;
      case SkyMood.starryAurora:
        return Icons.nights_stay_rounded;
    }
  }
}
