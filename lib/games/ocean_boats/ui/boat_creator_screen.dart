import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/sound_manager.dart';
import '../../../core/widgets/bouncy_button.dart';
import '../../rocket_adventure/painters/world_objects_painter.dart';
import '../models/boat_design.dart';
import '../painters/custom_boat_renderer.dart';

/// Toddler-friendly 4-area boat customization Shipyard screen.
///
/// Features a live 60fps animated custom boat bobbing on rolling turquoise
/// waves with trailing wake preview, a tap-to-honk horn + bubble burst, 4 big
/// area tabs (Hull, Sail, Captain, Splash), a fixed non-scrolling 5×2 grid
/// showing all 10 options per area, a Surprise randomizer button, and a giant
/// pulsing green "SAIL MY BOAT!" button that pops the chosen [BoatDesign].
class BoatCreatorScreen extends StatefulWidget {
  const BoatCreatorScreen({
    super.key,
    required this.initialDesign,
    required this.soundManager,
  });

  final BoatDesign initialDesign;
  final SoundManager soundManager;

  @override
  State<BoatCreatorScreen> createState() => _BoatCreatorScreenState();
}

class _StageBubble {
  _StageBubble({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
    required this.color,
  });

  double x;
  double y;
  double vx;
  double vy;
  double radius;
  Color color;
  double life = 1.0;
}

class _BoatCreatorScreenState extends State<BoatCreatorScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final math.Random _rng = math.Random();
  final List<_StageBubble> _bubbles = <_StageBubble>[];

  late BoatDesign _design;
  BoatPartArea _selectedArea = BoatPartArea.hull;

  Duration _lastTick = Duration.zero;
  double _elapsedTime = 0.0;
  double _hornBounce = 0.0;
  double _sparkleTimer = 0.0;

  static const double _sparkleDuration = 0.58;

  static const List<BoatPartArea> _areas = <BoatPartArea>[
    BoatPartArea.hull,
    BoatPartArea.sail,
    BoatPartArea.captain,
    BoatPartArea.wake,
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

    if (_hornBounce > 0) {
      _hornBounce = math.max(0.0, _hornBounce - dt * 1.9);
    }
    if (_sparkleTimer > 0) {
      _sparkleTimer = math.max(0.0, _sparkleTimer - dt);
    }

    for (int i = _bubbles.length - 1; i >= 0; i--) {
      final b = _bubbles[i];
      b.x += b.vx * dt;
      b.y += b.vy * dt;
      b.vy -= 24.0 * dt;
      b.life -= dt * 1.1;
      if (b.life <= 0) {
        _bubbles.removeAt(i);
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

  void _spawnBubbles({int count = 12}) {
    const bubbleColors = <Color>[
      Color(0xFFB0F2FF),
      Color(0xFFFFFFFF),
      Color(0xFFFFB2EE),
      Color(0xFFFFF3A1),
      Color(0xFF7CE8FF),
    ];
    for (int i = 0; i < count; i++) {
      final angle = -math.pi * 0.15 - _rng.nextDouble() * math.pi * 0.70;
      final speed = 48.0 + _rng.nextDouble() * 96.0;
      _bubbles.add(
        _StageBubble(
          x: (_rng.nextDouble() - 0.5) * 90.0,
          y: -14.0 + (_rng.nextDouble() - 0.5) * 30.0,
          vx: math.cos(angle) * speed,
          vy: math.sin(angle) * speed - 18.0,
          radius: 5.5 + _rng.nextDouble() * 8.5,
          color: bubbleColors[i % bubbleColors.length],
        ),
      );
    }
    if (_bubbles.length > 42) {
      _bubbles.removeRange(0, _bubbles.length - 42);
    }
  }

  void _selectArea(BoatPartArea area) {
    if (_selectedArea == area) return;
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.starChime);
    setState(() {
      _selectedArea = area;
      _hornBounce = math.max(_hornBounce, 0.35);
    });
  }

  void _selectOption(int index) {
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.starChime);
    setState(() {
      _design = _design.withPart(_selectedArea, index);
      _hornBounce = math.max(_hornBounce, 0.55);
      _sparkleTimer = _sparkleDuration;
    });
  }

  void _randomizeBoat() {
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.colorMagic);
    setState(() {
      var next = BoatDesign.random(_rng);
      if (next == _design) {
        next = next.copyWith(
          hullIndex: (next.hullIndex + 1) % 10,
          sailIndex: (next.sailIndex + 3) % 10,
          captainIndex: (next.captainIndex + 5) % 10,
          wakeIndex: (next.wakeIndex + 7) % 10,
        );
      }
      _design = next;
      _hornBounce = 0.85;
      _sparkleTimer = _sparkleDuration;
      _spawnBubbles(count: 10);
    });
  }

  void _onStageTap() {
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.boatHorn);
    setState(() {
      _hornBounce = 1.0;
      _spawnBubbles(count: 14);
    });
  }

  void _onSailPressed() {
    widget.soundManager.play(SoundEffect.landingFanfare);
    Navigator.of(context).pop<BoatDesign>(_design);
  }

  void _onBackPressed() {
    Navigator.of(context).pop<BoatDesign>(null);
  }

  String _labelFor(BoatPartArea area) {
    switch (area) {
      case BoatPartArea.hull:
        return 'HULL';
      case BoatPartArea.sail:
        return 'SAIL';
      case BoatPartArea.captain:
        return 'CAPTAIN';
      case BoatPartArea.wake:
        return 'SPLASH';
    }
  }

  IconData _iconFor(BoatPartArea area) {
    switch (area) {
      case BoatPartArea.hull:
        return Icons.directions_boat_rounded;
      case BoatPartArea.sail:
        return Icons.sailing_rounded;
      case BoatPartArea.captain:
        return Icons.pets_rounded;
      case BoatPartArea.wake:
        return Icons.water_drop_rounded;
    }
  }

  Color _accentFor(BoatPartArea area) {
    switch (area) {
      case BoatPartArea.hull:
        return const Color(0xFFFF6E4E);
      case BoatPartArea.sail:
        return const Color(0xFF26B8FF);
      case BoatPartArea.captain:
        return const Color(0xFFFFB72B);
      case BoatPartArea.wake:
        return const Color(0xFFB378FF);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedOption = BoatDesignCatalog.optionAt(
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
            // Sunny tropical harbor sky backdrop.
            Positioned.fill(
              child: CustomPaint(
                painter: _HarborBackdropPainter(elapsedTime: _elapsedTime),
              ),
            ),

            // Main vertical layout: Top bar spacer + Live Stage + Control Deck.
            Column(
              children: [
                const SafeArea(
                  bottom: false,
                  child: SizedBox(height: 58),
                ),

                // Live animated ocean boat stage.
                Expanded(
                  child: _buildLiveStage(selectedOption),
                ),

                // Bottom customization panel (4 tabs + 5×2 grid + SAIL MY BOAT!).
                _buildControlDeck(),
              ],
            ),

            // Pinned top bar (Back, Build Boat pill, Surprise randomizer).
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
        // Back button popping null.
        Semantics(
          button: true,
          label: 'Back',
          child: Material(
            color: const Color(0xFF0E3B66).withValues(alpha: 0.85),
            shape: const CircleBorder(
              side: BorderSide(color: Color(0x80FFFFFF), width: 2),
            ),
            child: InkWell(
              key: const ValueKey('btn-back-boat-creator'),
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

        // Center "Build Boat" pill badge.
        Expanded(
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF0E3B66).withValues(alpha: 0.84),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: const Color(0xFFFFE156).withValues(alpha: 0.82),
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
                      Icons.sailing_rounded,
                      color: Color(0xFFFFE156),
                      size: 19,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Build Boat',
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

        // Surprise button with explicit width inside Row.
        Semantics(
          button: true,
          label: 'Surprise boat',
          child: BouncyButton(
            key: const ValueKey('btn-random-boat'),
            color: const Color(0xFFE048B8),
            shadowColor: const Color(0xFF8F2177),
            height: 44,
            width: 112,
            borderRadius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            onTap: _randomizeBoat,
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

  Widget _buildLiveStage(BoatPartOption selectedOption) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableW = constraints.maxWidth;
        final availableH = constraints.maxHeight;

        // Comfortably scale live custom boat (~1.35x on 430x880, safe on 400x720).
        final widthScale = (availableW - 24.0) / 290.0;
        final heightScale = math.max(96.0, availableH - 52.0) / 145.0;
        final boatScale = math.min(widthScale, heightScale).clamp(1.0, 1.38);

        final hornSquash = math.sin(_hornBounce * math.pi).clamp(0.0, 1.0);
        final waveRockAngle = math.sin(_elapsedTime * 2.2) * 0.055;

        return Column(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _onStageTap,
                child: SizedBox(
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _BoatStagePainter(
                      design: _design,
                      elapsedTime: _elapsedTime,
                      scale: boatScale,
                      waveRockAngle: waveRockAngle,
                      hornSquash: hornSquash,
                      sparkleNorm:
                          (_sparkleTimer / _sparkleDuration).clamp(0.0, 1.0),
                      bubbles: _bubbles,
                    ),
                  ),
                ),
              ),
            ),

            // Selected part name pill at bottom of stage.
            Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 16, right: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E3B66).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: _accentFor(_selectedArea).withValues(alpha: 0.88),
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
            const Color(0xFF0F4C75).withValues(alpha: 0.96),
            const Color(0xFF092847).withValues(alpha: 0.98),
          ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(
            color: const Color(0xFF7CE8FF).withValues(alpha: 0.45),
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

              // Giant pulsing green SAIL MY BOAT! button.
              BouncyButton(
                key: const ValueKey('btn-sail-custom-boat'),
                color: const Color(0xFF28C76F),
                shadowColor: const Color(0xFF158448),
                height: 76,
                width: double.infinity,
                borderRadius: 28,
                highlight: true,
                onTap: _onSailPressed,
                semanticLabel: 'Sail my boat',
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.sailing_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'SAIL MY BOAT!',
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

  Widget _buildAreaTab(BoatPartArea area) {
    final isSelected = _selectedArea == area;
    final accent = _accentFor(area);

    return Semantics(
      button: true,
      selected: isSelected,
      label: _labelFor(area),
      child: GestureDetector(
        key: ValueKey('tab-boat-${area.name}'),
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
                      Color(0xFF1D628C),
                      Color(0xFF134569),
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
    final options = BoatDesignCatalog.optionsFor(_selectedArea);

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
    required BoatPartOption option,
    required bool isSelected,
  }) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: option.name,
      child: GestureDetector(
        key: ValueKey('option-boat-${_selectedArea.name}-$index'),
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
                      Color(0xFF2B82B5),
                      Color(0xFF1A5882),
                    ]
                  : const [
                      Color(0xFF185178),
                      Color(0xFF103857),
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
                    painter: _BoatPartThumbnailPainter(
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
                      color: Color(0xFF0E3B66),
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

class _HarborBackdropPainter extends CustomPainter {
  _HarborBackdropPainter({required this.elapsedTime});

  final double elapsedTime;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Bright sunny ocean sky gradient.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1F92E8),
            Color(0xFF56C8F8),
            Color(0xFFB5EEFF),
            Color(0xFFFFF3C8),
            Color(0xFF1CAAD6),
          ],
          stops: <double>[0.0, 0.25, 0.45, 0.56, 1.0],
        ).createShader(rect),
    );

    // Warm glowing tropical sun with gentle spinning rays.
    final sunCenter = Offset(size.width * 0.80, size.height * 0.16);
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
    canvas.rotate(elapsedTime * 0.18);
    final rayPaint = Paint()
      ..color = const Color(0xFFFFF3A1).withValues(alpha: 0.42)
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
      Paint()..color = const Color(0xFFFFF8C4).withValues(alpha: 0.75),
    );

    // Puffy animated drifting clouds.
    _drawCloud(
      canvas,
      Offset(
        ((size.width * 0.18 + elapsedTime * 10.0) % (size.width + 120)) - 60,
        size.height * 0.17,
      ),
      0.95,
    );
    _drawCloud(
      canvas,
      Offset(
        ((size.width * 0.56 + elapsedTime * 7.0) % (size.width + 140)) - 70,
        size.height * 0.24,
      ),
      0.78,
    );

    // Cheerful tiny distant seagulls flapping slowly.
    final gullPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (int g = 0; g < 3; g++) {
      final gx = size.width * (0.24 + g * 0.12) +
          math.sin(elapsedTime * 0.5 + g) * 8.0;
      final gy = size.height * (0.28 - g * 0.03) +
          math.cos(elapsedTime * 0.9 + g) * 4.0;
      final flap = math.sin(elapsedTime * 4.2 + g * 1.4) * 3.5;
      final path = Path()
        ..moveTo(gx - 9, gy - flap)
        ..quadraticBezierTo(gx - 4, gy - 5, gx, gy)
        ..quadraticBezierTo(gx + 4, gy - 5, gx + 9, gy - flap);
      canvas.drawPath(path, gullPaint);
    }
  }

  void _drawCloud(Canvas canvas, Offset center, double scale) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    final puff = Paint()..color = Colors.white.withValues(alpha: 0.92);
    final shade = Paint()..color = const Color(0xFFD6F2FF).withValues(alpha: 0.72);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-36, 2, 72, 18),
        const Radius.circular(10),
      ),
      shade,
    );
    canvas.drawCircle(const Offset(-20, 2), 15, puff);
    canvas.drawCircle(const Offset(-2, -9), 20, puff);
    canvas.drawCircle(const Offset(19, -2), 16, puff);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HarborBackdropPainter oldDelegate) =>
      oldDelegate.elapsedTime != elapsedTime;
}

class _BoatStagePainter extends CustomPainter {
  _BoatStagePainter({
    required this.design,
    required this.elapsedTime,
    required this.scale,
    required this.waveRockAngle,
    required this.hornSquash,
    required this.sparkleNorm,
    required this.bubbles,
  });

  final BoatDesign design;
  final double elapsedTime;
  final double scale;
  final double waveRockAngle;
  final double hornSquash;
  final double sparkleNorm;
  final List<_StageBubble> bubbles;

  @override
  void paint(Canvas canvas, Size size) {
    // Place boat slightly right of center so stern wake trails beautifully!
    final bobY = math.sin(elapsedTime * 2.4) * 5.5;
    final center = Offset(size.width * 0.59, size.height * 0.58 + bobY);
    final waterBaseY = size.height * 0.58 + CustomBoatRenderer.waterlineY * scale - 2;

    // Far turquoise rolling wave crest behind the boat.
    _paintWaveLayer(
      canvas,
      size,
      baseY: waterBaseY - 10,
      amp: 9.0,
      freq: 0.018,
      speed: 1.6,
      topColor: const Color(0xFF28C6E8),
      bottomColor: const Color(0xFF0E7CB3),
      foamAlpha: 0.40,
    );

    // Soft radial sun-halo behind the live custom boat.
    final haloR = math.min(size.width * 0.42, size.height * 0.52);
    canvas.drawCircle(
      center.translate(0, -18),
      haloR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.42),
            const Color(0xFF7CE8FF).withValues(alpha: 0.14),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(center: center.translate(0, -18), radius: haloR),
        ),
    );

    // Live animated custom ocean boat!
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    CustomBoatRenderer.paintBoat(
      canvas,
      design: design,
      elapsedTime: elapsedTime,
      waveRockAngle: waveRockAngle,
      hornSquash: hornSquash,
      lanternOn: false,
      showWakePreview: true,
      facingRight: true,
    );
    canvas.restore();

    // Foreground sparkling turquoise wave overlapping the lower keel.
    _paintWaveLayer(
      canvas,
      size,
      baseY: waterBaseY + 10,
      amp: 7.5,
      freq: 0.023,
      speed: 2.35,
      topColor: const Color(0xFF1CB4DC).withValues(alpha: 0.88),
      bottomColor: const Color(0xFF0B5F94),
      foamAlpha: 0.78,
    );

    // Popping cheerful stage bubbles on tap / Surprise.
    for (final b in bubbles) {
      final a = b.life.clamp(0.0, 1.0);
      final pt = center.translate(b.x, b.y);
      canvas.drawCircle(
        pt,
        b.radius,
        Paint()..color = b.color.withValues(alpha: 0.36 * a),
      );
      canvas.drawCircle(
        pt,
        b.radius,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.92 * a)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      canvas.drawCircle(
        pt.translate(-b.radius * 0.32, -b.radius * 0.32),
        b.radius * 0.24,
        Paint()..color = Colors.white.withValues(alpha: 0.92 * a),
      );
    }

    // Expanding joyful star ring on option selection / Surprise.
    if (sparkleNorm > 0) {
      final inv = 1.0 - sparkleNorm;
      final r = 64.0 + inv * 92.0;
      for (int i = 0; i < 6; i++) {
        final ang = i * (math.pi / 3) + inv * 0.8;
        final pt =
            center.translate(math.cos(ang) * r, math.sin(ang) * r * 0.56 - 16);
        canvas.save();
        canvas.translate(pt.dx, pt.dy);
        canvas.rotate(inv * 2.5 + i);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 11.5 * sparkleNorm,
          innerRadius: 5.2 * sparkleNorm,
          paint: Paint()
            ..color = const Color(0xFFFFE156).withValues(alpha: sparkleNorm),
        );
        canvas.restore();
      }
    }
  }

  void _paintWaveLayer(
    Canvas canvas,
    Size size, {
    required double baseY,
    required double amp,
    required double freq,
    required double speed,
    required Color topColor,
    required Color bottomColor,
    required double foamAlpha,
  }) {
    final path = Path()..moveTo(0, size.height);
    final crest = Path();
    for (double x = 0; x <= size.width + 10; x += 10) {
      final y = baseY + math.sin(x * freq + elapsedTime * speed) * amp;
      path.lineTo(x, y);
      if (x == 0) {
        crest.moveTo(x, y);
      } else {
        crest.lineTo(x, y);
      }
    }
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topColor, bottomColor],
        ).createShader(Rect.fromLTWH(0, baseY - amp, size.width, size.height)),
    );
    canvas.drawPath(
      crest,
      Paint()
        ..color = Colors.white.withValues(alpha: foamAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _BoatStagePainter oldDelegate) => true;
}

class _BoatPartThumbnailPainter extends CustomPainter {
  _BoatPartThumbnailPainter({
    required this.area,
    required this.index,
    required this.elapsedTime,
  });

  final BoatPartArea area;
  final int index;
  final double elapsedTime;

  @override
  void paint(Canvas canvas, Size size) {
    CustomBoatRenderer.paintPartThumbnail(
      canvas,
      size,
      area: area,
      index: index,
      elapsedTime: elapsedTime,
    );
  }

  @override
  bool shouldRepaint(covariant _BoatPartThumbnailPainter oldDelegate) =>
      oldDelegate.area != area ||
      oldDelegate.index != index ||
      oldDelegate.elapsedTime != elapsedTime;
}
