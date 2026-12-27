import 'package:flutter/material.dart';

/// Project 70 — "Minimalist Zenith" Design System Palette.
/// A highly polished, Apple-like minimal aesthetic.
/// Focuses on calm, frictionless colors, eliminating flashy borders and harsh contrasts.
class AppColors {
  AppColors._();

  // Primary Base Tokens — AMOLED & Dark Themes
  static const Color pureBlack = Color(0xFF000000);
  static const Color amoledBackground = Color(0xFF000000); // Pure OLED Black
  static const Color amoledSurface = Color(0xFF1C1C1E); // Soft Graphite
  static const Color amoledSurfaceSecondary = Color(0xFF2C2C2E);
  static const Color amoledBorder = Color(0x00000000); // Transparent for borderless look

  static const Color darkBackground = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF1C1C1E);
  static const Color darkSurfaceElevated = Color(0xFF2C2C2E);
  static const Color darkSurfaceBorder = Color(0x00000000);

  // Softened Text Colors to reduce eye strain
  static const Color textPrimary = Color(0xFFF2F2F7); // Softer than pure white
  static const Color textSecondary = Color(0xFFEBEBF5); // Muted secondary
  static const Color textTertiary = Color(0x99EBEBF5); // Transparent secondary
  static const Color textDisabled = Color(0xFF38383A);

  // Calm Ocean Blue Accent Tokens
  static const Color accent = Color(0xFF0A84FF);       // Carbon Blue
  static const Color accentHover = Color(0xFF409CFF);  // Hover
  static const Color accentLight = Color(0xFF409CFF);
  static const Color accentDark = Color(0xFF0060CE);
  static const Color accentMuted = Color(0x1E0A84FF);  // 12% subtle blue fill
  static const Color accentBorder = Color(0x3C0A84FF);   // Delicate blue outline
  static const Color accentGlow = Color(0x180A84FF);     // Ultra-subtle highlight

  // Semantic Status Tokens
  static const Color success = Color(0xFF30D158);      // Soft Mint Green
  static const Color successMuted = Color(0x1E30D158);
  static const Color warning = Color(0xFFFF9F0A);      // Soft Orange
  static const Color warningMuted = Color(0x1EFF9F0A);
  static const Color error = Color(0xFFFF453A);        // Soft Red
  static const Color errorMuted = Color(0x1EFF453A);

  // Light Theme Base Tokens
  static const Color lightBackground = Color(0xFFF2F2F7); // iOS System Gray 6
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFFFFFFF);
  static const Color lightSurfaceBorder = Color(0x00000000); // Borderless

  static const Color lightTextPrimary = Color(0xFF000000);
  static const Color lightTextSecondary = Color(0xFF3C3C43);
  static const Color lightTextTertiary = Color(0x993C3C43);

  // Theme Preset Palette Tokens
  static final Map<String, Color> themePresets = {
    'blue': const Color(0xFF0A84FF),
    'emerald': const Color(0xFF30D158),
    'indigo': const Color(0xFF5E5CE6),
    'cyan': const Color(0xFF32ADE6),
    'rose': const Color(0xFFFF453A),
  };

  // Aliases for compatibility
  static const Color background = darkBackground;
  static const Color surface = darkSurface;
  static const Color surfaceElevated = darkSurfaceElevated;
  static const Color surfaceBorder = darkSurfaceBorder;
  static const Color primaryAccent = accent;
  static const Color secondaryAccent = success;
  static const Color errorAccent = error;
  static const Color darkTextPrimary = textPrimary;
  static const Color darkTextSecondary = textSecondary;
  static const Color darkTextMuted = textTertiary;

  // Habit Grid Monochrome vs Active Button Tokens
  static const Color habitActiveBg = Color(0x1E0A84FF); // Soft blue tint
  static const Color habitActiveBorder = Color(0x00000000); // Flat
  static const Color habitInactiveBg = Color(0xFF1C1C1E); // Normal surface
  static const Color habitInactiveBorder = Color(0x00000000);

  // Chart Styling
  static const Color chartLine = Color(0xFF0A84FF);
  static const Color chartGrid = Color(0xFF2C2C2E);

  // Adaptive Dynamic Theme Helper Methods
  static Color getBackground(BuildContext context, {bool isAmoled = false}) {
    if (Theme.of(context).brightness == Brightness.light) return lightBackground;
    return isAmoled ? amoledBackground : darkBackground;
  }

  static Color getSurface(BuildContext context, {bool isAmoled = false}) {
    if (Theme.of(context).brightness == Brightness.light) return lightSurface;
    return isAmoled ? amoledSurface : darkSurface;
  }

  static Color getSurfaceElevated(BuildContext context, {bool isAmoled = false}) {
    if (Theme.of(context).brightness == Brightness.light) return lightSurfaceElevated;
    return isAmoled ? amoledSurfaceSecondary : darkSurfaceElevated;
  }

  static Color getBorder(BuildContext context, {bool isAmoled = false}) {
    if (Theme.of(context).brightness == Brightness.light) return lightSurfaceBorder;
    return isAmoled ? amoledBorder : darkSurfaceBorder;
  }

  static Color getTextPrimary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light
          ? lightTextPrimary
          : textPrimary;

  static Color getTextSecondary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light
          ? lightTextSecondary
          : textSecondary;

  static Color getTextTertiary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light
          ? lightTextTertiary
          : textTertiary;
}
