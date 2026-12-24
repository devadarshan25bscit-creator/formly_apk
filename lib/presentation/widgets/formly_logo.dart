import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Custom Formly brand mark featuring layered form bars and a checkmark accent.
class FormlyLogo extends StatelessWidget {
  const FormlyLogo({
    super.key,
    this.size = 96,
    this.inverted = false,
  });

  final double size;

  /// When `true`, renders a crisp white badge with navy icon strokes
  /// (ideal for dark/blue gradient surfaces like the splash screen).
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.28;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: inverted ? AppColors.white : AppColors.navyPrimary,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: inverted
                ? const Color(0x40040B16)
                : const Color(0x280F2547),
            blurRadius: size * 0.34,
            offset: Offset(0, size * 0.14),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _FormlyMarkPainter(inverted: inverted),
      ),
    );
  }
}

class _FormlyMarkPainter extends CustomPainter {
  const _FormlyMarkPainter({required this.inverted});

  final bool inverted;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final primaryStroke = inverted ? AppColors.navyPrimary : AppColors.white;
    final secondaryStroke =
        inverted ? AppColors.navyMedium.withValues(alpha: 0.42) : AppColors.white.withValues(alpha: 0.45);
    final badgeColor =
        inverted ? const Color(0xFF1D4E89) : const Color(0xFF8AB4F8);
    final checkColor = inverted ? AppColors.white : AppColors.navyDeep;

    final barPaint = Paint()
      ..color = primaryStroke
      ..style = PaintingStyle.fill;

    final subtleBarPaint = Paint()
      ..color = secondaryStroke
      ..style = PaintingStyle.fill;

    // Document card outline inside the logo badge
    final docRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.24, h * 0.20, w * 0.48, h * 0.58),
      Radius.circular(w * 0.08),
    );
    final docOutline = Paint()
      ..color = primaryStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055;
    canvas.drawRRect(docRect, docOutline);

    // Top strong form bar (title field)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.33, h * 0.32, w * 0.30, h * 0.07),
        Radius.circular(w * 0.035),
      ),
      barPaint,
    );

    // Middle subtle form bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.33, h * 0.455, w * 0.24, h * 0.062),
        Radius.circular(w * 0.031),
      ),
      subtleBarPaint,
    );

    // Bottom subtle form bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.33, h * 0.58, w * 0.16, h * 0.062),
        Radius.circular(w * 0.031),
      ),
      subtleBarPaint,
    );

    // Circular completion checkmark badge overlapping bottom-right corner
    final badgeCenter = Offset(w * 0.70, h * 0.69);
    final badgeRadius = w * 0.165;

    final haloPaint = Paint()
      ..color = inverted ? AppColors.white : AppColors.navyPrimary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(badgeCenter, badgeRadius + w * 0.035, haloPaint);

    final badgePaint = Paint()
      ..color = badgeColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(badgeCenter, badgeRadius, badgePaint);

    final checkPath = Path()
      ..moveTo(badgeCenter.dx - badgeRadius * 0.42, badgeCenter.dy + badgeRadius * 0.02)
      ..lineTo(badgeCenter.dx - badgeRadius * 0.10, badgeCenter.dy + badgeRadius * 0.34)
      ..lineTo(badgeCenter.dx + badgeRadius * 0.46, badgeCenter.dy - badgeRadius * 0.28);

    final checkPaint = Paint()
      ..color = checkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.052
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(checkPath, checkPaint);
  }

  @override
  bool shouldRepaint(covariant _FormlyMarkPainter oldDelegate) =>
      oldDelegate.inverted != inverted;
}
