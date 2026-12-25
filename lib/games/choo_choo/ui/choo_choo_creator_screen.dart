import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/sound_manager.dart';
import '../../../core/widgets/bouncy_button.dart';
import '../../rocket_adventure/painters/world_objects_painter.dart';
import '../models/train_design.dart';
import '../models/train_world.dart';
import '../painters/custom_train_renderer.dart';

/// Toddler-friendly 4-area train customization Depot screen.
///
/// Displays a live 60fps animated train on storybook railroad tracks with rising
/// chimney smoke preview, 4 big area tabs (Engine, Cars, Wheels, Smoke), all
/// 10 visual prebuilt options per area at once in a non-scrolling 5×2 grid, a
/// Surprise randomizer button, and a giant pulsing green "RIDE MY TRAIN!"
/// button that pops the chosen [TrainDesign].
class ChooChooCreatorScreen extends StatefulWidget {
  const ChooChooCreatorScreen({
    super.key,
    required this.initialDesign,
    required this.soundManager,
  });

  final TrainDesign initialDesign;
  final SoundManager soundManager;

  @override
  State<ChooChooCreatorScreen> createState() => _ChooChooCreatorScreenState();
}

class _ChooChooCreatorScreenState extends State<ChooChooCreatorScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final math.Random _rng = math.Random();

  late TrainDesign _design;
  TrainPartArea _selectedArea = TrainPartArea.engine;

  Duration _lastTick = Duration.zero;
  double _elapsedTime = 0.0;
  double _wheelAngle = 0.0;
  double _bounceTimer = 0.0;
  double _whistleTimer = 0.0;
  double _sparkleTimer = 0.0;

  static const double _bounceDuration = 0.48;
  static const double _whistleDuration = 0.52;
  static const double _sparkleDuration = 0.60;

  static const List<TrainPartArea> _areas = <TrainPartArea>[
    TrainPartArea.engine,
    TrainPartArea.cars,
    TrainPartArea.wheels,
    TrainPartArea.smoke,
  ];

  static const List<AnimalFriend> _previewPassengers = <AnimalFriend>[
    AnimalFriend.bear,
    AnimalFriend.bunny,
    AnimalFriend.fox,
    AnimalFriend.kitty,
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
    _wheelAngle += dt * 3.6;

    if (_bounceTimer > 0) {
      _bounceTimer = math.max(0.0, _bounceTimer - dt);
    }
    if (_whistleTimer > 0) {
      _whistleTimer = math.max(0.0, _whistleTimer - dt);
    }
    if (_sparkleTimer > 0) {
      _sparkleTimer = math.max(0.0, _sparkleTimer - dt);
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

  void _selectArea(TrainPartArea area) {
    if (_selectedArea == area) return;
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.starChime);
    setState(() {
      _selectedArea = area;
      _bounceTimer = _bounceDuration * 0.55;
    });
  }

  void _selectOption(int index) {
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.starChime);
    setState(() {
      _design = _design.withPart(_selectedArea, index);
      _bounceTimer = _bounceDuration;
      _sparkleTimer = _sparkleDuration;
    });
  }

  void _randomizeTrain() {
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.colorMagic);
    setState(() {
      var next = TrainDesign.random(_rng);
      if (next == _design) {
        next = next.copyWith(
          engineIndex: (next.engineIndex + 1) % 10,
          carIndex: (next.carIndex + 3) % 10,
          wheelsIndex: (next.wheelsIndex + 5) % 10,
          smokeIndex: (next.smokeIndex + 7) % 10,
        );
      }
      _design = next;
      _bounceTimer = _bounceDuration;
      _whistleTimer = _whistleDuration * 0.7;
      _sparkleTimer = _sparkleDuration;
    });
  }

  void _onTrainTap() {
    _triggerHaptic();
    widget.soundManager.play(SoundEffect.trainWhistle);
    setState(() {
      _whistleTimer = _whistleDuration;
      _bounceTimer = _bounceDuration;
    });
  }

  void _onRidePressed() {
    widget.soundManager.play(SoundEffect.trainWhistle);
    Navigator.of(context).pop<TrainDesign>(_design);
  }

  void _onBackPressed() {
    Navigator.of(context).pop<TrainDesign>(_design);
  }

  String _labelFor(TrainPartArea area) {
    switch (area) {
      case TrainPartArea.engine:
        return 'ENGINE';
      case TrainPartArea.cars:
        return 'CARS';
      case TrainPartArea.wheels:
        return 'WHEELS';
      case TrainPartArea.smoke:
        return 'SMOKE';
    }
  }

  IconData _iconFor(TrainPartArea area) {
    switch (area) {
      case TrainPartArea.engine:
        return Icons.train_rounded;
      case TrainPartArea.cars:
        return Icons.tram_rounded;
      case TrainPartArea.wheels:
        return Icons.settings_rounded;
      case TrainPartArea.smoke:
        return Icons.cloud_rounded;
    }
  }

  Color _accentFor(TrainPartArea area) {
    switch (area) {
      case TrainPartArea.engine:
        return const Color(0xFFFF684D);
      case TrainPartArea.cars:
        return const Color(0xFF39A9FF);
      case TrainPartArea.wheels:
        return const Color(0xFFFFB72B);
      case TrainPartArea.smoke:
        return const Color(0xFFB378FF);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedOption = TrainDesignCatalog.optionAt(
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
            // Cheerful twilight-to-sunny depot workshop backdrop.
            Positioned.fill(
              child: CustomPaint(
                painter: _DepotBackdropPainter(elapsedTime: _elapsedTime),
              ),
            ),

            // Main vertical layout: Top bar gap + Live Train Stage + Control Deck.
            Column(
              children: [
                // Reserve exact top safe-area + pinned header height.
                const SafeArea(
                  bottom: false,
                  child: SizedBox(height: 58),
                ),

                // Center Live Animated Train Stage.
                Expanded(
                  child: _buildLiveStage(selectedOption),
                ),

                // Bottom customization control deck (4 tabs + 5×2 grid + Ride button).
                _buildControlDeck(),
              ],
            ),

            // Pinned top bar (Back, Build Train badge, Surprise randomizer).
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
            color: const Color(0xFF202A4F).withValues(alpha: 0.86),
            shape: const CircleBorder(
              side: BorderSide(color: Color(0x66FFFFFF), width: 2),
            ),
            child: InkWell(
              key: const ValueKey('btn-back-train-creator'),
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

        // "Build Train" center pill badge.
        Expanded(
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF202A4F).withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: const Color(0xFFFFD63B).withValues(alpha: 0.72),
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
                      Icons.train_rounded,
                      color: Color(0xFFFFE156),
                      size: 19,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Build Train',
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

        // Surprise / Randomize button (explicit width inside Row).
        Semantics(
          button: true,
          label: 'Surprise train',
          child: BouncyButton(
            key: const ValueKey('btn-random-train'),
            color: const Color(0xFFE048B8),
            shadowColor: const Color(0xFF8F2177),
            height: 46,
            width: 112,
            borderRadius: 23,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            onTap: _randomizeTrain,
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

  Widget _buildLiveStage(TrainPartOption selectedOption) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableW = constraints.maxWidth;
        final availableH = constraints.maxHeight;

        // Fit 314-unit train comfortably across both 430×880 and 400×720.
        final widthScale = (availableW - 24.0) / 318.0;
        final heightScale = math.max(96.0, availableH - 54.0) / 160.0;
        final trainScale = math.min(widthScale, heightScale).clamp(0.88, 1.24);

        final bounceNorm = (_bounceTimer / _bounceDuration).clamp(0.0, 1.0);
        final extraBounce = bounceNorm > 0
            ? math.sin((1.0 - bounceNorm) * math.pi * 2.0).abs() * 14.0 * bounceNorm
            : 0.0;
        final whistleSquash = (_whistleTimer / _whistleDuration).clamp(0.0, 1.0);

        final engineHop = math.max(0.0, math.sin(_elapsedTime * 7.2)) * 2.8 + extraBounce;
        final car1Hop =
            math.max(0.0, math.sin(_elapsedTime * 7.2 - 0.9)) * 2.2 + extraBounce * 0.72;
        final car2Hop =
            math.max(0.0, math.sin(_elapsedTime * 7.2 - 1.8)) * 2.2 + extraBounce * 0.56;

        return Column(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _onTrainTap,
                child: SizedBox(
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _TrainStagePainter(
                      design: _design,
                      wheelAngle: _wheelAngle,
                      elapsedTime: _elapsedTime,
                      scale: trainScale,
                      passengers: _previewPassengers,
                      engineHopOffset: engineHop,
                      carHopOffsets: <double>[car1Hop, car2Hop],
                      whistleSquash: whistleSquash,
                      sparkleNorm: (_sparkleTimer / _sparkleDuration).clamp(0.0, 1.0),
                    ),
                  ),
                ),
              ),
            ),

            // Selected part name pill badge underneath the train tracks.
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF192242).withValues(alpha: 0.80),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: _accentFor(_selectedArea).withValues(alpha: 0.80),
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
            const Color(0xFF212D58).withValues(alpha: 0.95),
            const Color(0xFF141B38).withValues(alpha: 0.98),
          ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(
            color: const Color(0xFFFFE17D).withValues(alpha: 0.38),
            width: 2.2,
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
              // 4 Area Selector Tabs.
              _buildAreaTabs(),
              const SizedBox(height: 10),

              // Fixed non-scrolling 5×2 grid showing all 10 options.
              _buildOptionGrid(),
              const SizedBox(height: 12),

              // Giant pulsing green RIDE MY TRAIN! button.
              BouncyButton(
                key: const ValueKey('btn-ride-custom-train'),
                color: const Color(0xFF28C76F),
                shadowColor: const Color(0xFF158448),
                height: 76,
                width: double.infinity,
                borderRadius: 28,
                highlight: true,
                onTap: _onRidePressed,
                semanticLabel: 'Ride my train',
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.train_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'RIDE MY TRAIN!',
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

  Widget _buildAreaTab(TrainPartArea area) {
    final isSelected = _selectedArea == area;
    final accent = _accentFor(area);

    return Semantics(
      button: true,
      selected: isSelected,
      label: _labelFor(area),
      child: GestureDetector(
        key: ValueKey('tab-train-${area.name}'),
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
                      Color(0xFF334073),
                      Color(0xFF232C55),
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
                color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.78),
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
    final options = TrainDesignCatalog.optionsFor(_selectedArea);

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
    required TrainPartOption option,
    required bool isSelected,
  }) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: option.name,
      child: GestureDetector(
        key: ValueKey('option-train-${_selectedArea.name}-${option.index}'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _selectOption(option.index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isSelected
                  ? const [
                      Color(0xFF4A5B9E),
                      Color(0xFF2F3B73),
                    ]
                  : const [
                      Color(0xFF2B3664),
                      Color(0xFF1E264A),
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
                    painter: _TrainPartThumbnailPainter(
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
                    width: 15,
                    height: 15,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFD63B),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Color(0xFF1B2447),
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

class _DepotBackdropPainter extends CustomPainter {
  _DepotBackdropPainter({required this.elapsedTime});

  final double elapsedTime;

  static const List<Color> _buntingColors = <Color>[
    Color(0xFFFF595E),
    Color(0xFFFFCA3A),
    Color(0xFF42C462),
    Color(0xFF2896F0),
    Color(0xFFFF85C8),
  ];

  static const List<(double, double, double, double)> _twinkles =
      <(double, double, double, double)>[
    (0.09, 0.14, 2.2, 0.5),
    (0.24, 0.10, 1.8, 1.9),
    (0.42, 0.12, 2.1, 3.0),
    (0.63, 0.09, 2.0, 0.8),
    (0.81, 0.13, 2.4, 2.4),
    (0.92, 0.18, 1.9, 4.1),
    (0.16, 0.25, 1.7, 3.5),
    (0.76, 0.24, 2.0, 1.3),
    (0.51, 0.20, 1.6, 4.7),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Cheerful twilight-to-sunny-depot sky gradient.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1F3878),
            Color(0xFF3A7BD5),
            Color(0xFF83C9F4),
            Color(0xFFFFD8A6),
            Color(0xFF45577F),
          ],
          stops: <double>[0.0, 0.24, 0.48, 0.65, 1.0],
        ).createShader(rect),
    );

    // Subtle soft glowing sun disc near depot horizon behind the tracks.
    final sunCenter = Offset(size.width * 0.5, size.height * 0.49);
    canvas.drawCircle(
      sunCenter,
      size.width * 0.36,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF5B8).withValues(alpha: 0.55),
            const Color(0xFFFFC978).withValues(alpha: 0.18),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: size.width * 0.36)),
    );

    // Subtle depot steel arch silhouette overhead.
    final archPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    final archCenter = Offset(size.width * 0.5, size.height * 0.46);
    canvas.drawArc(
      Rect.fromCircle(center: archCenter, radius: size.width * 0.52),
      math.pi,
      math.pi,
      false,
      archPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: archCenter, radius: size.width * 0.64),
      math.pi,
      math.pi,
      false,
      archPaint,
    );

    // Gentle distant rolling meadow hills behind the workshop tracks.
    final hillFar = Path()
      ..moveTo(0, size.height * 0.50)
      ..quadraticBezierTo(size.width * 0.26, size.height * 0.43, size.width * 0.55, size.height * 0.49)
      ..quadraticBezierTo(size.width * 0.80, size.height * 0.53, size.width, size.height * 0.46)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hillFar, Paint()..color = const Color(0xFF4C8E7A).withValues(alpha: 0.52));

    // Subtle twinkling stars high in the twilight top sky.
    for (int i = 0; i < _twinkles.length; i++) {
      final (fx, fy, r, phase) = _twinkles[i];
      final tw = 0.42 + 0.58 * (0.5 + 0.5 * math.sin(elapsedTime * 2.5 + phase));
      final pt = Offset(size.width * fx, size.height * fy);
      if (i % 3 == 0) {
        canvas.save();
        canvas.translate(pt.dx, pt.dy);
        canvas.rotate(math.sin(elapsedTime + phase) * 0.2);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: r * 2.4 * (0.8 + 0.2 * tw),
          innerRadius: r * 1.0 * (0.8 + 0.2 * tw),
          paint: Paint()..color = const Color(0xFFFFF4B8).withValues(alpha: 0.85 * tw),
        );
        canvas.restore();
      } else {
        canvas.drawCircle(pt, r, Paint()..color = Colors.white.withValues(alpha: 0.78 * tw));
      }
    }

    // Festive colorful bunting flags & twinkling string lights along the top eaves.
    _paintBuntingGarland(canvas, size);
  }

  void _paintBuntingGarland(Canvas canvas, Size size) {
    final start = Offset(-8, size.height * 0.09);
    final mid = Offset(size.width * 0.5, size.height * 0.17);
    final end = Offset(size.width + 8, size.height * 0.09);

    final rope = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(mid.dx, mid.dy, end.dx, end.dy);
    canvas.drawPath(
      rope,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    const count = 11;
    for (int i = 1; i < count; i++) {
      final t = i / count;
      final inv = 1 - t;
      final px = inv * inv * start.dx + 2 * inv * t * mid.dx + t * t * end.dx;
      final py = inv * inv * start.dy + 2 * inv * t * mid.dy + t * t * end.dy;
      final sway = math.sin(elapsedTime * 2.2 + i * 0.6) * 2.2;

      final flag = Path()
        ..moveTo(px - 10, py)
        ..lineTo(px + 10, py)
        ..lineTo(px + sway, py + 20)
        ..close();
      canvas.drawPath(flag, Paint()..color = _buntingColors[i % _buntingColors.length]);

      // Warm twinkling depot bulb hanging between flags.
      final glow = 0.55 + 0.45 * (0.5 + 0.5 * math.sin(elapsedTime * 4.2 + i * 1.1));
      canvas.drawCircle(
        Offset(px, py + 2),
        5.5,
        Paint()..color = const Color(0xFFFFEE99).withValues(alpha: 0.40 * glow),
      );
      canvas.drawCircle(
        Offset(px, py + 2),
        2.8,
        Paint()..color = const Color(0xFFFFF8C4).withValues(alpha: 0.92 * glow),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DepotBackdropPainter oldDelegate) =>
      oldDelegate.elapsedTime != elapsedTime;
}

class _TrainStagePainter extends CustomPainter {
  _TrainStagePainter({
    required this.design,
    required this.wheelAngle,
    required this.elapsedTime,
    required this.scale,
    required this.passengers,
    required this.engineHopOffset,
    required this.carHopOffsets,
    required this.whistleSquash,
    required this.sparkleNorm,
  });

  final TrainDesign design;
  final double wheelAngle;
  final double elapsedTime;
  final double scale;
  final List<AnimalFriend> passengers;
  final double engineHopOffset;
  final List<double> carHopOffsets;
  final double whistleSquash;
  final double sparkleNorm;

  @override
  void paint(Canvas canvas, Size size) {
    // Center train horizontally with slight room on the left for drifting smoke preview.
    final center = Offset(size.width * 0.52, size.height * 0.56);
    final railY = center.dy + CustomTrainRenderer.railLineY * scale;

    // Glowing spotlight halo behind the train.
    final spotR = math.min(size.width * 0.46, size.height * 0.56);
    canvas.drawCircle(
      center.translate(0, -14),
      spotR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF4C4).withValues(alpha: 0.46),
            const Color(0xFF7BE8FF).withValues(alpha: 0.16),
            Colors.transparent,
          ],
          stops: const <double>[0.0, 0.52, 1.0],
        ).createShader(Rect.fromCircle(center: center.translate(0, -14), radius: spotR)),
    );

    // Storybook depot railroad bed, wooden sleepers, and shining steel rails!
    _paintRailroadTrack(canvas, size, railY);

    // Live animated custom train sitting cleanly at railY!
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    CustomTrainRenderer.paintTrain(
      canvas,
      design: design,
      wheelAngle: wheelAngle,
      elapsedTime: elapsedTime,
      passengers: passengers,
      carHopOffsets: carHopOffsets,
      engineHopOffset: engineHopOffset,
      whistleSquash: whistleSquash,
      headlightOn: true,
      showSmokePreview: true,
    );
    canvas.restore();

    // Expanding joyful star burst ring on part selection / Surprise!
    if (sparkleNorm > 0) {
      final inv = 1.0 - sparkleNorm;
      final r = 68.0 + inv * 105.0;
      for (int i = 0; i < 6; i++) {
        final a = i * (math.pi / 3) + inv * 0.9;
        final pt = center.translate(math.cos(a) * r, math.sin(a) * r * 0.52 - 12);
        canvas.save();
        canvas.translate(pt.dx, pt.dy);
        canvas.rotate(inv * 2.8 + i);
        WorldObjectsPainter.drawStarShape(
          canvas,
          outerRadius: 12.0 * sparkleNorm,
          innerRadius: 5.5 * sparkleNorm,
          paint: Paint()
            ..color = const Color(0xFFFFE156).withValues(alpha: sparkleNorm),
        );
        canvas.restore();
      }
    }
  }

  void _paintRailroadTrack(Canvas canvas, Size size, double railY) {
    // Cozy grassy/gravel embankment below the rails.
    canvas.drawRect(
      Rect.fromLTWH(0, railY + 2, size.width, size.height - railY),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF7D6B5D),
            Color(0xFF56473D),
            Color(0xFF3A3142),
          ],
          stops: <double>[0.0, 0.35, 1.0],
        ).createShader(Rect.fromLTWH(0, railY + 2, size.width, size.height - railY)),
    );

    // Subtle animated wooden ties scrolling softly beneath the spinning wheels.
    const tieSpacing = 34.0;
    final scroll = (wheelAngle * 14.0) % tieSpacing;
    for (double tx = -tieSpacing - scroll; tx < size.width + tieSpacing; tx += tieSpacing) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(tx, railY + 1, 18, 9),
          const Radius.circular(2.5),
        ),
        Paint()..color = const Color(0xFF8E5B32),
      );
      canvas.drawRect(
        Rect.fromLTWH(tx + 2, railY + 2, 14, 2.5),
        Paint()..color = const Color(0xFFB87F4B),
      );
    }

    // Twin shining steel rail.
    canvas.drawRect(
      Rect.fromLTWH(0, railY - 1.5, size.width, 5.5),
      Paint()..color = const Color(0xFF3B4659),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, railY - 1.5, size.width, 2.2),
      Paint()..color = const Color(0xFFD8E5F5),
    );
  }

  @override
  bool shouldRepaint(covariant _TrainStagePainter oldDelegate) => true;
}

class _TrainPartThumbnailPainter extends CustomPainter {
  _TrainPartThumbnailPainter({
    required this.area,
    required this.index,
    required this.elapsedTime,
  });

  final TrainPartArea area;
  final int index;
  final double elapsedTime;

  @override
  void paint(Canvas canvas, Size size) {
    CustomTrainRenderer.paintPartThumbnail(
      canvas,
      size,
      area: area,
      index: index,
      elapsedTime: elapsedTime,
    );
  }

  @override
  bool shouldRepaint(covariant _TrainPartThumbnailPainter oldDelegate) =>
      oldDelegate.area != area ||
      oldDelegate.index != index ||
      oldDelegate.elapsedTime != elapsedTime;
}
