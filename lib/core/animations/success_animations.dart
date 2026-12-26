import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_page_transitions.dart';

/// Attractive finite success badge featuring an expanding halo ring,
/// subtle radial celebration dots, and either a stroke-drawn checkmark or
/// custom [icon].
class AnimatedSuccessBadge extends StatefulWidget {
  const AnimatedSuccessBadge({
    super.key,
    this.size = 86,
    this.color = AppColors.success,
    this.icon,
    this.duration = const Duration(milliseconds: 850),
  });

  final double size;
  final Color color;
  final IconData? icon;
  final Duration duration;

  @override
  State<AnimatedSuccessBadge> createState() => _AnimatedSuccessBadgeState();
}

class _AnimatedSuccessBadgeState extends State<AnimatedSuccessBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _circleScale;
  late final Animation<double> _ringProgress;
  late final Animation<double> _checkProgress;
  late final Animation<double> _burstProgress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _circleScale = Tween<double>(begin: 0.35, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
      ),
    );
    _ringProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.15, 0.72, curve: Curves.easeOutCubic),
    );
    _checkProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.32, 0.80, curve: Curves.easeOutCubic),
    );
    _burstProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.28, 1.0, curve: Curves.easeOutCubic),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final circleSize = s * 0.68;

    return SizedBox(
      width: s,
      height: s,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // Radial dots & halo ring painted smoothly
              CustomPaint(
                size: Size(s, s),
                painter: _SuccessBurstPainter(
                  color: widget.color,
                  ringProgress: _ringProgress.value,
                  burstProgress: _burstProgress.value,
                ),
              ),
              // Main solid badge circle
              Transform.scale(
                scale: _circleScale.value,
                child: Container(
                  width: circleSize,
                  height: circleSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color,
                    boxShadow: [
                      BoxShadow(
                        color: widget.color.withValues(alpha: 0.32),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: widget.icon != null
                      ? Opacity(
                          opacity: _checkProgress.value.clamp(0.0, 1.0),
                          child: Transform.scale(
                            scale: 0.65 + 0.35 * _checkProgress.value,
                            child: Icon(
                              widget.icon,
                              color: AppColors.white,
                              size: circleSize * 0.5,
                            ),
                          ),
                        )
                      : CustomPaint(
                          painter: _CheckmarkPainter(
                            progress: _checkProgress.value,
                            color: AppColors.white,
                            strokeWidth: s * 0.055,
                          ),
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SuccessBurstPainter extends CustomPainter {
  _SuccessBurstPainter({
    required this.color,
    required this.ringProgress,
    required this.burstProgress,
  });

  final Color color;
  final double ringProgress;
  final double burstProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    // Expanding soft halo ring
    if (ringProgress > 0 && ringProgress < 1) {
      final radius = maxRadius * (0.58 + 0.40 * ringProgress);
      final ringPaint = Paint()
        ..color = color.withValues(alpha: (1 - ringProgress) * 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - ringProgress * 0.6);
      canvas.drawCircle(center, radius, ringPaint);
    }

    // 8 subtle radial dots celebrating completion
    if (burstProgress > 0 && burstProgress < 1) {
      const dotCount = 8;
      final fade = math.sin(burstProgress * math.pi).clamp(0.0, 1.0);
      final palette = [
        color,
        AppColors.navyBright,
        const Color(0xFFFBBF24),
        color.withValues(alpha: 0.85),
      ];
      for (var i = 0; i < dotCount; i++) {
        final angle = (2 * math.pi / dotCount) * i - math.pi / 4;
        final dist = maxRadius * (0.62 + 0.36 * burstProgress);
        final pos = Offset(
          center.dx + math.cos(angle) * dist,
          center.dy + math.sin(angle) * dist,
        );
        final dotRadius = (i.isEven ? 3.2 : 2.2) * (1 - burstProgress * 0.45);
        final paint = Paint()
          ..color = palette[i % palette.length].withValues(alpha: fade * 0.9);
        canvas.drawCircle(pos, dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SuccessBurstPainter oldDelegate) {
    return oldDelegate.ringProgress != ringProgress ||
        oldDelegate.burstProgress != burstProgress ||
        oldDelegate.color != color;
  }
}

class _CheckmarkPainter extends CustomPainter {
  _CheckmarkPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.67)
      ..lineTo(size.width * 0.73, size.height * 0.35);

    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;

    final extracted = metrics.first.extractPath(
      0,
      metrics.first.length * progress.clamp(0.0, 1.0),
    );

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(extracted, paint);
  }

  @override
  bool shouldRepaint(covariant _CheckmarkPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

/// Shows an animated rounded success modal dialog with [AnimatedSuccessBadge],
/// crisp typography, optional badge pill, and a smooth scale/fade entrance.
Future<void> showSuccessDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? badgeLabel,
  String buttonLabel = 'Continue',
  Color color = AppColors.success,
  IconData? icon,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss success dialog',
    barrierColor: Colors.black.withValues(alpha: 0.45),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (dialogContext, _, _) {
      final theme = Theme.of(dialogContext);
      final colorScheme = theme.colorScheme;
      final isDark = theme.brightness == Brightness.dark;

      return Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 360),
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: theme.cardTheme.color ?? colorScheme.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.14),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSuccessBadge(
                  size: 92,
                  color: color,
                  icon: icon,
                ),
                const SizedBox(height: AppSpacing.md),
                if (badgeLabel != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: isDark ? 0.22 : 0.11),
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                    child: Text(
                      badgeLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isDark
                            ? Color.lerp(color, Colors.white, 0.55)
                            : color,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                ],
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: Text(buttonLabel),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: FormlyMotion.spring,
        reverseCurve: FormlyMotion.exit,
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.86, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}
