import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import 'app_spacing.dart';

/// Material 3 window size classes tailored for Android phones, foldables, and tablets.
enum ScreenSizeClass {
  /// Compact phones (< 600dp width).
  compact,

  /// Large foldables, small tablets, and landscape phones (600dp – 839dp).
  medium,

  /// Tablets and expanded landscape layouts (>= 840dp).
  expanded,
}

/// Shared responsive spacing, font-scale, and grid-column helpers for Formly.
class ResponsiveLayout {
  ResponsiveLayout._();

  static const double narrowPhoneBreakpoint = 360;
  static const double mediumBreakpoint = 600;
  static const double expandedBreakpoint = AppConstants.wideBreakpoint;

  /// Returns the Material 3 window size class for the current screen width.
  static ScreenSizeClass sizeClassOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= expandedBreakpoint) return ScreenSizeClass.expanded;
    if (width >= mediumBreakpoint) return ScreenSizeClass.medium;
    return ScreenSizeClass.compact;
  }

  /// True on very compact Android phones (e.g. 320dp – 359dp wide).
  static bool isNarrowPhone(BuildContext context) =>
      MediaQuery.sizeOf(context).width < narrowPhoneBreakpoint;

  /// Current effective text scale factor (1.0 = default system size).
  static double textScaleOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1.0);

  /// True when the user has enabled large accessibility font scaling.
  static bool isLargeText(BuildContext context) => textScaleOf(context) >= 1.3;

  /// Responsive horizontal padding tuned for narrow phones, phones, and tablets.
  static double horizontalPaddingOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < narrowPhoneBreakpoint) return AppSpacing.sm + 2;
    if (width < mediumBreakpoint) return AppSpacing.md;
    if (width < expandedBreakpoint) return AppSpacing.lg;
    return AppSpacing.xl;
  }

  /// Responsive screen padding that scales gracefully from 320dp phones to tablets.
  static EdgeInsets screenPaddingOf(BuildContext context) {
    final h = horizontalPaddingOf(context);
    final sizeClass = sizeClassOf(context);
    final top = sizeClass == ScreenSizeClass.compact
        ? AppSpacing.sm + 2
        : AppSpacing.md;
    return EdgeInsets.fromLTRB(h, top, h, AppSpacing.xl + AppSpacing.xxs);
  }

  /// Responsive card padding giving narrow phones slightly tighter margins
  /// while keeping text breathable and readable.
  static EdgeInsets cardPaddingOf(
    BuildContext context, {
    bool compact = false,
  }) {
    final isNarrow = isNarrowPhone(context);
    if (compact) {
      return EdgeInsets.all(isNarrow ? AppSpacing.sm : AppSpacing.md);
    }
    return EdgeInsets.all(isNarrow ? AppSpacing.md : AppSpacing.lg);
  }

  /// Calculates an accessible column count considering both available width
  /// and the user's font scale so tiles never crush text or clip icons.
  static int adaptiveColumns({
    required double maxWidth,
    required double textScale,
    int compactCols = 2,
    int mediumCols = 3,
    int expandedCols = 3,
    double singleColumnThreshold = 330,
    double singleColumnTextScale = 1.55,
  }) {
    if (maxWidth < singleColumnThreshold ||
        (textScale >= singleColumnTextScale && maxWidth < 500)) {
      return 1;
    }
    if (maxWidth >= expandedBreakpoint) {
      return textScale >= 1.5 ? mediumCols : expandedCols;
    }
    if (maxWidth >= 680) {
      return textScale >= 1.5 ? compactCols : mediumCols;
    }
    return compactCols;
  }
}
