import 'package:flutter/material.dart';

/// Press-scale wrapper implementing the design system's tactile feedback:
/// the child shrinks to 0.96 while held, springing back on release. Use this
/// for tappable surfaces that aren't Material buttons (avatars, chips, custom
/// tiles) so feedback is consistent instead of some spots using InkWell ripples
/// and others giving no feedback at all.
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  /// Scale applied while pressed. Defaults to the 0.96 the design system calls
  /// for.
  final double pressedScale;

  const PressableScale({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.96,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    // button: true so every call site (favorites, chips, …) announces as a
    // button to TalkBack/VoiceOver — fixing accessibility for all of them at
    // once rather than per call site.
    return Semantics(
      button: widget.onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: AnimatedScale(
          scale: _pressed ? widget.pressedScale : 1.0,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}
