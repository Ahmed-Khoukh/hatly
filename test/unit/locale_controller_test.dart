import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatly/app/config/locale_controller.dart';
import 'package:hatly/app/config/preferences_controller.dart';
import 'package:hatly/core/utils/localization_helpers.dart';
import 'package:hatly/features/household/domain/category_model.dart';
import 'package:hatly/l10n/app_localizations_ar.dart';
import 'package:hatly/l10n/app_localizations_en.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Localization & LocaleController Unit Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('LocaleController defaults to English and persists Arabic selection', () async {
      final controller = LocaleController();
      expect(controller.state.languageCode, 'en');

      await controller.setLocale(const Locale('ar'));
      expect(controller.state.languageCode, 'ar');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('hatly_app_locale'), 'ar');

      // Reload into a new instance
      final reloaded = LocaleController();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(reloaded.state.languageCode, 'ar');
    });

    test('LocaleController normalizes unsupported locales to English', () async {
      final controller = LocaleController();
      await controller.setLocale(const Locale('fr'));
      expect(controller.state.languageCode, 'en');
    });

    test('localizedAssigneeName maps canonical All across English and Arabic', () {
      final en = AppLocalizationsEn();
      final ar = AppLocalizationsAr();

      expect(localizedAssigneeName(en, 'All', 'All Family'), 'All Family');
      expect(localizedAssigneeName(ar, 'All', 'All Family'), 'كل العائلة');
      expect(localizedAssigneeName(en, 'All', 'كل العائلة'), 'All Family');
      // Custom member/subgroup names remain untouched
      expect(localizedAssigneeName(ar, 'uid_123', 'Ahmed'), 'Ahmed');
      expect(localizedAssigneeName(en, 'Sons', 'Sons Subgroup'), 'Sons Subgroup');
      // Empty assignedTo maps to localized draft label
      expect(localizedAssigneeName(en, '', ''), 'Draft (unassigned)');
      expect(localizedAssigneeName(ar, '', ''), 'مسودة (غير مُعينة)');
    });

    test('KeepKeyboardOpenController defaults true and persists false', () async {
      final controller = KeepKeyboardOpenController();
      expect(controller.state, isTrue);

      await controller.setKeepOpen(false);
      expect(controller.state, isFalse);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('hatly_keep_keyboard_open'), isFalse);

      final reloaded = KeepKeyboardOpenController();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(reloaded.state, isFalse);
    });

    test('localizedCategoryName localizes defaults and preserves custom names', () {
      final en = AppLocalizationsEn();
      final ar = AppLocalizationsAr();

      const supermarket = CategoryModel(
        id: 'supermarket',
        name: 'Supermarket',
        colorHex: '#64DD91',
        iconName: 'shopping_cart',
      );
      const custom = CategoryModel(
        id: 'custom_1',
        name: 'Carrefour Express',
        colorHex: '#38BDF8',
        iconName: 'shopping_cart',
      );

      expect(localizedCategoryName(en, supermarket), 'Supermarket');
      expect(localizedCategoryName(ar, supermarket), 'سوبرماركت');
      expect(localizedCategoryName(ar, custom), 'Carrefour Express');
    });
  });
}
