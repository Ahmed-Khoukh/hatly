import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/config/theme.dart';
import '../../../core/utils/localization_helpers.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/glass_dialog.dart';
import '../../../core/widgets/hatly_header_bar.dart';
import '../../../core/widgets/reassign_dialog.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../household/domain/category_model.dart';
import '../../household/presentation/household_controller.dart';
import '../domain/shopping_list_model.dart';
import 'shopping_list_controller.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _isCopied = false;

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    setState(() => _isCopied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.inviteCodeCopied),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isCopied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userProfileProvider);
    final householdState = ref.watch(currentHouseholdProvider);
    final activeListsState = ref.watch(activeListsProvider);

    final currentUser = userState.value;
    final currentHousehold = householdState.value;

    final isOwner = currentUser != null &&
        currentHousehold != null &&
        (currentUser.uid == currentHousehold.adminId);
    final draftLists = isOwner
        ? (ref.watch(draftListsProvider).value ?? const <ShoppingListModel>[])
        : const <ShoppingListModel>[];
    final l10n = context.l10n;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            HatlyHeaderBar(title: l10n.appTitle),

            // Scrollable Dashboard Feed
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(
                    left: 16, right: 16, top: 16, bottom: 120),
                  children: [
                    // Compact Household Strip (keeps active lists above the fold)
                    if (currentHousehold != null)
                      GlassCard(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.familyGroupUpper,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: primaryColor,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    currentHousehold.name,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: AppTheme.textPrimaryOf(context),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Semantics(
                              button: true,
                              label: l10n.copyInviteCodeLabel(currentHousehold.inviteCode),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () =>
                                      _copyCode(currentHousehold.inviteCode),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: primaryColor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: _isCopied
                                            ? primaryColor.withValues(alpha: 0.6)
                                            : primaryColor.withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          currentHousehold.inviteCode,
                                          textDirection: TextDirection.ltr,
                                          style: TextStyle(
                                            color: primaryColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                            letterSpacing: 0.6,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Icon(
                                          _isCopied
                                              ? Icons.check_rounded
                                              : Icons.copy_rounded,
                                          color: primaryColor,
                                          size: 15,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Owner-only Drafts Section (hidden from shoppers)
                    if (isOwner && draftLists.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                            start: 4, bottom: 12),
                        child: Text(
                          l10n.draftListsUpper,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textSecondaryOf(context),
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      ...draftLists.map((list) {
                        return _ShoppingListCard(
                          list: list,
                          isOwner: true,
                          onTap: () {
                            context.push('/shopping-list/${list.id}');
                          },
                        );
                      }),
                      const SizedBox(height: 6),
                    ],

                    // Section Title Header
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 12),
                      child: Text(
                        l10n.activeShoppingListsUpper,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textSecondaryOf(context),
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),

                    // Real-Time Active Lists Stream
                    activeListsState.when(
                      loading: () => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: CircularProgressIndicator(
                              color: primaryColor),
                        ),
                      ),
                      error: (err, stack) => GlassCard(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          l10n.errorLoadingLists('$err'),
                          style: TextStyle(color: AppTheme.errorRedOf(context)),
                        ),
                      ),
                      data: (lists) {
                        if (lists.isEmpty) {
                          return GlassCard(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.shopping_bag_outlined,
                                  size: 48,
                                  color: AppTheme.textSecondaryOf(context),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  l10n.noActiveLists,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: AppTheme.textPrimaryOf(context),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  isOwner
                                      ? l10n.noActiveListsOwner
                                      : l10n.noActiveListsShopper,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondaryOf(context),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return Column(
                          children: lists.map((list) {
                            return _ShoppingListCard(
                              list: list,
                              isOwner: isOwner || currentUser?.uid == list.createdBy,
                              onTap: () {
                                context.push('/shopping-list/${list.id}');
                              },
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
}

void _confirmDeleteList(
    BuildContext context, WidgetRef ref, ShoppingListModel list) async {
  final l10n = context.l10n;
  final confirmed = await showGlassConfirmationDialog(
    context: context,
    title: l10n.deleteList,
    content: l10n.deleteListConfirm(list.title),
    confirmLabel: l10n.deleteList,
    confirmColor: AppTheme.errorRed,
  );

  if (confirmed == true) {
    await ref
        .read(shoppingListControllerProvider.notifier)
        .deleteList(
          list.id,
          imageUrlsToDelete: list.items.map((i) => i.imageUrl),
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.listDeleted(list.title)),
          backgroundColor: Colors.red.shade900,
        ),
      );
    }
  }
}

class _ShoppingListCard extends ConsumerWidget {
  final ShoppingListModel list;
  final bool isOwner;
  final VoidCallback onTap;

  const _ShoppingListCard({
    required this.list,
    required this.isOwner,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final totalItems = list.items.length;
    final boughtItems = list.items.where((i) => i.status == 'bought').length;
    final progress = totalItems > 0 ? boughtItems / totalItems : 0.0;
    final percentInt = (progress * 100).toInt();
    final isDraft = list.status == 'draft';
    final assigneeLabel =
        localizedAssigneeName(l10n, list.assignedTo, list.assignedToName);

    final household = ref.watch(currentHouseholdProvider).value;
    final categories = household?.activeCategories ?? CategoryModel.defaultCategories;

    // Resolve category icon and color based on the first item in the list
    CategoryModel? firstCategory;
    if (list.items.isNotEmpty) {
      final firstItemCat = list.items.first.category.trim();
      firstCategory = categories.firstWhere(
        (c) => c.name.toLowerCase() == firstItemCat.toLowerCase(),
        orElse: () => CategoryModel(
          id: '',
          name: firstItemCat,
          colorHex: '#10B981',
          iconName: 'shopping_bag',
        ),
      );
    } else {
      // Fallback matching on list title
      final titleLower = list.title.toLowerCase();
      firstCategory = categories.firstWhere(
        (c) => titleLower.contains(c.name.toLowerCase()),
        orElse: () => CategoryModel(
          id: '',
          name: 'General',
          colorHex: '#10B981',
          iconName: 'shopping_bag',
        ),
      );
    }

    final IconData cardIcon = firstCategory.iconData;
    final Color cardColor = Color(
      int.parse(firstCategory.colorHex.replaceFirst('#', '0xFF')),
    );

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cardColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cardColor.withValues(alpha: 0.3)),
                ),
                child: Icon(cardIcon, color: cardColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      list.title,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: AppTheme.textPrimaryOf(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Flexible(
                          child: Semantics(
                            button: isOwner,
                            label: isOwner
                                ? l10n.assignedToTap(assigneeLabel)
                                : l10n.assignedToLabel(assigneeLabel),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: isOwner
                                    ? () => showReassignListDialog(
                                          context: context,
                                          ref: ref,
                                          list: list,
                                        )
                                    : null,
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isOwner
                                        ? primaryColor.withValues(alpha: 0.12)
                                        : AppTheme.subtleFillOf(context),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isOwner
                                          ? primaryColor.withValues(alpha: 0.3)
                                          : AppTheme.subtleBorderOf(context),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isDraft
                                            ? Icons.drafts_outlined
                                            : Icons.person_rounded,
                                        size: 12,
                                        color: isOwner
                                            ? primaryColor
                                            : AppTheme.textSecondaryOf(context),
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          assigneeLabel,
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: isOwner
                                                ? primaryColor
                                                : AppTheme.textSecondaryOf(context),
                                          ),
                                        ),
                                      ),
                                      if (isOwner) ...[
                                        const SizedBox(width: 2),
                                        Icon(
                                          Icons.arrow_drop_down_rounded,
                                          size: 15,
                                          color: primaryColor,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (list.hasPendingWrites) ...[
                          const SizedBox(width: 6),
                          Tooltip(
                            message: l10n.syncingChanges,
                            child: Icon(
                              Icons.cloud_upload_outlined,
                              size: 14,
                              color: AppTheme.textSecondaryOf(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (isOwner)
                IconButton(
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: AppTheme.textSecondaryOf(context),
                    size: 22,
                  ),
                  tooltip: l10n.deleteList,
                  onPressed: () => _confirmDeleteList(context, ref, list),
                )
              else
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: AppTheme.textSecondaryOf(context),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Live Progress Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.itemsBoughtProgress(boughtItems, totalItems),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondaryOf(context),
                ),
              ),
              Text(
                '$percentInt%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: percentInt > 0
                      ? primaryColor
                      : AppTheme.textSecondaryOf(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Semantics(
            label: l10n.listProgressLabel,
            value: l10n.listProgressValue(percentInt),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppTheme.controlBorderOf(context),
                    width: 0.8,
                  ),
                ),
                child: TweenAnimationBuilder<double>(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  tween: Tween<double>(begin: 0.0, end: progress),
                  builder: (context, animValue, child) {
                    return LinearProgressIndicator(
                      value: animValue,
                      minHeight: 7,
                      backgroundColor: AppTheme.controlFillOf(context),
                      valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
