import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/config/theme.dart';
import '../../../../core/utils/localization_helpers.dart';
import '../../../../core/widgets/glass_card.dart';

class ThemeSelectorSection extends ConsumerWidget {
  final ThemePreset currentTheme;

  const ThemeSelectorSection({
    super.key,
    required this.currentTheme,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final activeBrightness = ref.watch(activeBrightnessProvider);
    final isDark = activeBrightness == Brightness.dark;
    final activePrimary = currentTheme.primaryFor(activeBrightness);
    final activeOnPrimary = Theme.of(context).colorScheme.onPrimary;
    final activeName =
        localizedThemeName(l10n, currentTheme.id, currentTheme.name);

    Widget modePill({
      required IconData icon,
      required String label,
      required bool isSelected,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: Semantics(
          button: true,
          selected: isSelected,
          label: label,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                constraints: const BoxConstraints(minHeight: 44),
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                decoration: BoxDecoration(
                  color: isSelected ? activePrimary : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 16,
                      color: isSelected
                          ? activeOnPrimary
                          : AppTheme.textSecondaryOf(context),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? activeOnPrimary
                              : AppTheme.textPrimaryOf(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: activePrimary.withValues(alpha: isDark ? 0.15 : 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.palette_outlined,
                  color: AppTheme.textPrimaryOf(context),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.themeSectionTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                    ),
                    Text(
                      l10n.themeActiveLabel(currentTheme.emoji, activeName),
                      style: TextStyle(
                        fontSize: 12,
                        color: activePrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Dark / Light Segmented Toggle
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppTheme.controlFillOf(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.subtleBorderOf(context)),
            ),
            child: Row(
              children: [
                modePill(
                  icon: Icons.dark_mode_rounded,
                  label: l10n.themeModeDark,
                  isSelected: isDark,
                  onTap: () => ref
                      .read(brightnessControllerProvider.notifier)
                      .setBrightness(Brightness.dark),
                ),
                modePill(
                  icon: Icons.light_mode_rounded,
                  label: l10n.themeModeLight,
                  isSelected: !isDark,
                  onTap: () => ref
                      .read(brightnessControllerProvider.notifier)
                      .setBrightness(Brightness.light),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.themeSectionDesc,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondaryOf(context),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 125,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ThemePreset.allPresets.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final preset = ThemePreset.allPresets[index];
                final isSelected = preset.id == currentTheme.id;
                final presetPrimary = preset.primaryFor(activeBrightness);
                final presetSecondary = preset.secondaryFor(activeBrightness);
                final presetName =
                    localizedThemeName(l10n, preset.id, preset.name);
                final presetSubtitle =
                    localizedThemeSubtitle(l10n, preset.id, preset.subtitle);
                final cardTextPrimary =
                    isDark ? AppTheme.textPrimary : AppTheme.lightTextPrimary;
                final cardTextSecondary = isDark
                    ? AppTheme.textSecondary
                    : AppTheme.lightTextSecondary;

                return Semantics(
                  button: true,
                  selected: isSelected,
                  label: l10n.switchThemeLabel(presetName),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      ref
                          .read(themeControllerProvider.notifier)
                          .setTheme(preset);
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n.themeSwitched(preset.emoji, presetName),
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    child: AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 250),
                      width: 145,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient:
                            preset.backgroundGradientFor(activeBrightness),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? presetPrimary
                              : AppTheme.glassBorderOf(context),
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: presetPrimary.withValues(
                                    alpha: isDark ? 0.35 : 0.22,
                                  ),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : [],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                preset.emoji,
                                style: const TextStyle(fontSize: 20),
                              ),
                              if (isSelected)
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: presetPrimary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.check,
                                    size: 12,
                                    color: isDark
                                        ? const Color(0xFF000000)
                                        : Colors.white,
                                  ),
                                )
                              else
                                Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: presetPrimary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: presetSecondary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                presetName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: cardTextPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                presetSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: cardTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
