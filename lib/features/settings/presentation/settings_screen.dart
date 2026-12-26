import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/config/locale_controller.dart';
import '../../../app/config/preferences_controller.dart';
import '../../../app/config/theme.dart';
import '../../../core/services/app_update_service.dart';
import '../../../core/utils/localization_helpers.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/hatly_header_bar.dart';
import '../../../core/widgets/update_dialog.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../household/domain/category_model.dart';
import '../../household/presentation/household_controller.dart';
import 'widgets/household_settings_card.dart';
import 'widgets/settings_dialogs.dart';
import 'widgets/theme_selector_section.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _nameController = TextEditingController();
  bool _isCopied = false;
  bool _isCheckingUpdate = false;
  String _currentVersion = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(userProfileProvider).value;
      if (user != null) {
        _nameController.text = user.name;
      }
      _loadCurrentVersion();
    });
  }

  Future<void> _loadCurrentVersion() async {
    final version =
        await ref.read(appUpdateServiceProvider).getCurrentVersion();
    if (mounted) {
      setState(() => _currentVersion = version);
    }
  }

  Future<void> _checkForUpdatesManually() async {
    if (_isCheckingUpdate) return;
    setState(() => _isCheckingUpdate = true);
    final l10n = context.l10n;
    final updater = ref.read(appUpdateServiceProvider);
    try {
      final update = await updater.checkForUpdate(silent: false);
      if (!mounted) return;
      if (update != null) {
        await showAppUpdateDialog(context, update);
      } else {
        final version = _currentVersion.isNotEmpty
            ? _currentVersion
            : await updater.getCurrentVersion();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.upToDateMessage(version))),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.updateCheckFailed),
          backgroundColor: Colors.red.shade900,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isCheckingUpdate = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    setState(() => _isCopied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.inviteCodeCopiedClipboard),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isCopied = false);
    });
  }

  void _saveProfileName() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    ref.read(authControllerProvider.notifier).updateProfile(name);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.profileUpdated),
      ),
    );
  }

  Future<void> _showAddSubgroupDialog() async {
    await showDialog(
      context: context,
      builder: (_) => AddSubgroupDialog(
        onAdd: (groupName) {
          ref.read(householdControllerProvider.notifier).addSubgroup(groupName);
        },
      ),
    );
  }

  Future<void> _showCategoryEditorDialog(
    List<CategoryModel> existingCategories, {
    CategoryModel? initialCategory,
  }) async {
    await showDialog(
      context: context,
      builder: (_) => CategoryEditorDialog(
        initialCategory: initialCategory,
        onSave: (savedCat) {
          final updated = initialCategory == null
              ? [...existingCategories, savedCat]
              : existingCategories
                  .map((c) => c.id == initialCategory.id ? savedCat : c)
                  .toList();
          ref.read(householdControllerProvider.notifier).updateCategories(updated);
        },
      ),
    );
  }

  void _deleteCategory(
    CategoryModel cat,
    List<CategoryModel> existingCategories,
  ) {
    final updatedList =
        existingCategories.where((c) => c.id != cat.id).toList();
    ref.read(householdControllerProvider.notifier).updateCategories(updatedList);
  }

  Future<void> _showSubgroupAssignmentDialog(
    UserModel member,
    Map<String, List<String>> subgroups,
  ) async {
    await showDialog(
      context: context,
      builder: (_) => AssignSubgroupDialog(
        member: member,
        subgroups: subgroups,
        onSave: (updatedSubgroups) {
          ref
              .read(householdControllerProvider.notifier)
              .updateSubgroups(updatedSubgroups);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(userProfileProvider, (_, next) {
      if (_nameController.text.isEmpty && next.value != null) {
        _nameController.text = next.value!.name;
      }
    });

    final userState = ref.watch(userProfileProvider);
    final householdState = ref.watch(currentHouseholdProvider);
    final pendingState = ref.watch(pendingMembersProvider);
    final membersState = ref.watch(householdMembersProvider);

    final currentUser = userState.value;
    final household = householdState.value;

    final isOwner = currentUser != null &&
        household != null &&
        (currentUser.uid == household.adminId);

    final l10n = context.l10n;
    final activeLocale = ref.watch(activeLocaleProvider);
    final categories =
        household?.activeCategories ?? CategoryModel.defaultCategories;
    final currentTheme = ref.watch(activeThemeProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            HatlyHeaderBar(title: l10n.settingsHeader),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: 120,
                ),
                children: [
                  _buildUserProfileCard(currentUser, isOwner, currentTheme),
                  const SizedBox(height: 20),
                  _buildLanguageCard(activeLocale, currentTheme),
                  if (isOwner) ...[
                    const SizedBox(height: 20),
                    _buildKeyboardPreferenceCard(),
                  ],
                  const SizedBox(height: 20),
                  ThemeSelectorSection(currentTheme: currentTheme),
                  if (household != null) ...[
                    const SizedBox(height: 20),
                    HouseholdSettingsCard(
                      household: household,
                      isOwner: isOwner,
                      isCopied: _isCopied,
                      pendingState: pendingState,
                      membersState: membersState,
                      currentTheme: currentTheme,
                      onCopyInviteCode: _copyCode,
                      onAddSubgroup: _showAddSubgroupDialog,
                      onAssignSubgroup: _showSubgroupAssignmentDialog,
                    ),
                    if (isOwner) ...[
                      const SizedBox(height: 20),
                      _buildCategoryCard(categories, currentTheme),
                    ],
                  ],
                  const SizedBox(height: 20),
                  _buildAppUpdatesCard(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageCard(
    Locale activeLocale,
    ThemePreset currentTheme,
  ) {
    final l10n = context.l10n;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    final isArabic = activeLocale.languageCode == 'ar';

    Widget optionPill({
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
              borderRadius: BorderRadius.circular(14),
              onTap: onTap,
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? primaryColor
                      : AppTheme.subtleFillOf(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? primaryColor : AppTheme.glassBorderOf(context),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isSelected) ...[
                      Icon(Icons.check_rounded, size: 16, color: onPrimary),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? onPrimary : AppTheme.textPrimaryOf(context),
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
                  color: primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.translate_rounded,
                  color: primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.languageTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                    ),
                    Text(
                      l10n.languageSubtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondaryOf(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              optionPill(
                label: l10n.languageEnglish,
                isSelected: !isArabic,
                onTap: () => ref
                    .read(localeControllerProvider.notifier)
                    .setLocale(const Locale('en')),
              ),
              const SizedBox(width: 12),
              optionPill(
                label: l10n.languageArabic,
                isSelected: isArabic,
                onTap: () => ref
                    .read(localeControllerProvider.notifier)
                    .setLocale(const Locale('ar')),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserProfileCard(
    UserModel? currentUser,
    bool isOwner,
    ThemePreset currentTheme,
  ) {
    final l10n = context.l10n;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n.myProfileUpper,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textSecondaryOf(context),
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isOwner
                      ? primaryColor.withValues(alpha: 0.15)
                      : AppTheme.controlFillOf(context),
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(
                    color: isOwner ? primaryColor : AppTheme.glassBorderOf(context),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isOwner
                          ? Icons.workspace_premium_rounded
                          : Icons.shopping_bag_outlined,
                      size: 13,
                      color: isOwner ? primaryColor : AppTheme.textSecondaryOf(context),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isOwner ? l10n.owner : l10n.shopper,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isOwner ? primaryColor : AppTheme.textSecondaryOf(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryColor.withValues(alpha: 0.15),
                  border: Border.all(color: primaryColor, width: 1.5),
                ),
                child: Center(
                  child: Text(
                    currentUser?.name.isNotEmpty == true
                        ? currentUser!.name[0].toUpperCase()
                        : 'U',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      color: primaryColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentUser?.name ?? l10n.userFallback,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentUser?.email ?? '',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondaryOf(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameController,
                  style: TextStyle(color: AppTheme.textPrimaryOf(context)),
                  decoration: InputDecoration(
                    labelText: l10n.displayName,
                    hintText: l10n.yourNameHint,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: onPrimary,
                  minimumSize: const Size(80, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _saveProfileName,
                child: Text(
                  l10n.save,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: AppTheme.errorRedOf(context).withValues(alpha: 0.45),
              ),
              minimumSize: const Size(double.infinity, 44),
            ),
            onPressed: () {
              ref.read(authControllerProvider.notifier).signOut();
            },
            icon: Icon(
              Icons.logout_rounded,
              color: AppTheme.errorRedOf(context),
              size: 18,
            ),
            label: Text(
              l10n.signOut,
              style: TextStyle(color: AppTheme.errorRedOf(context)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(
    List<CategoryModel> categories,
    ThemePreset currentTheme,
  ) {
    final l10n = context.l10n;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n.storeCategoriesUpper,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textSecondaryOf(context),
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _showCategoryEditorDialog(categories),
                icon: Icon(Icons.add_rounded, size: 16, color: primaryColor),
                label: Text(
                  l10n.addCategory,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...categories.map((cat) {
            final catColor = Color(
              int.parse(cat.colorHex.replaceFirst('#', '0xFF')),
            );
            final catLabel = localizedCategoryName(l10n, cat);

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.subtleFillOf(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.subtleBorderOf(context)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: catColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      catLabel,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.editCategoryTooltip(catLabel),
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: AppTheme.textSecondaryOf(context),
                    ),
                    onPressed: () => _showCategoryEditorDialog(
                      categories,
                      initialCategory: cat,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.deleteCategoryTooltip(catLabel),
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: AppTheme.errorRedOf(context),
                    ),
                    onPressed: () => _deleteCategory(cat, categories),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildKeyboardPreferenceCard() {
    final l10n = context.l10n;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final keepOpen = ref.watch(keepKeyboardOpenProvider);

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        activeThumbColor: primaryColor,
        secondary: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.keyboard_rounded, color: primaryColor, size: 20),
        ),
        title: Text(
          l10n.keepKeyboardOpenTitle,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimaryOf(context),
          ),
        ),
        subtitle: Text(
          l10n.keepKeyboardOpenSubtitle,
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondaryOf(context),
          ),
        ),
        value: keepOpen,
        onChanged: (val) =>
            ref.read(keepKeyboardOpenProvider.notifier).setKeepOpen(val),
      ),
    );
  }

  Widget _buildAppUpdatesCard() {
    final l10n = context.l10n;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.system_update_rounded,
                  color: primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.appUpdatesTitle,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.currentVersionLabel(
                        _currentVersion.isNotEmpty ? _currentVersion : '...',
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondaryOf(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: _isCheckingUpdate ? null : _checkForUpdatesManually,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            child: _isCheckingUpdate
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: onPrimary,
                    ),
                  )
                : Text(l10n.checkForUpdates),
          ),
        ],
      ),
    );
  }
}
