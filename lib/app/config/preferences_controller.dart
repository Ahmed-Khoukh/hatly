import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kKeepKeyboardOpenPrefKey = 'hatly_keep_keyboard_open';

/// Persists whether the keyboard stays open after adding an item.
class KeepKeyboardOpenController extends StateNotifier<bool> {
  KeepKeyboardOpenController() : super(true) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getBool(_kKeepKeyboardOpenPrefKey);
      if (saved != null) {
        state = saved;
      }
    } catch (_) {}
  }

  Future<void> setKeepOpen(bool value) async {
    state = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kKeepKeyboardOpenPrefKey, value);
    } catch (_) {}
  }
}

final keepKeyboardOpenProvider =
    StateNotifierProvider<KeepKeyboardOpenController, bool>((ref) {
  return KeepKeyboardOpenController();
});
