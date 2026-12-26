import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Smooth shimmer sweep effect tailored to Formly's navy & light grey surfaces.
/// Render only while content is actively loading.
class FormlyShimmer extends StatefulWidget {
  const FormlyShimmer({
    super.key,
    required this.child,
    this.enabled = true,
    this.duration = const Duration(milliseconds: 1250),
  });

  final Widget child;
  final bool enabled;
  final Duration duration;

  @override
  State<FormlyShimmer> createState() => _FormlyShimmerState();
}

class _FormlyShimmerState extends State<FormlyShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    if (widget.enabled) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant FormlyShimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.enabled && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark
        ? AppColors.darkSurfaceMuted
        : const Color(0xFFE6EBF2);
    final highlightColor = isDark
        ? const Color(0xFF283B5E)
        : const Color(0xFFF6F8FB);

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final slide = _controller.value * 2 - 1;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(-1.4 + slide * 1.4, -0.2),
              end: Alignment(0.2 + slide * 1.4, 0.2),
              colors: [baseColor, highlightColor, baseColor],
              stops: const [0.15, 0.5, 0.85],
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}

/// Rounded placeholder block used inside shimmer loading layouts.
class FormlySkeletonBox extends StatelessWidget {
  const FormlySkeletonBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = AppSpacing.radiusSm,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceMuted : const Color(0xFFE6EBF2),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Skeleton card mirroring Formly's rounded card layout during data fetches.
class FormlySkeletonCard extends StatelessWidget {
  const FormlySkeletonCard({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: compact
            ? AppSpacing.compactCardPadding
            : AppSpacing.cardPadding,
        child: FormlyShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const FormlySkeletonBox(
                    width: 46,
                    height: 46,
                    radius: AppSpacing.radiusMd,
                  ),
                  const SizedBox(width: AppSpacing.sm + 2),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FormlySkeletonBox(width: 92, height: 14, radius: 99),
                        SizedBox(height: 8),
                        FormlySkeletonBox(width: 180, height: 16),
                      ],
                    ),
                  ),
                ],
              ),
              if (!compact) ...[
                const SizedBox(height: AppSpacing.md),
                const FormlySkeletonBox(height: 12),
                const SizedBox(height: 8),
                const FormlySkeletonBox(width: 220, height: 12),
                const SizedBox(height: AppSpacing.md),
                const FormlySkeletonBox(
                  height: 42,
                  radius: AppSpacing.radiusMd,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-section skeleton loading list with optional header placeholder.
class FormlyLoadingView extends StatelessWidget {
  const FormlyLoadingView({
    super.key,
    this.itemCount = 3,
    this.compact = false,
    this.showHeader = true,
  });

  final int itemCount;
  final bool compact;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: AppSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showHeader) ...[
            const FormlyShimmer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FormlySkeletonBox(width: 200, height: 26),
                  SizedBox(height: 8),
                  FormlySkeletonBox(width: 280, height: 14),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          for (var i = 0; i < itemCount; i++) ...[
            FormlySkeletonCard(compact: compact),
            if (i < itemCount - 1) const SizedBox(height: AppSpacing.sm + 2),
          ],
        ],
      ),
    );
  }
}

/// Compact spinner sized cleanly for button loading states.
class FormlyButtonSpinner extends StatelessWidget {
  const FormlyButtonSpinner({
    super.key,
    this.color = AppColors.white,
    this.size = 18,
    this.strokeWidth = 2.2,
  });

  final Color color;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        color: color,
      ),
    );
  }
}
