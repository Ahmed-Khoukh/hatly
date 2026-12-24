import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'locale_controller.dart';
import 'theme_presets.dart';

const String _kActiveThemePrefKey = 'hatly_active_theme_id';
const String _kThemeBrightnessPrefKey = 'hatly_theme_brightness';

/// StateNotifier that manages the active [ThemePreset] and saves selection to [SharedPreferences].
class ThemeController extends StateNotifier<ThemePreset> {
  ThemeController() : super(ThemePreset.emeraldSlate) {
    _loadSavedTheme();
  }

  Future<void> _loadSavedTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedId = prefs.getString(_kActiveThemePrefKey);
      if (savedId != null) {
        state = ThemePreset.fromId(savedId);
      }
    } catch (_) {
      // Fallback silently to default emerald slate on error
    }
  }

  Future<void> setTheme(ThemePreset preset) async {
    state = preset;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kActiveThemePrefKey, preset.id);
    } catch (_) {}
  }
}

/// StateNotifier that manages Dark / Light [Brightness] and persists it in [SharedPreferences].
class BrightnessController extends StateNotifier<Brightness> {
  BrightnessController() : super(Brightness.dark) {
    _loadSavedBrightness();
  }

  Future<void> _loadSavedBrightness() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_kThemeBrightnessPrefKey);
      if (saved == 'light') {
        state = Brightness.light;
      } else if (saved == 'dark') {
        state = Brightness.dark;
      }
    } catch (_) {
      // Fallback silently to dark mode on error
    }
  }

  Future<void> setBrightness(Brightness brightness) async {
    state = brightness;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kThemeBrightnessPrefKey,
        brightness == Brightness.light ? 'light' : 'dark',
      );
    } catch (_) {}
  }
}

/// Provider for managing and mutating the active theme preset.
final themeControllerProvider =
    StateNotifierProvider<ThemeController, ThemePreset>((ref) {
  return ThemeController();
});

/// Provider for managing and mutating Dark / Light mode.
final brightnessControllerProvider =
    StateNotifierProvider<BrightnessController, Brightness>((ref) {
  return BrightnessController();
});

/// Convenience provider for reading the current active [ThemePreset].
final activeThemeProvider = Provider<ThemePreset>((ref) {
  return ref.watch(themeControllerProvider);
});

/// Convenience provider for reading the current active [Brightness].
final activeBrightnessProvider = Provider<Brightness>((ref) {
  return ref.watch(brightnessControllerProvider);
});

/// Convenience provider for reading the current active background [Gradient].
final activeGradientProvider = Provider<Gradient>((ref) {
  final theme = ref.watch(activeThemeProvider);
  final brightness = ref.watch(activeBrightnessProvider);
  final locale = ref.watch(activeLocaleProvider);
  final textDirection =
      locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr;
  return theme.backgroundGradientFor(
    brightness,
    textDirection: textDirection,
  );
});
