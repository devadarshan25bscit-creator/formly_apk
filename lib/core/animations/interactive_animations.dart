import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_page_transitions.dart';

/// Adds responsive spring-like press feedback to any button or card without
/// blocking the child's own [onTap] or [InkWell] ripple.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.pressedScale = 0.975,
    this.duration = const Duration(milliseconds: 120),
    this.enableHaptics = false,
    this.enabled = true,
  });

  final Widget child;
  final double pressedScale;
  final Duration duration;
  final bool enableHaptics;
  final bool enabled;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || _isPressed == value) return;
    if (value && widget.enableHaptics) {
      HapticFeedback.selectionClick();
    }
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _isPressed ? widget.pressedScale : 1.0,
        duration: _isPressed ? widget.duration : const Duration(milliseconds: 180),
        curve: _isPressed ? Curves.easeOutQuad : FormlyMotion.spring,
        child: widget.child,
      ),
    );
  }
}

/// Finite staggered fade-and-rise entrance animation for cards and sections.
class AnimatedCardEntrance extends StatefulWidget {
  const AnimatedCardEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.stagger = const Duration(milliseconds: 42),
    this.maxDelay = const Duration(milliseconds: 210),
    this.duration = const Duration(milliseconds: 300),
    this.slideOffset = 0.055,
  });

  final Widget child;
  final int index;
  final Duration stagger;
  final Duration maxDelay;
  final Duration duration;
  final double slideOffset;

  @override
  State<AnimatedCardEntrance> createState() => _AnimatedCardEntranceState();
}

class _AnimatedCardEntranceState extends State<AnimatedCardEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    final rawDelayMs = widget.index * widget.stagger.inMilliseconds;
    final delayMs = rawDelayMs.clamp(0, widget.maxDelay.inMilliseconds);
    final totalMs = delayMs + widget.duration.inMilliseconds;

    final start = delayMs / totalMs;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );

    final interval = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1.0, curve: FormlyMotion.standard),
    );

    _fade = interval;
    _slide = Tween<Offset>(
      begin: Offset(0, widget.slideOffset),
      end: Offset.zero,
    ).animate(interval);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

/// Smoothly animates an integer value counting up to [value].
class AnimatedCounterText extends StatelessWidget {
  const AnimatedCounterText({
    super.key,
    required this.value,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.duration = const Duration(milliseconds: 650),
  });

  final int value;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: FormlyMotion.standard,
      builder: (context, current, _) {
        return Text(
          '$prefix${current.round()}$suffix',
          style: style,
        );
      },
    );
  }
}
