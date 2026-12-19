import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/config/theme.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/hatly_header_bar.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(userProfileProvider).value;
      if (user != null) {
        _nameController.text = user.name;
      }
    });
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
      const SnackBar(
        content: Text('Invite code copied to clipboard!'),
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
      const SnackBar(
        content: Text('Profile updated successfully!'),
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

    final categories =
        household?.activeCategories ?? CategoryModel.defaultCategories;
    final currentTheme = ref.watch(activeThemeProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const HatlyHeaderBar(title: 'Settings'),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserProfileCard(
    UserModel? currentUser,
    bool isOwner,
    ThemePreset currentTheme,
  ) {
    final primaryColor = currentTheme.primary;
    final onPrimary = currentTheme.themeData.colorScheme.onPrimary;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'MY PROFILE SETTINGS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.8,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isOwner
                      ? primaryColor.withValues(alpha: 0.15)
                      : const Color(0x1AFFFFFF),
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(
                    color: isOwner ? primaryColor : AppTheme.glassBorder,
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
                      color: isOwner ? primaryColor : AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isOwner ? 'Owner' : 'Shopper',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isOwner ? primaryColor : AppTheme.textSecondary,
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
                      currentUser?.name ?? 'User',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentUser?.email ?? '',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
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
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Display Name',
                    hintText: 'Your name',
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
                child: const Text(
                  'Save',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0x66F87171)),
              minimumSize: const Size(double.infinity, 44),
            ),
            onPressed: () {
              ref.read(authControllerProvider.notifier).signOut();
            },
            icon: const Icon(
              Icons.logout_rounded,
              color: AppTheme.errorRed,
              size: 18,
            ),
            label: const Text(
              'Sign Out',
              style: TextStyle(color: AppTheme.errorRed),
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
    final primaryColor = currentTheme.primary;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'STORE CATEGORIES',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.8,
                ),
              ),
              TextButton.icon(
                onPressed: () => _showCategoryEditorDialog(categories),
                icon: Icon(Icons.add_rounded, size: 16, color: primaryColor),
                label: Text(
                  'Add Category',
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

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0x0DFFFFFF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x1AF8FAFC)),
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
                      cat.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit category "${cat.name}"',
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: AppTheme.textSecondary,
                    ),
                    onPressed: () => _showCategoryEditorDialog(
                      categories,
                      initialCategory: cat,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete category "${cat.name}"',
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: AppTheme.errorRed,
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
}
