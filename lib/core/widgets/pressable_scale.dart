import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Wrap gesture dengan skala pres 0.96 + haptic ringan.
///
/// Dipakai di semua kartu/track agar tap selalu terasa (tidak ada diam saat
/// diklik). Loading state ditangani controller/UI.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.96,
    this.duration = const Duration(milliseconds: 100),
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final Duration duration;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _down() {
    if (!mounted) return;
    setState(() => _pressed = true);
    HapticFeedback.lightImpact();
  }

  void _up() {
    if (!mounted) return;
    setState(() => _pressed = false);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? widget.pressedScale : 1.0,
      duration: widget.duration,
      curve: Curves.easeOutCubic,
      child: GestureDetector(
        onTapDown: (_) => _down(),
        onTapUp: (_) {
          _up();
          widget.onTap?.call();
        },
        onTapCancel: _up,
        behavior: HitTestBehavior.opaque,
        child: widget.child,
      ),
    );
  }
}
