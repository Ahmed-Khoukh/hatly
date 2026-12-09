import 'package:flutter/material.dart';

export 'theme_presets.dart';
export 'theme_controller.dart';

class AppTheme {
  AppTheme._();

  // Emerald Slate Glassmorphism Palette Tokens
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
}
