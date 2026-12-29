import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/config/theme.dart';
import '../../../core/utils/localization_helpers.dart';
import '../../../core/widgets/app_image_view.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/glass_dialog.dart';
import '../../../core/widgets/glass_image_viewer.dart';
import '../../../core/widgets/hatly_header_bar.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../household/domain/category_model.dart';
import '../../household/presentation/household_controller.dart';
import '../domain/shopping_list_model.dart';
import 'shopping_list_controller.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  void _showCompletedListItemsDialog(
    BuildContext context,
    ShoppingListModel list,
    List<CategoryModel> categories,
  ) {
    final l10n = context.l10n;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final assigneeLabel =
        localizedAssigneeName(l10n, list.assignedTo, list.assignedToName);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.surfaceContainerOf(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: AppTheme.glassBorderOf(context)),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  list.title,
                  style: TextStyle(
                    color: AppTheme.textPrimaryOf(context),
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              Icon(
                Icons.check_circle_rounded,
                color: primaryColor,
                size: 22,
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.historyDialogMeta(assigneeLabel, list.items.length),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondaryOf(context),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...list.items.map((item) {
                    final match = categories.firstWhere(
                      (c) => c.name == item.category,
                      orElse: () => CategoryModel(
                        id: '',
                        name: item.category,
                        colorHex: '#CBD5E1',
                        iconName: 'shopping_bag',
                      ),
                    );
                    final catColor = Color(
                      int.parse(match.colorHex.replaceFirst('#', '0xFF')),
                    );

                    final isBought = item.status == 'bought';
                    final displayName = item.name.trim().isEmpty
                        ? l10n.photoItemFallback
                        : item.name;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.subtleFillOf(context),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.subtleBorderOf(context)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isBought
                                ? Icons.check_circle_rounded
                                : Icons.remove_circle_outline_rounded,
                            size: 18,
                            color: isBought
                                ? primaryColor
                                : AppTheme.errorRedOf(context),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  displayName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: AppTheme.textPrimaryOf(context),
                                    decoration: isBought
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                    decorationColor: AppTheme.textSecondaryOf(context),
                                  ),
                                ),
                                if (item.note != null &&
                                    item.note!.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.notePrefix(item.note!),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textSecondaryOf(context),
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (item.imageUrl != null &&
                              item.imageUrl!.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Semantics(
                              button: true,
                              label: l10n.viewPhotoOf(displayName),
                              child: InkWell(
                                onTap: () => showGlassImageViewerDialog(
                                  context: context,
                                  imageUrl: item.imageUrl!,
                                  itemName: displayName,
                                  category: localizedCategoryName(l10n, match),
                                ),
                                borderRadius: BorderRadius.circular(8),
                                child: AppImageView(
                                  imageUrl: item.imageUrl!,
                                  width: 34,
                                  height: 34,
                                  fit: BoxFit.cover,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: catColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: Text(
                              localizedCategoryName(l10n, match),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: catColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                l10n.close,
                style: TextStyle(color: primaryColor),
              ),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteList(
    BuildContext context,
    WidgetRef ref,
    ShoppingListModel list,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showGlassConfirmationDialog(
      context: context,
      title: l10n.deleteHistoryTitle,
      content: l10n.deleteHistoryConfirm(list.title),
      confirmLabel: l10n.delete,
      confirmColor: AppTheme.errorRed,
    );

    if (confirmed == true) {
      await ref
          .read(shoppingListControllerProvider.notifier)
          .deleteList(list.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.historyListDeleted(list.title)),
            backgroundColor: Colors.red.shade900,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final household = ref.watch(currentHouseholdProvider).value;
    final currentUser = ref.watch(userProfileProvider).value;

    final isOwner = currentUser != null &&
        household != null &&
        (currentUser.uid == household.adminId);

    final categories =
        household?.activeCategories ?? CategoryModel.defaultCategories;

    final l10n = context.l10n;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            HatlyHeaderBar(title: l10n.historyHeader),
              Expanded(
                child: household == null
                    ? Center(
                        child: Text(
                          l10n.noActiveHousehold,
                          style: TextStyle(color: AppTheme.textSecondaryOf(context)),
                        ),
                      )
                    : ref.watch(completedListsProvider).when(
                        loading: () => Center(
                          child: CircularProgressIndicator(
                            color: primaryColor,
                          ),
                        ),
                        error: (err, _) => Center(
                          child: Text(
                            l10n.errorLoadingHistory('$err'),
                            style: TextStyle(color: AppTheme.errorRedOf(context)),
                          ),
                        ),
                        data: (completedLists) {
                          if (completedLists.isEmpty) {
                            return Center(
                              child: GlassCard(
                                margin: const EdgeInsets.all(32),
                                padding: const EdgeInsets.all(32),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.history_toggle_off_rounded,
                                      size: 56,
                                      color: primaryColor
                                          .withValues(alpha: 0.6),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      l10n.noCompletedLists,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textPrimaryOf(context),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      isOwner
                                          ? l10n.noCompletedListsOwner
                                          : l10n.noCompletedListsShopper,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: AppTheme.textSecondaryOf(context),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.only(
                              left: 16,
                              right: 16,
                              top: 12,
                              bottom: 120,
                            ),
                            itemCount: completedLists.length,
                            itemBuilder: (context, index) {
                              final list = completedLists[index];
                              final dateStr =
                                  '${list.createdAt.day}/${list.createdAt.month}/${list.createdAt.year}';

                              return GlassCard(
                                margin: const EdgeInsets.only(bottom: 12),
                                onTap: () => _showCompletedListItemsDialog(
                                  context,
                                  list,
                                  categories,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            list.title,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.textPrimaryOf(context),
                                            ),
                                          ),
                                        ),
                                        if (isOwner)
                                          IconButton(
                                            icon: Icon(
                                              Icons.delete_outline_rounded,
                                              color: AppTheme.errorRedOf(context),
                                              size: 20,
                                            ),
                                            tooltip: l10n.deleteList,
                                            onPressed: () =>
                                                _confirmDeleteList(
                                                    context, ref, list),
                                          ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: primaryColor
                                                .withValues(alpha: 0.15),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: primaryColor
                                                  .withValues(alpha: 0.4),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.check_rounded,
                                                size: 13,
                                                color: primaryColor,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                l10n.completedBadge,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: primaryColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      l10n.historyListMeta(list.items.length, dateStr),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textSecondaryOf(context),
                                      ),
                                    ),
                                    if (isOwner) ...[
                                      const SizedBox(height: 12),
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton.icon(
                                          style: OutlinedButton.styleFrom(
                                            side: BorderSide(
                                              color: primaryColor
                                                  .withValues(alpha: 0.5),
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          onPressed: () async {
                                            // Duplicate & Re-Send List
                                            await ref
                                                .read(
                                                  shoppingListControllerProvider
                                                      .notifier,
                                                )
                                                .createList(
                                                  title:
                                                      '${list.title} ${l10n.reorderSuffix}',
                                                  assignedTo: list.assignedTo,
                                                  assignedToName:
                                                      list.assignedToName,
                                                  items: list.items
                                                      .map(
                                                        (item) => item.copyWith(
                                                          status: 'pending',
                                                          clearNote: true,
                                                        ),
                                                      )
                                                      .toList(),
                                                );

                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    context.l10n.listDuplicatedSent,
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                          icon: Icon(
                                            Icons.replay_rounded,
                                            size: 18,
                                            color: primaryColor,
                                          ),
                                          label: Text(
                                            l10n.duplicateAndResend,
                                            style: TextStyle(
                                              color: primaryColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      );
    }
}
