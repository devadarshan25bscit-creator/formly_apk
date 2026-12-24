import 'package:flutter/material.dart';

/// Consistent 4pt/8pt spacing, border-radius, and padding tokens for Formly.
class AppSpacing {
  AppSpacing._();

  // Base scale
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;

  // Border radii
  static const double radiusSm = 12;
  static const double radiusMd = 14;
  static const double radiusLg = 20;
  static const double radiusXl = 24;
  static const double radiusPill = 999;

  // Reusable EdgeInsets
  static const EdgeInsets screenPadding = EdgeInsets.fromLTRB(lg, md, lg, xl + xxs);
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets compactCardPadding = EdgeInsets.all(md);
  static const EdgeInsets dialogPadding = EdgeInsets.all(xl);
  static const EdgeInsets inputPadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: 14,
  );
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(
    horizontal: xl,
    vertical: 15,
  );
}
