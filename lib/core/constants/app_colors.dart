import 'package:flutter/material.dart';

/// Design tokens extracted from the approved FitPose UI mockups
/// (chat/coach screen, dashboard screen, weekly progress screen).
/// Keep every screen/widget colored from THIS file — no inline hex codes
/// elsewhere, so the design can be re-themed in one place later.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFFF0F0F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF5F5F5);

  static const Color primary = Color(0xFFE8623D); // coral/orange accent
  static const Color primaryDark = Color(0xFFD9502C);

  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF8A8A8A);

  static const Color ringTrack = Color(0xFFE6E6E6);
  static const Color navBarDark = Color(0xFF2B2B2B);

  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFE8623D);
  static const Color error = Color(0xFFE74C3C);
}
