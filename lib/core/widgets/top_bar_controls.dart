import 'package:material_ui/material_ui.dart';

import '../audio/sound_manager.dart';

/// Translucent corner pill controls for Home navigation and Sound mute toggle.
class TopBarControls extends StatelessWidget {
  const TopBarControls({
    super.key,
    required this.soundManager,
    this.showHomeButton = false,
    this.onHomePressed,
    this.centerWidget,
  });

  final SoundManager soundManager;
  final bool showHomeButton;
  final VoidCallback? onHomePressed;
  final Widget? centerWidget;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: SizedBox(
            height: 56,
            child: Row(
            children: [
              if (showHomeButton)
                _PillIconButton(
                  icon: Icons.home_rounded,
                  semanticLabel: 'Home',
                  onTap: onHomePressed ?? () => Navigator.of(context).maybePop(),
                )
              else
                const SizedBox(width: 52, height: 52),
              Expanded(
                child: Center(child: centerWidget ?? const SizedBox.shrink()),
              ),
            ValueListenableBuilder<bool>(
              valueListenable: soundManager.isMuted,
              builder: (context, muted, _) {
                return _PillIconButton(
                  icon: muted
                      ? Icons.volume_off_rounded
                      : Icons.volume_up_rounded,
                  iconColor: muted ? const Color(0xFFFF8A80) : Colors.white,
                  semanticLabel: muted ? 'Unmute sound' : 'Mute sound',
                  onTap: soundManager.toggleMute,
                );
              },
            ),
            ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PillIconButton extends StatelessWidget {
  const _PillIconButton({
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
    this.iconColor = Colors.white,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(99),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF0E1D44).withValues(alpha: 0.45),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.45),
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
            child: Icon(icon, color: iconColor, size: 28),
          ),
        ),
      ),
    );
  }
}
