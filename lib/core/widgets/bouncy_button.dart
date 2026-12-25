import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Tactile 3D-pillow arcade button designed for little hands (78-92dp targets).
///
/// Supports instant tap feedback, optional hold callbacks (e.g. Turbo Boost),
/// spring squish animation, haptic pulse, and an optional attention-grabbing
/// glow pulse.
class BouncyButton extends StatefulWidget {
  const BouncyButton({
    super.key,
    required this.color,
    required this.child,
    this.shadowColor,
    this.onTap,
    this.onHoldStart,
    this.onHoldEnd,
    this.height = 84,
    this.width,
    this.borderRadius = 28,
    this.highlight = false,
    this.enabled = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    this.semanticLabel,
  });

  final Color color;
  final Color? shadowColor;
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onHoldStart;
  final VoidCallback? onHoldEnd;
  final double height;
  final double? width;
  final double borderRadius;
  final bool highlight;
  final bool enabled;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  @override
  State<BouncyButton> createState() => _BouncyButtonState();
}

class _BouncyButtonState extends State<BouncyButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.highlight) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant BouncyButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.highlight && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.highlight && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Color _darken(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  Color _lighten(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  void _handleDown() {
    if (!widget.enabled) return;
    setState(() => _pressed = true);
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}
    widget.onHoldStart?.call();
  }

  void _handleUp({required bool triggerTap}) {
    if (!_pressed && !triggerTap) return;
    if (_pressed) {
      setState(() => _pressed = false);
      widget.onHoldEnd?.call();
    }
    if (triggerTap && widget.enabled) {
      widget.onTap?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.enabled ? widget.color : Colors.grey.shade400;
    final lipColor = widget.shadowColor ?? _darken(baseColor, 0.18);
    final topColor = _lighten(baseColor, 0.08);
    final lipHeight = _pressed ? 3.0 : 8.0;

    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.semanticLabel,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final pulse = widget.highlight ? _pulseController.value : 0.0;
          final scale = _pressed ? 0.94 : (1.0 + pulse * 0.045);

          return Transform.scale(
            scale: scale,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => _handleDown(),
              onTapUp: (_) => _handleUp(triggerTap: true),
              onTapCancel: () => _handleUp(triggerTap: false),
              child: Container(
                width: widget.width,
                height: widget.height,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  boxShadow: [
                    if (widget.highlight)
                      BoxShadow(
                        color: baseColor.withValues(alpha: 0.45 + pulse * 0.35),
                        blurRadius: 18 + pulse * 14,
                        spreadRadius: 2 + pulse * 4,
                      ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: Offset(0, _pressed ? 2 : 6),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // 3D bottom lip.
                    Positioned.fill(
                      top: _pressed ? 5 : 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: lipColor,
                          borderRadius: BorderRadius.circular(
                            widget.borderRadius,
                          ),
                        ),
                      ),
                    ),
                    // Top plush cushion face.
                    Positioned(
                      left: 0,
                      right: 0,
                      top: _pressed ? 5 : 0,
                      bottom: lipHeight,
                      child: Container(
                        padding: widget.padding,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [topColor, baseColor],
                          ),
                          borderRadius: BorderRadius.circular(
                            widget.borderRadius,
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.55),
                            width: 2.5,
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Gloss highlight pill at top edge.
                            Align(
                              alignment: Alignment.topCenter,
                              child: Container(
                                height: 10,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.28),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                            ),
                            Center(child: widget.child),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
