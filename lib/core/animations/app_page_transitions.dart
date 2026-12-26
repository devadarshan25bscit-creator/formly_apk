import 'package:flutter/material.dart';

/// Shared motion curves and durations for Formly's page transitions.
class FormlyMotion {
  FormlyMotion._();

  static const Duration fast = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 380);
  static const Duration routeForward = Duration(milliseconds: 300);
  static const Duration routeReverse = Duration(milliseconds: 240);

  static const Curve standard = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve spring = Curves.easeOutBack;
}

/// Custom [PageTransitionsBuilder] applied app-wide through [AppTheme] so every
/// [MaterialPageRoute] gets a fluid slide-and-fade transition with subtle depth.
class FormlyPageTransitionsBuilder extends PageTransitionsBuilder {
  const FormlyPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final incoming = CurvedAnimation(
      parent: animation,
      curve: FormlyMotion.standard,
      reverseCurve: FormlyMotion.exit,
    );

    final outgoing = CurvedAnimation(
      parent: secondaryAnimation,
      curve: FormlyMotion.standard,
      reverseCurve: FormlyMotion.exit,
    );

    return FadeTransition(
      opacity: incoming,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.055, 0),
          end: Offset.zero,
        ).animate(incoming),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: Offset.zero,
            end: const Offset(-0.03, 0),
          ).animate(outgoing),
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 1.0,
              end: 0.985,
            ).animate(outgoing),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Smooth slide-and-fade [PageRoute] helper for explicit pushes such as auth,
/// wizards, modals, and detail screens.
Route<T> buildFormlyRoute<T>(
  Widget page, {
  Offset beginOffset = const Offset(0.06, 0),
  Duration duration = FormlyMotion.routeForward,
  Duration reverseDuration = FormlyMotion.routeReverse,
  bool fullscreenDialog = false,
}) {
  return PageRouteBuilder<T>(
    fullscreenDialog: fullscreenDialog,
    transitionDuration: duration,
    reverseTransitionDuration: reverseDuration,
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: FormlyMotion.standard,
        reverseCurve: FormlyMotion.exit,
      );
      final outCurved = CurvedAnimation(
        parent: secondaryAnimation,
        curve: FormlyMotion.standard,
        reverseCurve: FormlyMotion.exit,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: beginOffset,
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(
            opacity: Tween<double>(begin: 1.0, end: 0.92).animate(outCurved),
            child: child,
          ),
        ),
      );
    },
  );
}

/// Preserves state via [IndexedStack] while adding a subtle fade and lift
/// animation whenever [index] changes.
class AnimatedTabSwitcher extends StatefulWidget {
  const AnimatedTabSwitcher({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 240),
  });

  final int index;
  final List<Widget> children;
  final Duration duration;

  @override
  State<AnimatedTabSwitcher> createState() => _AnimatedTabSwitcherState();
}

class _AnimatedTabSwitcherState extends State<AnimatedTabSwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 1.0,
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: FormlyMotion.standard,
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.018),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: FormlyMotion.standard,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedTabSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _controller.forward(from: 0.0);
    }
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
        child: IndexedStack(
          index: widget.index,
          children: widget.children,
        ),
      ),
    );
  }
}

/// Directional slide-and-fade switcher useful for multi-step wizards and guides.
class DirectionalStepSwitcher extends StatelessWidget {
  const DirectionalStepSwitcher({
    super.key,
    required this.isForward,
    required this.child,
    this.duration = const Duration(milliseconds: 260),
  });

  final bool isForward;
  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: FormlyMotion.standard,
      switchOutCurve: FormlyMotion.exit,
      transitionBuilder: (widgetChild, animation) {
        final isIncoming = widgetChild.key == child.key;
        final sign = isForward ? 1.0 : -1.0;
        final offset = Tween<Offset>(
          begin: Offset(isIncoming ? 0.08 * sign : -0.06 * sign, 0),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: offset,
            child: widgetChild,
          ),
        );
      },
      child: child,
    );
  }
}
