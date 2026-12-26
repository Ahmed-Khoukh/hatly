import 'package:flutter/widgets.dart';
import '../../features/household/domain/category_model.dart';
import '../../l10n/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

/// Localizes the canonical `'All'` / `'All Family'` assignee label on display
/// while preserving custom subgroup and member names verbatim.
String localizedAssigneeName(
  AppLocalizations l10n,
  String assignedTo,
  String assignedToName,
) {
  final targetClean = assignedTo.trim().toLowerCase();
  if (targetClean.isEmpty) {
    return l10n.draftUnassigned;
  }
  if (targetClean == 'all' ||
      targetClean == 'everyone' ||
      targetClean == 'household' ||
      targetClean == 'all family') {
    return l10n.allFamily;
  }
  return assignedToName;
}

/// Localizes built-in default categories on display while preserving
/// user-created or renamed custom categories verbatim.
String localizedCategoryName(
  AppLocalizations l10n,
  CategoryModel category,
) {
  final idClean = category.id.trim().toLowerCase();
  final nameClean = category.name.trim().toLowerCase();
  switch (idClean) {
    case 'supermarket':
      return nameClean == 'supermarket' ? l10n.catSupermarket : category.name;
    case 'pharmacy':
      return nameClean == 'pharmacy' ? l10n.catPharmacy : category.name;
    case 'bakery':
      return nameClean == 'bakery' ? l10n.catBakery : category.name;
    case 'butcher':
      return nameClean == 'butcher' ? l10n.catButcher : category.name;
    case 'other':
      return nameClean == 'other' ? l10n.catOther : category.name;
    default:
      return category.name;
  }
}

/// Returns a localized display name for built-in theme preset IDs.
String localizedThemeName(
  AppLocalizations l10n,
  String themeId,
  String fallback,
) {
  switch (themeId) {
    case 'emerald_slate':
      return l10n.themeEmeraldSlateName;
    case 'cyber_violet':
      return l10n.themeCyberVioletName;
    case 'oceanic_deep':
      return l10n.themeOceanicDeepName;
    case 'sunset_mirage':
      return l10n.themeSunsetMirageName;
    case 'obsidian_amoled':
      return l10n.themeObsidianAmoledName;
    case 'neon_sakura':
      return l10n.themeNeonSakuraName;
    case 'matcha_forest':
      return l10n.themeMatchaForestName;
    case 'tokyo_crimson':
      return l10n.themeTokyoCrimsonName;
    case 'royal_sovereign':
      return l10n.themeRoyalSovereignName;
    case 'nordic_glacier':
      return l10n.themeNordicGlacierName;
    default:
      return fallback;
  }
}

/// Returns a localized subtitle for built-in theme preset IDs.
String localizedThemeSubtitle(
  AppLocalizations l10n,
  String themeId,
  String fallback,
) {
  switch (themeId) {
    case 'emerald_slate':
      return l10n.themeEmeraldSlateSub;
    case 'cyber_violet':
      return l10n.themeCyberVioletSub;
    case 'oceanic_deep':
      return l10n.themeOceanicDeepSub;
    case 'sunset_mirage':
      return l10n.themeSunsetMirageSub;
    case 'obsidian_amoled':
      return l10n.themeObsidianAmoledSub;
    case 'neon_sakura':
      return l10n.themeNeonSakuraSub;
    case 'matcha_forest':
      return l10n.themeMatchaForestSub;
    case 'tokyo_crimson':
      return l10n.themeTokyoCrimsonSub;
    case 'royal_sovereign':
      return l10n.themeRoyalSovereignSub;
    case 'nordic_glacier':
      return l10n.themeNordicGlacierSub;
    default:
      return fallback;
  }
}
