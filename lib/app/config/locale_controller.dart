import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kAppLocalePrefKey = 'hatly_app_locale';

/// Supported app locales.
const List<Locale> kSupportedAppLocales = [
  Locale('en'),
  Locale('ar'),
];

/// Manages the active [Locale] and persists selection in [SharedPreferences].
class LocaleController extends StateNotifier<Locale> {
  LocaleController() : super(const Locale('en')) {
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_kAppLocalePrefKey);
      if (savedCode == 'ar' || savedCode == 'en') {
        state = Locale(savedCode!);
      }
    } catch (_) {
      // Fallback silently to English on error
    }
  }

  Future<void> setLocale(Locale locale) async {
    final normalized =
        locale.languageCode == 'ar' ? const Locale('ar') : const Locale('en');
    state = normalized;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kAppLocalePrefKey, normalized.languageCode);
    } catch (_) {}
  }
}

/// Provider for managing and mutating the active app locale.
final localeControllerProvider =
    StateNotifierProvider<LocaleController, Locale>((ref) {
  return LocaleController();
});

/// Convenience provider for reading the current active [Locale].
final activeLocaleProvider = Provider<Locale>((ref) {
  return ref.watch(localeControllerProvider);
});
