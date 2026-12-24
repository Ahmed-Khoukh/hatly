import 'package:flutter/material.dart';

export 'theme_presets.dart';
export 'theme_controller.dart';

class AppTheme {
  AppTheme._();

  // Emerald Slate Dark Glassmorphism Palette Tokens (kept for backwards compatibility)
  static const Color backgroundCanvas = Color(0xFF081425);
  static const Color surfaceContainer = Color(0xFF152031);
  static const Color primaryEmerald = Color(0xFF64DD91);
  static const Color secondaryMint = Color(0xFF45DFA4);
  static const Color deepSlate = Color(0xFF1E293B);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);

  static const Color glassFill = Color(0x26FFFFFF); // 15% White opacity
  static const Color glassBorder = Color(0x66FFFFFF); // 40% White opacity
  static const Color errorRed = Color(0xFFFFB4AB);

  // Light Mode Palette Tokens
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightSurfaceContainer = Color(0xFFFFFFFF);
  static const Color lightGlassFill = Color(0xC7FFFFFF); // 78% White frosted
  static const Color lightGlassBorder = Color(0x260F172A); // 15% Slate border
  static const Color lightSubtleFill = Color(0x0A0F172A); // 4% Slate tint
  static const Color lightSubtleBorder = Color(0x1A0F172A); // 10% Slate border
  static const Color lightErrorRed = Color(0xFFDC2626);

  // Brightness-aware semantic helpers
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color textPrimaryOf(BuildContext context) =>
      isDark(context) ? textPrimary : lightTextPrimary;

  static Color textSecondaryOf(BuildContext context) =>
      isDark(context) ? textSecondary : lightTextSecondary;

  static Color surfaceContainerOf(BuildContext context) => isDark(context)
      ? Theme.of(context).colorScheme.surface
      : lightSurfaceContainer;

  static Color glassFillOf(BuildContext context) =>
      isDark(context) ? const Color(0x14FFFFFF) : lightGlassFill;

  static Color glassBorderOf(BuildContext context) =>
      isDark(context) ? const Color(0x33FFFFFF) : lightGlassBorder;

  static Color subtleFillOf(BuildContext context) =>
      isDark(context) ? const Color(0x0DFFFFFF) : lightSubtleFill;

  static Color subtleBorderOf(BuildContext context) =>
      isDark(context) ? const Color(0x1AF8FAFC) : lightSubtleBorder;

  static Color errorRedOf(BuildContext context) =>
      isDark(context) ? errorRed : lightErrorRed;

  /// Slightly higher-opacity overlay fill for segmented switchers, icon wells, and tracks.
  static Color controlFillOf(BuildContext context) =>
      isDark(context) ? const Color(0x1AFFFFFF) : const Color(0x120F172A);

  /// Subtle border for progress tracks and secondary pills.
  static Color controlBorderOf(BuildContext context) =>
      isDark(context) ? const Color(0x24FFFFFF) : const Color(0x1F0F172A);
}
