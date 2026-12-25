import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/sound_manager.dart';
import '../../../core/widgets/bouncy_button.dart';
import '../models/rocket_design.dart';
import '../models/rocket_phase.dart';
import '../painters/custom_rocket_renderer.dart';
import '../painters/world_objects_painter.dart';

/// Toddler-friendly 4-area rocket customization Hangar screen.
///
/// Displays a live 60fps animated rocket preview, 4 big area tabs (Nose, Body,
/// Fins, Fire), all 10 visual prebuilt options per area at once in a 5×2 grid,
/// a Surprise randomizer button, and a giant pulsing green "FLY MY ROCKET!"
/// button that pops the chosen [RocketDesign].
class RocketCreatorScreen extends StatefulWidget {
  const RocketCreatorScreen({
    super.key,
    required this.initialDesign,
    required this.soundManager,
  });

  final RocketDesign initialDesign;
  final SoundManager soundManager;

  @override
  State<RocketCreatorScreen> createState() => _RocketCreatorScreenState();
}

class _RocketCreatorScreenState extends State<RocketCreatorScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final math.Random _rng = math.Random();

  late RocketDesign _design;
  RocketPartArea _selectedArea = RocketPartArea.nose;
  AstronautMood _mood = AstronautMood.happy;

  Duration _lastTick = Duration.zero;
  double _elapsedTime = 0.0;
  double _bounceTimer = 0.0;
  double _hornTimer = 0.0;
  double _colorFlashTimer = 0.0;
  double _moodTimer = 0.0;
  int _magicAuraIndex = 0;

  static const double _bounceDuration = 0.42;
  static const double _hornDuration = 0.55;
  static const double _flashDuration = 0.55;

  static const List<RocketPartArea> _areas = <RocketPartArea>[
    RocketPartArea.nose,
    RocketPartArea.body,
    RocketPartArea.fins,
    RocketPartArea.fire,
  ];

  @override
  void initState() {
    super.initState();
    _design = widget.initialDesign.copyWith();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTick == Duration.zero
        ? 1 / 60.0
        : ((elapsed - _lastTick).inMicroseconds / 1000000.0).clamp(0.0, 0.05);
    _lastTick = elapsed;

    _elapsedTime += dt;
    if (_bounceTimer > 0) {
      _bounceTimer = math.max(0.0, _bounceTimer - dt);
    }
    if (_hornTimer > 0) {
      _hornTimer = math.max(0.0, _hornTimer - dt);
    }
    if (_colorFlashTimer > 0) {
      _colorFlashTimer = math.max(0.0, _colorFlashTimer - dt);
    }
    if (_moodTimer > 0) {
      _moodTimer = math.max(0.0, _moodTimer - dt);
      if (_moodTimer == 0.0) {
        _mood = AstronautMood.happy;
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _triggerHaptic() {
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
  }

  void _selectArea(RocketPartArea area) {
    if (_selectedArea == area) return;
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.starChime);
    setState(() {
      _selectedArea = area;
      _bounceTimer = _bounceDuration * 0.65;
    });
  }

  void _selectOption(int index) {
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.starChime);
    setState(() {
      _design = _design.withPart(_selectedArea, index);
      _bounceTimer = _bounceDuration;
      _colorFlashTimer = _flashDuration;
      _mood = _selectedArea == RocketPartArea.fire
          ? AstronautMood.excited
          : AstronautMood.starryEyed;
      _moodTimer = 1.6;
    });
  }

  void _randomizeRocket() {
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.colorMagic);
    setState(() {
      var next = RocketDesign.random(_rng);
      if (next == _design) {
        next = next.copyWith(
          noseIndex: (next.noseIndex + 1) % 10,
          bodyIndex: (next.bodyIndex + 3) % 10,
          finsIndex: (next.finsIndex + 5) % 10,
          fireIndex: (next.fireIndex + 7) % 10,
        );
      }
      _design = next;
      _bounceTimer = _bounceDuration;
      _colorFlashTimer = _flashDuration;
      _magicAuraIndex = (_magicAuraIndex % 5) + 1;
      _mood = AstronautMood.dancing;
      _moodTimer = 2.4;
    });
  }

  void _onRocketTap() {
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.hornToot);
    setState(() {
      _hornTimer = _hornDuration;
      _bounceTimer = _bounceDuration * 0.85;
      _mood = AstronautMood.giggling;
      _moodTimer = 1.5;
    });
  }

  void _onFlyPressed() {
    widget.soundManager.play(SoundEffect.launchBlast);
    Navigator.of(context).pop<RocketDesign>(_design);
  }

  void _onBackPressed() {
    Navigator.of(context).pop<RocketDesign>(_design);
  }

  String _labelFor(RocketPartArea area) {
    switch (area) {
      case RocketPartArea.nose:
        return 'NOSE';
      case RocketPartArea.body:
        return 'BODY';
      case RocketPartArea.fins:
        return 'FINS';
      case RocketPartArea.fire:
        return 'FIRE';
    }
  }

  IconData _iconFor(RocketPartArea area) {
    switch (area) {
      case RocketPartArea.nose:
        return Icons.change_history_rounded;
      case RocketPartArea.body:
        return Icons.rocket_rounded;
      case RocketPartArea.fins:
        return Icons.flight_rounded;
      case RocketPartArea.fire:
        return Icons.local_fire_department_rounded;
    }
  }

  Color _accentFor(RocketPartArea area) {
    switch (area) {
      case RocketPartArea.nose:
        return const Color(0xFFFF6E61);
      case RocketPartArea.body:
        return const Color(0xFF42B8FF);
      case RocketPartArea.fins:
        return const Color(0xFFB378FF);
      case RocketPartArea.fire:
        return const Color(0xFFFFAE33);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedOption = RocketDesignCatalog.optionAt(
      _selectedArea,
      _design.indexFor(_selectedArea),
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _onBackPressed();
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            // Starry indigo-to-purple workshop backdrop.
            Positioned.fill(
              child: CustomPaint(
                painter: _HangarBackdropPainter(elapsedTime: _elapsedTime),
              ),
            ),

            // Main vertical layout: Top bar gap + Live Rocket Stage + Controls Deck.
            Column(
              children: [
                // Reserve exact top safe-area + pinned 56px header height.
                SafeArea(
                  bottom: false,
                  child: const SizedBox(height: 58),
                ),

                // Center Live Rocket Stage.
                Expanded(
                  child: _buildLiveStage(selectedOption),
                ),

                // Bottom customization control deck (4 tabs + 5×2 grid + Fly button).
                _buildControlDeck(),
              ],
            ),

            // Pinned top bar (Back, Build Rocket badge, Surprise randomizer).
            Align(
              alignment: Alignment.topCenter,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: SizedBox(
                    height: 56,
                    child: _buildTopBar(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        // Back button returning current design.
        Semantics(
          button: true,
          label: 'Back',
          child: Material(
            color: const Color(0xFF28205C).withValues(alpha: 0.85),
            shape: const CircleBorder(
              side: BorderSide(color: Color(0x66FFFFFF), width: 2),
            ),
            child: InkWell(
              key: const ValueKey('btn-back-creator'),
              customBorder: const CircleBorder(),
              onTap: _onBackPressed,
              child: const SizedBox(
                width: 46,
                height: 46,
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // "Build Rocket" center pill badge.
        Expanded(
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF28205C).withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: const Color(0xFFFFD63B).withValues(alpha: 0.65),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_fix_high_rounded,
                      color: Color(0xFFFFE156),
                      size: 19,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Build Rocket',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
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
        const SizedBox(width: 8),

        // Surprise / Randomize button.
        Semantics(
          button: true,
          label: 'Surprise rocket',
          child: BouncyButton(
            key: const ValueKey('btn-random-rocket'),
            color: const Color(0xFFE048B8),
            shadowColor: const Color(0xFF8F2177),
            height: 46,
            width: 112,
            borderRadius: 23,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            onTap: _randomizeRocket,
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: Color(0xFFFFF3A1),
                    size: 20,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Surprise',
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
  }

  Widget _buildLiveStage(RocketPartOption selectedOption) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableH = constraints.maxHeight;
        final availableW = constraints.maxWidth;
        // Target ~1.45x on 430×880 while gracefully fitting shorter screens (400×720).
        final heightForRocket = math.max(120.0, availableH - 42.0);
        final baseScale = math.min(
          (heightForRocket / 245.0).clamp(0.88, 1.48),
          (availableW / 195.0).clamp(0.88, 1.48),
        );

        final bounceNorm = (_bounceTimer / _bounceDuration).clamp(0.0, 1.0);
        final bounceScale = bounceNorm > 0
            ? 1.0 + math.sin((1.0 - bounceNorm) * math.pi * 2.5) * 0.14 * bounceNorm
            : 1.0;

        final wiggle = _hornTimer > 0
            ? math.sin(_hornTimer * 38.0) * 0.14 * (_hornTimer / _hornDuration)
            : math.sin(_elapsedTime * 1.6) * 0.025;

        final bobOffsetY = math.sin(_elapsedTime * 2.8) * 6.5;

        return Column(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _onRocketTap,
                child: SizedBox(
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _RocketStagePainter(
                      design: _design,
                      mood: _mood,
                      elapsedTime: _elapsedTime,
                      scale: baseScale * bounceScale,
                      rotation: wiggle,
                      bobOffsetY: bobOffsetY,
                      magicAuraIndex: _magicAuraIndex,
                      colorFlashTimer: _colorFlashTimer,
                    ),
                  ),
                ),
              ),
            ),

            // Selected part name pill beneath the live rocket.
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF17133B).withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: _accentFor(_selectedArea).withValues(alpha: 0.75),
                    width: 1.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(selectedOption.primaryColorArgb),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      selectedOption.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildControlDeck() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF261D59).withValues(alpha: 0.94),
            const Color(0xFF16113A).withValues(alpha: 0.98),
          ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.24),
            width: 2.0,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 4 Big Area Selector Tabs.
              _buildAreaTabs(),
              const SizedBox(height: 10),

              // 10 Visual Prebuilt Option Tiles in a fixed 5×2 grid (zero scrolling).
              _buildOptionGrid(),
              const SizedBox(height: 12),

              // Giant pulsing green FLY MY ROCKET! button.
              BouncyButton(
                key: const ValueKey('btn-fly-custom-rocket'),
                color: const Color(0xFF28C76F),
                shadowColor: const Color(0xFF158448),
                height: 76,
                width: double.infinity,
                borderRadius: 28,
                highlight: true,
                onTap: _onFlyPressed,
                semanticLabel: 'Fly my rocket',
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.rocket_launch_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'FLY MY ROCKET!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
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
    );
  }

  Widget _buildAreaTabs() {
    return Row(
      children: [
        for (int i = 0; i < _areas.length; i++) ...[
          if (i > 0) const SizedBox(width: 7),
          Expanded(child: _buildAreaTab(_areas[i])),
        ],
      ],
    );
  }

  Widget _buildAreaTab(RocketPartArea area) {
    final isSelected = _selectedArea == area;
    final accent = _accentFor(area);

    return Semantics(
      button: true,
      selected: isSelected,
      label: _labelFor(area),
      child: GestureDetector(
        key: ValueKey('tab-area-${area.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _selectArea(area),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      accent,
                      HSLColor.fromColor(accent)
                          .withLightness(
                            (HSLColor.fromColor(accent).lightness - 0.14)
                                .clamp(0.0, 1.0),
                          )
                          .toColor(),
                    ],
                  )
                : LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF3A3175),
                      const Color(0xFF282158),
                    ],
                  ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFFFD63B)
                  : Colors.white.withValues(alpha: 0.22),
              width: isSelected ? 3.0 : 1.5,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFFFFD63B).withValues(alpha: 0.42),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _iconFor(area),
                color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.78),
                size: 21,
              ),
              const SizedBox(height: 1),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _labelFor(area),
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionGrid() {
    final selectedIdx = _design.indexFor(_selectedArea);
    final options = RocketDesignCatalog.optionsFor(_selectedArea);

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 8.0;
        final tileWidth = (constraints.maxWidth - gap * 4) / 5.0;
        final tileHeight = (tileWidth * 0.90).clamp(48.0, 64.0);

        Widget buildRow(int startIdx) {
          return Row(
            children: [
              for (int col = 0; col < 5; col++) ...[
                if (col > 0) const SizedBox(width: gap),
                Expanded(
                  child: SizedBox(
                    height: tileHeight,
                    child: _buildOptionTile(
                      option: options[startIdx + col],
                      isSelected: selectedIdx == (startIdx + col),
                    ),
                  ),
                ),
              ],
            ],
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            buildRow(0),
            const SizedBox(height: gap),
            buildRow(5),
          ],
        );
      },
    );
  }

  Widget _buildOptionTile({
    required RocketPartOption option,
    required bool isSelected,
  }) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: option.name,
      child: GestureDetector(
        key: ValueKey('option-${_selectedArea.name}-${option.index}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _selectOption(option.index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isSelected
                  ? [
                      const Color(0xFF5643A8),
                      const Color(0xFF3A297F),
                    ]
                  : [
                      const Color(0xFF312866),
                      const Color(0xFF211A4D),
                    ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFFFD63B)
                  : Colors.white.withValues(alpha: 0.20),
              width: isSelected ? 3.0 : 1.5,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFFFFD63B).withValues(alpha: 0.55),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: CustomPaint(
                    painter: _PartThumbnailPainter(
                      area: _selectedArea,
                      index: option.index,
                      elapsedTime: _elapsedTime,
                    ),
                  ),
                ),
              ),
              if (isSelected)
                Positioned(
                  right: 3,
                  top: 3,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFD63B),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.star_rounded,
                      color: Color(0xFF2E1F63),
                      size: 11,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HangarBackdropPainter extends CustomPainter {
  _HangarBackdropPainter({required this.elapsedTime});

  final double elapsedTime;

  static const List<(double, double, double, double)> _stars =
      <(double, double, double, double)>[
    (0.08, 0.09, 2.6, 0.4),
    (0.22, 0.14, 1.8, 1.8),
    (0.36, 0.06, 2.2, 2.9),
    (0.58, 0.08, 2.0, 0.9),
    (0.76, 0.11, 2.8, 3.5),
    (0.91, 0.07, 1.9, 2.1),
    (0.12, 0.24, 3.0, 1.2),
    (0.84, 0.22, 2.6, 4.1),
    (0.05, 0.38, 2.1, 2.5),
    (0.93, 0.34, 2.4, 0.3),
    (0.17, 0.47, 1.9, 3.8),
    (0.82, 0.45, 2.0, 1.5),
    (0.29, 0.28, 1.6, 4.6),
    (0.71, 0.27, 1.7, 2.0),
    (0.45, 0.19, 1.5, 0.7),
    (0.62, 0.35, 1.6, 3.1),
    (0.14, 0.18, 1.4, 5.1),
    (0.89, 0.16, 1.5, 1.0),
    (0.26, 0.41, 2.3, 0.6),
    (0.74, 0.39, 2.4, 2.7),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0E1338),
            Color(0xFF211858),
            Color(0xFF3E2274),
            Color(0xFF261852),
          ],
          stops: [0.0, 0.38, 0.72, 1.0],
        ).createShader(rect),
    );

    // Subtle decorative hangar arch rings.
    final archPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final spotlightCenter = Offset(size.width * 0.5, size.height * 0.34);
    canvas.drawCircle(spotlightCenter, size.width * 0.44, archPaint);
    canvas.drawCircle(spotlightCenter, size.width * 0.60, archPaint);

    // Twinkling workshop stars & a few tiny 5-point sparkle stars.
    for (int i = 0; i < _stars.length; i++) {
      final (fx, fy, r, phase) = _stars[i];
      final tw = 0.42 + 0.58 * (0.5 + 0.5 * math.sin(elapsedTime * 2.6 + phase));
      final pt = Offset(size.width * fx, size.height * fy);
      if (i % 5 == 0) {
        canvas.save();
        canvas.translate(pt.dx, pt.dy);
        canvas.rotate(math.sin(elapsedTime + phase) * 0.25);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: r * 2.4 * (0.8 + 0.2 * tw),
          innerRadius: r * 1.05 * (0.8 + 0.2 * tw),
          paint: Paint()
            ..color = const Color(0xFFFFF2A6).withValues(alpha: 0.85 * tw),
        );
        canvas.restore();
      } else {
        canvas.drawCircle(
          pt,
          r,
          Paint()..color = Colors.white.withValues(alpha: 0.8 * tw),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HangarBackdropPainter oldDelegate) =>
      oldDelegate.elapsedTime != elapsedTime;
}

class _RocketStagePainter extends CustomPainter {
  _RocketStagePainter({
    required this.design,
    required this.mood,
    required this.elapsedTime,
    required this.scale,
    required this.rotation,
    required this.bobOffsetY,
    required this.magicAuraIndex,
    required this.colorFlashTimer,
  });

  final RocketDesign design;
  final AstronautMood mood;
  final double elapsedTime;
  final double scale;
  final double rotation;
  final double bobOffsetY;
  final int magicAuraIndex;
  final double colorFlashTimer;

  @override
  void paint(Canvas canvas, Size size) {
    // Place rocket center slightly above vertical midpoint so flame has ample room.
    final center = Offset(size.width * 0.5, size.height * 0.46);
    final spotRadius = math.min(size.width, size.height) * 0.42;

    // Glowing spotlight halo behind the rocket.
    canvas.drawCircle(
      center,
      spotRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF7D62FF).withValues(alpha: 0.52),
            const Color(0xFF47C5FF).withValues(alpha: 0.16),
            Colors.transparent,
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: spotRadius)),
    );

    // Subtle crisp hangar ring halo.
    canvas.drawCircle(
      center,
      spotRadius * 0.72,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.10)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Soft glowing floor shadow ellipse below the rocket.
    final shadowScale = 1.0 - (bobOffsetY / 60.0);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, size.height * 0.90),
        width: 96.0 * scale * shadowScale * 0.8,
        height: 16.0,
      ),
      Paint()
        ..color = const Color(0xFF8BE5FF).withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Live animated custom rocket.
    canvas.save();
    canvas.translate(center.dx, center.dy + bobOffsetY);
    canvas.rotate(rotation);
    canvas.scale(scale);
    CustomRocketRenderer.paintRocket(
      canvas,
      design: design,
      mood: mood,
      elapsedTime: elapsedTime,
      showFlame: true,
      turbo: false,
      gentleFlame: false,
      magicAuraIndex: magicAuraIndex,
      colorFlashTimer: colorFlashTimer,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RocketStagePainter oldDelegate) => true;
}

class _PartThumbnailPainter extends CustomPainter {
  _PartThumbnailPainter({
    required this.area,
    required this.index,
    required this.elapsedTime,
  });

  final RocketPartArea area;
  final int index;
  final double elapsedTime;

  @override
  void paint(Canvas canvas, Size size) {
    CustomRocketRenderer.paintPartThumbnail(
      canvas,
      size,
      area: area,
      index: index,
      elapsedTime: elapsedTime,
    );
  }

  @override
  bool shouldRepaint(covariant _PartThumbnailPainter oldDelegate) =>
      oldDelegate.area != area ||
      oldDelegate.index != index ||
      oldDelegate.elapsedTime != elapsedTime;
}
