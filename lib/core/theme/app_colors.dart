import 'package:flutter/material.dart';

/// Premium Navy Blue, White, and Light Grey design tokens for Formly.
class AppColors {
  AppColors._();

  // Core Navy Blue palette
  static const Color navyPrimary = Color(0xFF0F2547);
  static const Color navyDeep = Color(0xFF0A1931);
  static const Color navyMedium = Color(0xFF1E3A6D);
  static const Color navyTint = Color(0xFFEAF0F8);
  static const Color navyBright = Color(0xFF8AB4F8);

  // Neutral White & Light Grey palette
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightBackground = Color(0xFFF3F5F8);
  static const Color lightSurfaceMuted = Color(0xFFEEF1F6);
  static const Color lightBorder = Color(0xFFE1E6EE);
  static const Color lightTextPrimary = Color(0xFF101828);
  static const Color lightTextSecondary = Color(0xFF5B6779);

  // Midnight-Navy Dark Mode palette
  static const Color darkBackground = Color(0xFF0A1220);
  static const Color darkCard = Color(0xFF121D31);
  static const Color darkSurfaceMuted = Color(0xFF1A2842);
  static const Color darkBorder = Color(0xFF253552);
  static const Color darkTextPrimary = Color(0xFFF2F5FA);
  static const Color darkTextSecondary = Color(0xFFA0AEC0);

  // Cohesive category accents anchored to the navy palette
  static const Color profileAccent = Color(0xFF0F2547); // Deep Navy
  static const Color feedbackAccent = Color(0xFF1D4E89); // Royal Slate Blue
  static const Color surveyAccent = Color(0xFF334E68); // Steel Blue Grey

  // Semantic feedback
  static const Color success = Color(0xFF15803D);
  static const Color warning = Color(0xFFB45309);
  static const Color error = Color(0xFFDC2626);
}
