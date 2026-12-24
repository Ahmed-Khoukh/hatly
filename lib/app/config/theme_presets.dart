import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Defines an immutable design theme preset for Hatly with both Dark and Light variants.
class ThemePreset {
  final String id;
  final String name;
  final String subtitle;
  final String emoji;
  final Color primary;
  final Color secondary;
  final Color backgroundCanvas;
  final Color surfaceContainer;
  final Color textPrimary;
  final Color textSecondary;
  final Color errorRed;
  final List<Color> gradientColors;
  final List<double> gradientStops;
  final AlignmentGeometry gradientCenter;
  final double gradientRadius;

  // Light mode tokens (WCAG-AA contrast on frosted light surfaces)
  final Color lightPrimary;
  final Color lightSecondary;
  final Color lightBackgroundCanvas;
  final List<Color> lightGradientColors;

  const ThemePreset({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.emoji,
    required this.primary,
    required this.secondary,
    required this.backgroundCanvas,
    required this.surfaceContainer,
    this.textPrimary = const Color(0xFFF8FAFC),
    this.textSecondary = const Color(0xFF94A3B8),
    this.errorRed = const Color(0xFFFFB4AB),
    required this.gradientColors,
    required this.lightPrimary,
    required this.lightSecondary,
    required this.lightBackgroundCanvas,
    required this.lightGradientColors,
    this.gradientStops = const [0.0, 0.5, 1.0],
    this.gradientCenter = const AlignmentDirectional(-0.8, -0.9),
    this.gradientRadius = 1.3,
  });

  /// Primary accent color for the given [brightness].
  Color primaryFor(Brightness brightness) =>
      brightness == Brightness.dark ? primary : lightPrimary;

  /// Secondary accent color for the given [brightness].
  Color secondaryFor(Brightness brightness) =>
      brightness == Brightness.dark ? secondary : lightSecondary;

  /// Computed RadialGradient for dark scaffold and list backgrounds.
  Gradient get backgroundGradient => backgroundGradientFor(Brightness.dark);

  /// Computed RadialGradient for the given [brightness] and [textDirection].
  Gradient backgroundGradientFor(
    Brightness brightness, {
    TextDirection textDirection = TextDirection.ltr,
  }) =>
      RadialGradient(
        center: gradientCenter.resolve(textDirection),
        radius: gradientRadius,
        colors: brightness == Brightness.dark
            ? gradientColors
            : lightGradientColors,
        stops: gradientStops,
      );

  /// Generates the complete Material 3 [ThemeData] for this preset (default English/Dark).
  ThemeData get themeData => themeDataFor(const Locale('en'));

  /// Generates locale- and brightness-aware Material 3 [ThemeData]
  /// using Cairo for Arabic and Sora for English.
  ThemeData themeDataFor(
    Locale locale, {
    Brightness brightness = Brightness.dark,
  }) {
    final isDark = brightness == Brightness.dark;
    final isArabic = locale.languageCode == 'ar';

    final resolvedPrimary = primaryFor(brightness);
    final resolvedSecondary = secondaryFor(brightness);
    final resolvedBg = isDark ? backgroundCanvas : lightBackgroundCanvas;
    final resolvedSurface = isDark ? surfaceContainer : const Color(0xFFFFFFFF);
    final resolvedTextPrimary = isDark ? textPrimary : const Color(0xFF0F172A);
    final resolvedTextSecondary =
        isDark ? textSecondary : const Color(0xFF475569);
    final resolvedError = isDark ? errorRed : const Color(0xFFDC2626);
    final resolvedOnPrimary = _computeOnPrimary(resolvedPrimary);
    final resolvedInputFill =
        isDark ? const Color(0x1AFFFFFF) : const Color(0xD9FFFFFF);
    final resolvedInputBorder =
        isDark ? const Color(0x33FFFFFF) : const Color(0x260F172A);
    final resolvedInputBorderIdle =
        isDark ? const Color(0x66FFFFFF) : const Color(0x330F172A);
    final resolvedHint =
        isDark ? const Color(0xB394A3B8) : const Color(0xFF64748B);

    final baseTheme = isDark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);
    final localizedTextTheme = isArabic
        ? GoogleFonts.cairoTextTheme(baseTheme.textTheme)
        : GoogleFonts.soraTextTheme(baseTheme.textTheme);

    TextStyle fontStyle({
      Color? color,
      double? fontSize,
      FontWeight? fontWeight,
    }) {
      return isArabic
          ? GoogleFonts.cairo(
              color: color,
              fontSize: fontSize,
              fontWeight: fontWeight,
            )
          : GoogleFonts.sora(
              color: color,
              fontSize: fontSize,
              fontWeight: fontWeight,
            );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: resolvedBg,
      textTheme: localizedTextTheme.apply(
        bodyColor: resolvedTextPrimary,
        displayColor: resolvedTextPrimary,
      ),
      colorScheme: isDark
          ? ColorScheme.dark(
              primary: resolvedPrimary,
              secondary: resolvedSecondary,
              surface: resolvedSurface,
              error: resolvedError,
              onSurface: resolvedTextPrimary,
              onPrimary: resolvedOnPrimary,
            )
          : ColorScheme.light(
              primary: resolvedPrimary,
              secondary: resolvedSecondary,
              surface: resolvedSurface,
              error: resolvedError,
              onSurface: resolvedTextPrimary,
              onPrimary: resolvedOnPrimary,
            ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: resolvedTextPrimary),
        titleTextStyle: fontStyle(
          color: resolvedTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: resolvedInputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: resolvedInputBorderIdle, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: resolvedInputBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: resolvedPrimary, width: 1.5),
        ),
        labelStyle:
            fontStyle(color: resolvedTextSecondary, fontWeight: FontWeight.w500),
        hintStyle: fontStyle(color: resolvedHint),
        prefixIconColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? resolvedPrimary
              : resolvedTextSecondary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: resolvedPrimary,
          foregroundColor: resolvedOnPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: fontStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: resolvedInputFill,
        selectedColor: resolvedPrimary.withValues(alpha: isDark ? 0.2 : 0.14),
        secondarySelectedColor: resolvedPrimary,
        labelStyle:
            fontStyle(color: resolvedTextPrimary, fontWeight: FontWeight.w600),
        secondaryLabelStyle:
            fontStyle(color: resolvedPrimary, fontWeight: FontWeight.bold),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: resolvedInputBorder),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? resolvedSurface : const Color(0xFF1E293B),
        contentTextStyle: fontStyle(
          color: const Color(0xFFF8FAFC),
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isDark ? const Color(0x33FFFFFF) : const Color(0x1AFFFFFF),
            width: 1,
          ),
        ),
        elevation: 8,
        insetPadding: const EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: 90,
        ),
      ),
    );
  }

  static Color _computeOnPrimary(Color color) {
    final luminance = color.computeLuminance();
    return luminance > 0.4 ? const Color(0xFF041E12) : const Color(0xFFFFFFFF);
  }

  // ==========================================
  // 10 EXPERT CURATED THEME PRESETS (DARK + LIGHT)
  // ==========================================

  /// 1. Emerald Slate (Default)
  static const emeraldSlate = ThemePreset(
    id: 'emerald_slate',
    name: 'Emerald Slate',
    subtitle: 'Fresh & Modern Fintech',
    emoji: '🌿',
    primary: Color(0xFF64DD91),
    secondary: Color(0xFF45DFA4),
    backgroundCanvas: Color(0xFF081425),
    surfaceContainer: Color(0xFF152031),
    gradientColors: [
      Color(0xFF11253E),
      Color(0xFF081425),
      Color(0xFF040E1F),
    ],
    lightPrimary: Color(0xFF059669),
    lightSecondary: Color(0xFF10B981),
    lightBackgroundCanvas: Color(0xFFF1F7F4),
    lightGradientColors: [
      Color(0xFFE0F5EC),
      Color(0xFFF1F7F4),
      Color(0xFFF8FCFA),
    ],
  );

  /// 2. Cyber Violet
  static const cyberViolet = ThemePreset(
    id: 'cyber_violet',
    name: 'Cyber Violet',
    subtitle: 'Futuristic Neon Indigo',
    emoji: '💜',
    primary: Color(0xFFC084FC),
    secondary: Color(0xFFA855F7),
    backgroundCanvas: Color(0xFF130626),
    surfaceContainer: Color(0xFF220D40),
    gradientColors: [
      Color(0xFF2A114C),
      Color(0xFF130626),
      Color(0xFF090214),
    ],
    lightPrimary: Color(0xFF7C3AED),
    lightSecondary: Color(0xFF9333EA),
    lightBackgroundCanvas: Color(0xFFF6F2FD),
    lightGradientColors: [
      Color(0xFFEDE3FB),
      Color(0xFFF6F2FD),
      Color(0xFFFCFAFF),
    ],
  );

  /// 3. Oceanic Deep
  static const oceanicDeep = ThemePreset(
    id: 'oceanic_deep',
    name: 'Oceanic Deep',
    subtitle: 'Bioluminescent Cyan',
    emoji: '🌊',
    primary: Color(0xFF38BDF8),
    secondary: Color(0xFF0EA5E9),
    backgroundCanvas: Color(0xFF06172B),
    surfaceContainer: Color(0xFF0F2642),
    gradientColors: [
      Color(0xFF0E3054),
      Color(0xFF06172B),
      Color(0xFF020B16),
    ],
    lightPrimary: Color(0xFF0284C7),
    lightSecondary: Color(0xFF0EA5E9),
    lightBackgroundCanvas: Color(0xFFF0F7FC),
    lightGradientColors: [
      Color(0xFFDCEFFB),
      Color(0xFFF0F7FC),
      Color(0xFFF7FBFE),
    ],
  );

  /// 4. Sunset Mirage
  static const sunsetMirage = ThemePreset(
    id: 'sunset_mirage',
    name: 'Sunset Mirage',
    subtitle: 'Sunburst Amber & Copper',
    emoji: '🌅',
    primary: Color(0xFFFBBF24),
    secondary: Color(0xFFF59E0B),
    backgroundCanvas: Color(0xFF200C05),
    surfaceContainer: Color(0xFF35160A),
    gradientColors: [
      Color(0xFF421808),
      Color(0xFF200C05),
      Color(0xFF0F0502),
    ],
    lightPrimary: Color(0xFFB45309),
    lightSecondary: Color(0xFFD97706),
    lightBackgroundCanvas: Color(0xFFFDF6EC),
    lightGradientColors: [
      Color(0xFFFBE8CE),
      Color(0xFFFDF6EC),
      Color(0xFFFFFCF7),
    ],
  );

  /// 5. Obsidian AMOLED
  static const obsidianAmoled = ThemePreset(
    id: 'obsidian_amoled',
    name: 'Obsidian AMOLED',
    subtitle: 'True Black & Emerald',
    emoji: '🖤',
    primary: Color(0xFF10B981),
    secondary: Color(0xFF34D399),
    backgroundCanvas: Color(0xFF000000),
    surfaceContainer: Color(0xFF121214),
    gradientColors: [
      Color(0xFF1E1E22),
      Color(0xFF09090B),
      Color(0xFF000000),
    ],
    lightPrimary: Color(0xFF047857),
    lightSecondary: Color(0xFF059669),
    lightBackgroundCanvas: Color(0xFFF5F6F7),
    lightGradientColors: [
      Color(0xFFE8EAEB),
      Color(0xFFF5F6F7),
      Color(0xFFFFFFFF),
    ],
  );

  /// 6. Neon Sakura
  static const neonSakura = ThemePreset(
    id: 'neon_sakura',
    name: 'Neon Sakura',
    subtitle: 'Vivid Pink Rose Quartz',
    emoji: '🌸',
    primary: Color(0xFFF472B6),
    secondary: Color(0xFFEC4899),
    backgroundCanvas: Color(0xFF1D0613),
    surfaceContainer: Color(0xFF330D23),
    gradientColors: [
      Color(0xFF400E2C),
      Color(0xFF1D0613),
      Color(0xFF0C0208),
    ],
    lightPrimary: Color(0xFFBE185D),
    lightSecondary: Color(0xFFDB2777),
    lightBackgroundCanvas: Color(0xFFFDF2F7),
    lightGradientColors: [
      Color(0xFFFAE0EC),
      Color(0xFFFDF2F7),
      Color(0xFFFFF8FB),
    ],
  );

  /// 7. Matcha Forest
  static const matchaForest = ThemePreset(
    id: 'matcha_forest',
    name: 'Matcha Forest',
    subtitle: 'Calming Organic Green',
    emoji: '🍵',
    primary: Color(0xFF86EFAC),
    secondary: Color(0xFF4ADE80),
    backgroundCanvas: Color(0xFF0B190E),
    surfaceContainer: Color(0xFF152E1B),
    gradientColors: [
      Color(0xFF1C3A24),
      Color(0xFF0B190E),
      Color(0xFF030A05),
    ],
    lightPrimary: Color(0xFF15803D),
    lightSecondary: Color(0xFF16A34A),
    lightBackgroundCanvas: Color(0xFFF2F8F3),
    lightGradientColors: [
      Color(0xFFE1F2E4),
      Color(0xFFF2F8F3),
      Color(0xFFF9FCF9),
    ],
  );

  /// 8. Tokyo Crimson
  static const tokyoCrimson = ThemePreset(
    id: 'tokyo_crimson',
    name: 'Tokyo Crimson',
    subtitle: 'Smoked Velvet & Coral',
    emoji: '⚡',
    primary: Color(0xFFF87171),
    secondary: Color(0xFFEF4444),
    backgroundCanvas: Color(0xFF1A0A0C),
    surfaceContainer: Color(0xFF2E1216),
    gradientColors: [
      Color(0xFF3B161B),
      Color(0xFF1A0A0C),
      Color(0xFF0B0304),
    ],
    lightPrimary: Color(0xFFDC2626),
    lightSecondary: Color(0xFFEF4444),
    lightBackgroundCanvas: Color(0xFFFDF3F3),
    lightGradientColors: [
      Color(0xFFFADEDE),
      Color(0xFFFDF3F3),
      Color(0xFFFFF9F9),
    ],
  );

  /// 9. Royal Sovereign
  static const royalSovereign = ThemePreset(
    id: 'royal_sovereign',
    name: 'Royal Sovereign',
    subtitle: 'Imperial Gold & Amethyst',
    emoji: '👑',
    primary: Color(0xFFFACC15),
    secondary: Color(0xFFEAB308),
    backgroundCanvas: Color(0xFF110E38),
    surfaceContainer: Color(0xFF1F1A57),
    gradientColors: [
      Color(0xFF28216E),
      Color(0xFF110E38),
      Color(0xFF060517),
    ],
    lightPrimary: Color(0xFFA16207),
    lightSecondary: Color(0xFFCA8A04),
    lightBackgroundCanvas: Color(0xFFF6F4FC),
    lightGradientColors: [
      Color(0xFFE9E4F9),
      Color(0xFFF6F4FC),
      Color(0xFFFBF9E8),
    ],
  );

  /// 10. Nordic Glacier
  static const nordicGlacier = ThemePreset(
    id: 'nordic_glacier',
    name: 'Nordic Glacier',
    subtitle: 'Frosted Arctic Slate',
    emoji: '🧊',
    primary: Color(0xFF67E8F9),
    secondary: Color(0xFF22D3EE),
    backgroundCanvas: Color(0xFF0F1820),
    surfaceContainer: Color(0xFF1A2A38),
    gradientColors: [
      Color(0xFF223647),
      Color(0xFF0F1820),
      Color(0xFF060B10),
    ],
    lightPrimary: Color(0xFF0E7490),
    lightSecondary: Color(0xFF0891B2),
    lightBackgroundCanvas: Color(0xFFEFF7F9),
    lightGradientColors: [
      Color(0xFFD8EEF3),
      Color(0xFFEFF7F9),
      Color(0xFFF7FCFD),
    ],
  );

  /// All 10 available themes in order.
  static const List<ThemePreset> allPresets = [
    emeraldSlate,
    cyberViolet,
    oceanicDeep,
    sunsetMirage,
    obsidianAmoled,
    neonSakura,
    matchaForest,
    tokyoCrimson,
    royalSovereign,
    nordicGlacier,
  ];

  static ThemePreset fromId(String? id) {
    if (id == null) return emeraldSlate;
    return allPresets.firstWhere(
      (p) => p.id == id,
      orElse: () => emeraldSlate,
    );
  }
}
