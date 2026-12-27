import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/sound_manager.dart';
import '../../../core/widgets/bouncy_button.dart';
import '../models/plane_design.dart';
import '../painters/custom_plane_renderer.dart';

/// Toddler-friendly 4-area airplane customization Hangar screen.
///
/// Features a live 60fps animated custom plane cruising through a sunny blue
/// sky with drifting clouds, spinning propeller, waving pilot, animated trail
/// preview, tap-to-honk bounce + sparkle burst, 4 big area tabs (BODY, WINGS,
/// PILOT, TRAIL), a fixed non-scrolling 5×2 grid showing all 10 options per
/// area, a Surprise randomizer button, and a giant pulsing green
/// "FLY MY PLANE!" button that pops the chosen [PlaneDesign].
class PlaneCreatorScreen extends StatefulWidget {
  const PlaneCreatorScreen({
    super.key,
    required this.initialDesign,
    required this.soundManager,
  });

  final PlaneDesign initialDesign;
  final SoundManager soundManager;

  @override
  State<PlaneCreatorScreen> createState() => _PlaneCreatorScreenState();
}

class _StageSparkle {
  _StageSparkle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
    required this.color,
    required this.rotation,
  });

  double x;
  double y;
  double vx;
  double vy;
  double radius;
  Color color;
  double rotation;
  double life = 1.0;
}

class _PlaneCreatorScreenState extends State<PlaneCreatorScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final math.Random _rng = math.Random();
  final List<_StageSparkle> _sparkles = <_StageSparkle>[];

  late PlaneDesign _design;
  PlanePartArea _selectedArea = PlanePartArea.body;

  Duration _lastTick = Duration.zero;
  double _elapsedTime = 0.0;
  double _propellerAngle = 0.0;
  double _honkBounce = 0.0;
  double _sparkleRingTimer = 0.0;

  static const double _sparkleRingDuration = 0.58;

  static const List<PlanePartArea> _areas = <PlanePartArea>[
    PlanePartArea.body,
    PlanePartArea.wings,
    PlanePartArea.pilot,
    PlanePartArea.trail,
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
    _propellerAngle += dt * (18.0 + _honkBounce * 16.0);

    if (_honkBounce > 0) {
      _honkBounce = math.max(0.0, _honkBounce - dt * 1.9);
    }
    if (_sparkleRingTimer > 0) {
      _sparkleRingTimer = math.max(0.0, _sparkleRingTimer - dt);
    }

    for (int i = _sparkles.length - 1; i >= 0; i--) {
      final s = _sparkles[i];
      s.x += s.vx * dt;
      s.y += s.vy * dt;
      s.vy += 42.0 * dt;
      s.rotation += dt * 4.5;
      s.life -= dt * 1.25;
      if (s.life <= 0) {
        _sparkles.removeAt(i);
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

  void _spawnSparkles({int count = 14}) {
    const colors = <Color>[
      Color(0xFFFFE156),
      Color(0xFFFFFFFF),
      Color(0xFFFF85C8),
      Color(0xFF56E6FF),
      Color(0xFF69F0AE),
    ];
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * math.pi * 2;
      final speed = 52.0 + _rng.nextDouble() * 98.0;
      _sparkles.add(
        _StageSparkle(
          x: (_rng.nextDouble() - 0.5) * 76.0,
          y: (_rng.nextDouble() - 0.5) * 34.0,
          vx: math.cos(angle) * speed,
          vy: math.sin(angle) * speed - 22.0,
          radius: 5.5 + _rng.nextDouble() * 6.5,
          color: colors[i % colors.length],
          rotation: _rng.nextDouble() * math.pi * 2,
        ),
      );
    }
    if (_sparkles.length > 48) {
      _sparkles.removeRange(0, _sparkles.length - 48);
    }
  }

  void _selectArea(PlanePartArea area) {
    if (_selectedArea == area) return;
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.starChime);
    setState(() {
      _selectedArea = area;
      _honkBounce = math.max(_honkBounce, 0.35);
    });
  }

  void _selectOption(int index) {
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.starChime);
    setState(() {
      _design = _design.withPart(_selectedArea, index);
      _honkBounce = math.max(_honkBounce, 0.55);
      _sparkleRingTimer = _sparkleRingDuration;
    });
  }

  void _randomizePlane() {
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.colorMagic);
    setState(() {
      var next = PlaneDesign.random(_rng);
      if (next == _design) {
        next = next.copyWith(
          bodyIndex: (next.bodyIndex + 1) % 10,
          wingsIndex: (next.wingsIndex + 3) % 10,
          pilotIndex: (next.pilotIndex + 5) % 10,
          trailIndex: (next.trailIndex + 7) % 10,
        );
      }
      _design = next;
      _honkBounce = 0.85;
      _sparkleRingTimer = _sparkleRingDuration;
      _spawnSparkles(count: 14);
    });
  }

  void _onStageTap() {
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.planeLoop);
    setState(() {
      _honkBounce = 1.0;
      _sparkleRingTimer = _sparkleRingDuration;
      _spawnSparkles(count: 16);
    });
  }

  void _onFlyPressed() {
    widget.soundManager.play(SoundEffect.landingFanfare);
    Navigator.of(context).pop<PlaneDesign>(_design);
  }

  void _onBackPressed() {
    Navigator.of(context).pop<PlaneDesign>(null);
  }

  String _labelFor(PlanePartArea area) {
    switch (area) {
      case PlanePartArea.body:
        return 'BODY';
      case PlanePartArea.wings:
        return 'WINGS';
      case PlanePartArea.pilot:
        return 'PILOT';
      case PlanePartArea.trail:
        return 'TRAIL';
    }
  }

  IconData _iconFor(PlanePartArea area) {
    switch (area) {
      case PlanePartArea.body:
        return Icons.flight_rounded;
      case PlanePartArea.wings:
        return Icons.air_rounded;
      case PlanePartArea.pilot:
        return Icons.pets_rounded;
      case PlanePartArea.trail:
        return Icons.auto_awesome_rounded;
    }
  }

  Color _accentFor(PlanePartArea area) {
    switch (area) {
      case PlanePartArea.body:
        return const Color(0xFFFF6E4E);
      case PlanePartArea.wings:
        return const Color(0xFF289EF5);
      case PlanePartArea.pilot:
        return const Color(0xFFFFB72B);
      case PlanePartArea.trail:
        return const Color(0xFFB378FF);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedOption = PlaneDesignCatalog.optionAt(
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
            // Sunny blue sky & drifting fluffy clouds backdrop.
            Positioned.fill(
              child: CustomPaint(
                painter: _SkyBackdropPainter(elapsedTime: _elapsedTime),
              ),
            ),

            // Main vertical layout: Top bar spacer + Live Stage + Control Deck.
            Column(
              children: [
                const SafeArea(
                  bottom: false,
                  child: SizedBox(height: 58),
                ),

                // Live animated flying plane stage.
                Expanded(
                  child: _buildLiveStage(selectedOption),
                ),

                // Bottom customization panel (4 tabs + 5×2 grid + FLY MY PLANE!).
                _buildControlDeck(),
              ],
            ),

            // Pinned top bar (Back, Build Plane pill, Surprise randomizer).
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
        // Back circle button popping null.
        Semantics(
          button: true,
          label: 'Back',
          child: Material(
            color: const Color(0xFF123F73).withValues(alpha: 0.85),
            shape: const CircleBorder(
              side: BorderSide(color: Color(0x80FFFFFF), width: 2),
            ),
            child: InkWell(
              key: const Key('btn-back-plane-creator'),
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

        // Center "Build Plane" pill badge wrapped in FittedBox.
        Expanded(
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF123F73).withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: const Color(0xFFFFE156).withValues(alpha: 0.84),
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
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.flight_takeoff_rounded,
                      color: Color(0xFFFFE156),
                      size: 19,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Build Plane',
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

        // Surprise BouncyButton with explicit width inside Row.
        Semantics(
          button: true,
          label: 'Surprise plane',
          child: BouncyButton(
            key: const Key('btn-random-plane'),
            color: const Color(0xFFE048B8),
            shadowColor: const Color(0xFF8F2177),
            height: 44,
            width: 112,
            borderRadius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            onTap: _randomizePlane,
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.casino_rounded,
                    color: Color(0xFFFFF3A1),
                    size: 19,
                  ),
                  SizedBox(width: 5),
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

  Widget _buildLiveStage(PlanePartOption selectedOption) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableW = constraints.maxWidth;
        final availableH = constraints.maxHeight;

        // Comfortably scale live custom plane (~1.32x on 430x880, safe on 400x720).
        final widthScale = (availableW - 24.0) / 292.0;
        final heightScale = math.max(92.0, availableH - 48.0) / 138.0;
        final planeScale = math.min(widthScale, heightScale).clamp(1.0, 1.35);

        final honkSquash = math.sin(_honkBounce * math.pi).clamp(0.0, 1.0);
        final pitchAngle =
            math.sin(_elapsedTime * 2.1) * 0.065 - honkSquash * 0.08;

        return Column(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _onStageTap,
                child: SizedBox(
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _PlaneStagePainter(
                      design: _design,
                      elapsedTime: _elapsedTime,
                      scale: planeScale,
                      pitchAngle: pitchAngle,
                      propellerAngle: _propellerAngle,
                      honkSquash: honkSquash,
                      sparkleRingNorm:
                          (_sparkleRingTimer / _sparkleRingDuration)
                              .clamp(0.0, 1.0),
                      sparkles: _sparkles,
                    ),
                  ),
                ),
              ),
            ),

            // Selected option name pill at bottom of stage (wrapped in FittedBox).
            Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 16, right: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF123F73).withValues(alpha: 0.86),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: _accentFor(_selectedArea).withValues(alpha: 0.90),
                    width: 1.8,
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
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
            const Color(0xFF174F8A).withValues(alpha: 0.96),
            const Color(0xFF0C2D57).withValues(alpha: 0.98),
          ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(
            color: const Color(0xFF8BE5FF).withValues(alpha: 0.48),
            width: 2.2,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, -5),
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
              // 4 area tabs.
              _buildAreaTabs(),
              const SizedBox(height: 10),

              // Non-scrolling 5x2 grid showing all 10 options.
              _buildOptionGrid(),
              const SizedBox(height: 12),

              // Giant pulsing green FLY MY PLANE! button.
              BouncyButton(
                key: const Key('btn-fly-custom-plane'),
                color: const Color(0xFF28C76F),
                shadowColor: const Color(0xFF158448),
                height: 76,
                width: double.infinity,
                borderRadius: 28,
                highlight: true,
                onTap: _onFlyPressed,
                semanticLabel: 'Fly my plane',
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.flight_takeoff_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'FLY MY PLANE!',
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

  Widget _buildAreaTab(PlanePartArea area) {
    final isSelected = _selectedArea == area;
    final accent = _accentFor(area);

    return Semantics(
      button: true,
      selected: isSelected,
      label: _labelFor(area),
      child: GestureDetector(
        key: Key('tab-plane-${area.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _selectArea(area),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 50,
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
                : const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF2166A6),
                      Color(0xFF15477A),
                    ],
                  ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFFFD63B)
                  : Colors.white.withValues(alpha: 0.25),
              width: isSelected ? 3.0 : 1.5,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFFFFD63B).withValues(alpha: 0.44),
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
                color: isSelected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.80),
                size: 20,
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
                          : Colors.white.withValues(alpha: 0.88),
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
    final options = PlaneDesignCatalog.optionsFor(_selectedArea);

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 8.0;
        final tileWidth = (constraints.maxWidth - gap * 4) / 5.0;
        final tileHeight = (tileWidth * 0.88).clamp(48.0, 62.0);

        Widget buildRow(int startIdx) {
          return Row(
            children: [
              for (int col = 0; col < 5; col++) ...[
                if (col > 0) const SizedBox(width: gap),
                Expanded(
                  child: SizedBox(
                    height: tileHeight,
                    child: _buildOptionTile(
                      index: startIdx + col,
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
    required int index,
    required PlanePartOption option,
    required bool isSelected,
  }) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: option.name,
      child: GestureDetector(
        key: ValueKey('option-plane-${_selectedArea.name}-$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _selectOption(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isSelected
                  ? const [
                      Color(0xFF338CD1),
                      Color(0xFF1E5D94),
                    ]
                  : const [
                      Color(0xFF1D5A91),
                      Color(0xFF133E6B),
                    ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFFFD63B)
                  : Colors.white.withValues(alpha: 0.24),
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
                      color: Colors.black.withValues(alpha: 0.20),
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
                    painter: _PlanePartThumbnailPainter(
                      area: _selectedArea,
                      index: index,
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
                    width: 15,
                    height: 15,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFD63B),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Color(0xFF123F73),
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

class _SkyBackdropPainter extends CustomPainter {
  _SkyBackdropPainter({required this.elapsedTime});

  final double elapsedTime;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Bright sunny blue sky gradient.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1F8EF0),
            Color(0xFF56C3FA),
            Color(0xFFB3EBFF),
            Color(0xFFE7F9FF),
            Color(0xFF66B7F0),
          ],
          stops: <double>[0.0, 0.28, 0.52, 0.68, 1.0],
        ).createShader(rect),
    );

    // Warm cheerful sun with spinning rays.
    final sunCenter = Offset(size.width * 0.82, size.height * 0.16);
    canvas.drawCircle(
      sunCenter,
      78,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF7A8).withValues(alpha: 0.72),
            const Color(0xFFFFDC5E).withValues(alpha: 0.22),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: 78)),
    );
    canvas.save();
    canvas.translate(sunCenter.dx, sunCenter.dy);
    canvas.rotate(elapsedTime * 0.22);
    final rayPaint = Paint()
      ..color = const Color(0xFFFFF3A1).withValues(alpha: 0.45)
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 8; i++) {
      final a = i * (math.pi / 4);
      canvas.drawLine(
        Offset(math.cos(a) * 32, math.sin(a) * 32),
        Offset(math.cos(a) * 50, math.sin(a) * 50),
        rayPaint,
      );
    }
    canvas.restore();
    canvas.drawCircle(sunCenter, 26, Paint()..color = const Color(0xFFFFE156));
    canvas.drawCircle(
      sunCenter.translate(-6, -6),
      10,
      Paint()..color = const Color(0xFFFFF8C4).withValues(alpha: 0.78),
    );

    // Drifting fluffy clouds gliding smoothly right-to-left for forward flying motion!
    final span1 = size.width + 160;
    final cx1 = span1 - ((size.width * 0.22 + elapsedTime * 22.0) % span1) - 80;
    _drawCloud(canvas, Offset(cx1, size.height * 0.18), 0.96);

    final span2 = size.width + 180;
    final cx2 = span2 - ((size.width * 0.68 + elapsedTime * 15.0) % span2) - 90;
    _drawCloud(canvas, Offset(cx2, size.height * 0.28), 0.78);

    final span3 = size.width + 150;
    final cx3 = span3 - ((size.width * 0.44 + elapsedTime * 30.0) % span3) - 75;
    _drawCloud(canvas, Offset(cx3, size.height * 0.41), 0.88);
  }

  void _drawCloud(Canvas canvas, Offset center, double scale) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    final puff = Paint()..color = Colors.white.withValues(alpha: 0.94);
    final shade = Paint()..color = const Color(0xFFD6F2FF).withValues(alpha: 0.75);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-38, 2, 76, 18),
        const Radius.circular(10),
      ),
      shade,
    );
    canvas.drawCircle(const Offset(-22, 2), 15, puff);
    canvas.drawCircle(const Offset(-2, -10), 21, puff);
    canvas.drawCircle(const Offset(20, -2), 16, puff);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SkyBackdropPainter oldDelegate) =>
      oldDelegate.elapsedTime != elapsedTime;
}

class _PlaneStagePainter extends CustomPainter {
  _PlaneStagePainter({
    required this.design,
    required this.elapsedTime,
    required this.scale,
    required this.pitchAngle,
    required this.propellerAngle,
    required this.honkSquash,
    required this.sparkleRingNorm,
    required this.sparkles,
  });

  final PlaneDesign design;
  final double elapsedTime;
  final double scale;
  final double pitchAngle;
  final double propellerAngle;
  final double honkSquash;
  final double sparkleRingNorm;
  final List<_StageSparkle> sparkles;

  @override
  void paint(Canvas canvas, Size size) {
    // Position plane slightly right of center so trail preview glides cleanly behind tail!
    final bobY = math.sin(elapsedTime * 2.5) * 6.0;
    final center = Offset(size.width * 0.59, size.height * 0.53 + bobY);

    // Subtle animated breeze streaks rushing past the plane.
    final windPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.42)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (int w = 0; w < 4; w++) {
      final span = size.width + 120;
      final wx = span - ((elapsedTime * (72.0 + w * 18.0) + w * 110.0) % span) - 60;
      final wy = size.height * (0.18 + w * 0.21);
      canvas.drawLine(Offset(wx, wy), Offset(wx + 28 + w * 6, wy), windPaint);
    }

    // Soft sunlit air halo behind the live customized plane.
    final haloR = math.min(size.width * 0.40, size.height * 0.50);
    canvas.drawCircle(
      center,
      haloR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.44),
            const Color(0xFF9BE7FF).withValues(alpha: 0.15),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: haloR)),
    );

    // Live animated custom airplane!
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    CustomPlaneRenderer.paintPlane(
      canvas,
      design: design,
      elapsedTime: elapsedTime,
      pitchAngle: pitchAngle,
      propellerAngle: propellerAngle,
      honkSquash: honkSquash,
      isTurbo: honkSquash > 0.22,
      headlightOn: false,
      showTrailPreview: true,
    );
    canvas.restore();

    // Cheerful bursting sparkles on tap / Surprise!
    for (final s in sparkles) {
      final a = s.life.clamp(0.0, 1.0);
      final pt = center.translate(s.x, s.y);
      canvas.save();
      canvas.translate(pt.dx, pt.dy);
      canvas.rotate(s.rotation);
      CustomPlaneRenderer.drawStarShape(
        canvas,
        outerRadius: s.radius * a,
        innerRadius: s.radius * 0.45 * a,
        paint: Paint()..color = s.color.withValues(alpha: a),
      );
      canvas.restore();
    }

    // Expanding joyful golden star ring on option change / tap / Surprise!
    if (sparkleRingNorm > 0) {
      final inv = 1.0 - sparkleRingNorm;
      final r = 60.0 + inv * 88.0;
      for (int i = 0; i < 6; i++) {
        final ang = i * (math.pi / 3) + inv * 0.85;
        final pt =
            center.translate(math.cos(ang) * r, math.sin(ang) * r * 0.58);
        canvas.save();
        canvas.translate(pt.dx, pt.dy);
        canvas.rotate(inv * 2.5 + i);
        CustomPlaneRenderer.drawStarShape(
          canvas,
          outerRadius: 11.5 * sparkleRingNorm,
          innerRadius: 5.2 * sparkleRingNorm,
          paint: Paint()
            ..color = const Color(0xFFFFE156).withValues(alpha: sparkleRingNorm),
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PlaneStagePainter oldDelegate) => true;
}

class _PlanePartThumbnailPainter extends CustomPainter {
  _PlanePartThumbnailPainter({
    required this.area,
    required this.index,
    required this.elapsedTime,
  });

  final PlanePartArea area;
  final int index;
  final double elapsedTime;

  @override
  void paint(Canvas canvas, Size size) {
    CustomPlaneRenderer.paintPartThumbnail(
      canvas,
      size,
      area: area,
      index: index,
      elapsedTime: elapsedTime,
    );
  }

  @override
  bool shouldRepaint(covariant _PlanePartThumbnailPainter oldDelegate) =>
      oldDelegate.area != area ||
      oldDelegate.index != index ||
      oldDelegate.elapsedTime != elapsedTime;
}
