import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../app/config/preferences_controller.dart';
import '../../../app/config/theme.dart';
import '../../../core/utils/localization_helpers.dart';
import '../../../core/widgets/app_image_view.dart';
import '../../../core/widgets/edit_item_dialog.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/glass_dialog.dart';
import '../../../core/widgets/glass_image_viewer.dart';
import '../../../core/widgets/hatly_header_bar.dart';
import '../../../core/widgets/reassign_dialog.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../household/domain/category_model.dart';
import '../../household/presentation/household_controller.dart';
import '../domain/shopping_item_model.dart';
import '../domain/shopping_list_model.dart';
import 'shopping_list_controller.dart';

class ActiveListScreen extends ConsumerStatefulWidget {
  final String listId;

  const ActiveListScreen({
    super.key,
    required this.listId,
  });

  @override
  ConsumerState<ActiveListScreen> createState() => _ActiveListScreenState();
}

class _ActiveListScreenState extends ConsumerState<ActiveListScreen> {
  final _quickAddController = TextEditingController();
  final _quickAddFocusNode = FocusNode();
  String _selectedCategory = 'Supermarket';
  File? _pendingLiveItemImage;
  bool _isUploadingBulkPhotos = false;

  @override
  void dispose() {
    _quickAddController.dispose();
    _quickAddFocusNode.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 75,
      );
      if (picked != null) {
        setState(() {
          _pendingLiveItemImage = File(picked.path);
        });
      }
    } catch (_) {}
  }

  Future<void> _pickAndUploadMultiplePhotos() async {
    if (_isUploadingBulkPhotos) return;
    try {
      final picker = ImagePicker();
      final pickedFiles = await picker.pickMultiImage(
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 75,
        limit: 15,
      );
      if (pickedFiles.isEmpty || !mounted) return;
      final selected = pickedFiles.take(15).map((f) => File(f.path)).toList();
      setState(() => _isUploadingBulkPhotos = true);

      final result = await ref
          .read(shoppingListControllerProvider.notifier)
          .addPhotoItemsToList(
            listId: widget.listId,
            category: _selectedCategory,
            imageFiles: selected,
          );
      if (!mounted) return;
      final l10n = context.l10n;
      if (result.added == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.photosUploadFailed),
            backgroundColor: Colors.red.shade900,
          ),
        );
      } else if (result.failed > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.photosPartialUpload(result.added, result.failed)),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.photosAddedCount(result.added)),
          ),
        );
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isUploadingBulkPhotos = false);
    }
  }

  void _showImageSourcePicker() {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final l10n = context.l10n;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceContainerOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.glassBorderOf(ctx),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.attachPhotoSheetTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppTheme.textPrimaryOf(context),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.attachPhotoSheetSubtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondaryOf(context),
                  ),
                ),
                const SizedBox(height: 18),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryColor.withValues(alpha: 0.15),
                    ),
                    child: Icon(Icons.camera_alt_rounded, color: primaryColor),
                  ),
                  title: Text(l10n.takePhotoCamera,
                      style: TextStyle(color: AppTheme.textPrimaryOf(context), fontWeight: FontWeight.w600)),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryColor.withValues(alpha: 0.15),
                    ),
                    child: Icon(Icons.photo_library_rounded, color: primaryColor),
                  ),
                  title: Text(l10n.chooseFromGallery,
                      style: TextStyle(color: AppTheme.textPrimaryOf(context), fontWeight: FontWeight.w600)),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryColor.withValues(alpha: 0.15),
                    ),
                    child: Icon(Icons.add_photo_alternate_rounded, color: primaryColor),
                  ),
                  title: Text(l10n.addMultiplePhotosTile,
                      style: TextStyle(color: AppTheme.textPrimaryOf(context), fontWeight: FontWeight.w600)),
                  subtitle: Text(l10n.addMultiplePhotosSubtitle,
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryOf(context))),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickAndUploadMultiplePhotos();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _addItem() async {
    final text = _quickAddController.text.trim();
    if (text.isEmpty && _pendingLiveItemImage == null) {
      if (!ref.read(keepKeyboardOpenProvider)) _quickAddFocusNode.unfocus();
      return;
    }

    final image = _pendingLiveItemImage;
    _quickAddController.clear();
    setState(() {
      _pendingLiveItemImage = null;
    });

    if (ref.read(keepKeyboardOpenProvider)) {
      _quickAddFocusNode.requestFocus();
    } else {
      _quickAddFocusNode.unfocus();
    }

    await ref.read(shoppingListControllerProvider.notifier).addItemToList(
          listId: widget.listId,
          name: text,
          category: _selectedCategory,
          imageFile: image,
        );

    if (mounted) {
      final hasError = ref.read(shoppingListControllerProvider).hasError;
      final label = text.isEmpty ? context.l10n.photoItemFallback : text;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            hasError
                ? (image != null
                    ? context.l10n.photosUploadFailed
                    : context.l10n.error)
                : context.l10n.itemAddedToList(label),
          ),
          backgroundColor: hasError ? Colors.red.shade900 : null,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _confirmDeleteList(ShoppingListModel list) async {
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
            widget.listId,
            imageUrlsToDelete: list.items.map((i) => i.imageUrl),
          );
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.listDeleted(list.title)),
            backgroundColor: Colors.red.shade900,
          ),
        );
      }
    }
  }

  void _sendUpdateNotification(String listTitle, String assignedTo, String assignedToName) {
    ref.read(shoppingListControllerProvider.notifier).notifyListUpdated(
          listId: widget.listId,
          listTitle: listTitle,
          assignedTo: assignedTo,
          assignedToName: assignedToName,
        );

    final displayTarget =
        localizedAssigneeName(context.l10n, assignedTo, assignedToName);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.listUpdatedSent(displayTarget)),
      ),
    );
  }

  Future<void> _showOutOfStockDialog(
    BuildContext context,
    String listTitle,
    ShoppingItemModel item,
    String displayName,
  ) async {
    await showDialog(
      context: context,
      builder: (context) => _OutOfStockDialog(
        item: item,
        displayName: displayName,
        onSave: (note) {
          ref
              .read(shoppingListControllerProvider.notifier)
              .updateItemStatus(
                listId: widget.listId,
                itemId: item.id,
                status: 'outOfStock',
                note: note,
                listTitle: listTitle,
                itemName: displayName,
              );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listState = ref.watch(singleListProvider(widget.listId));
    final household = ref.watch(currentHouseholdProvider).value;
    final currentUser = ref.watch(userProfileProvider).value;

    final l10n = context.l10n;
    final categories = household?.activeCategories ?? CategoryModel.defaultCategories;

    return listState.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.loading)),
        body: Center(
          child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary),
        ),
      ),
      error: (err, stack) => Scaffold(
        appBar: AppBar(title: Text(l10n.error)),
        body: Center(
          child: Text('${l10n.error}: $err', style: TextStyle(color: AppTheme.errorRedOf(context))),
        ),
      ),
      data: (list) {
        if (list == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.listNotFoundTitle)),
            body: Center(
              child: Text(l10n.listNotFoundBody,
                  style: TextStyle(color: AppTheme.textSecondaryOf(context))),
            ),
          );
        }

        final isOwner = currentUser?.uid == household?.adminId ||
            currentUser?.uid == list.createdBy;
        final isDraft = list.status == 'draft';
        final assigneeLabel =
            localizedAssigneeName(l10n, list.assignedTo, list.assignedToName);

        final totalItems = list.items.length;
        final boughtItems =
            list.items.where((i) => i.status == 'bought').length;
        final progress = totalItems > 0 ? boughtItems / totalItems : 0.0;
        final percentInt = (progress * 100).toInt();

        // Dynamically group items by categories
        final Map<String, List<ShoppingItemModel>> groupedItems = {};
        for (var cat in categories) {
          groupedItems[cat.name] = [];
        }

        for (var item in list.items) {
          if (groupedItems.containsKey(item.category)) {
            groupedItems[item.category]!.add(item);
          } else {
            groupedItems.putIfAbsent(item.category, () => []).add(item);
          }
        }

        final bgGradient = ref.watch(activeGradientProvider);
        final primaryColor = Theme.of(context).colorScheme.primary;
        final onPrimary = Theme.of(context).colorScheme.onPrimary;

        return Scaffold(
          body: Stack(
            children: [
              RepaintBoundary(
                child: SizedBox.expand(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: bgGradient,
                    ),
                  ),
                ),
              ),
              SafeArea(
              child: Column(
                children: [
                  HatlyHeaderBar(
                    title: list.title,
                    leading: IconButton(
                      icon: Icon(Icons.arrow_back_rounded,
                          color: AppTheme.textPrimaryOf(context)),
                      onPressed: () => Navigator.pop(context),
                    ),
                    trailing: isOwner
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppTheme.errorRedOf(context),
                                  size: 22,
                                ),
                                tooltip: l10n.deleteList,
                                onPressed: () => _confirmDeleteList(list),
                              ),
                              const SizedBox(width: 4),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: onPrimary,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 10),
                                  minimumSize: const Size(48, 48),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: isDraft
                                    ? () => showReassignListDialog(
                                          context: context,
                                          ref: ref,
                                          list: list,
                                        )
                                    : () => _sendUpdateNotification(
                                          list.title,
                                          list.assignedTo,
                                          list.assignedToName,
                                        ),
                                icon: Icon(
                                    isDraft
                                        ? Icons.send_rounded
                                        : Icons.notifications_active_rounded,
                                    size: 18),
                                label: Text(
                                  isDraft ? l10n.assignAndSend : l10n.update,
                                  style: const TextStyle(
                                      fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          )
                        : null,
                  ),

                  // Top Live Progress Banner Card
                  GlassCard(
                    margin: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: primaryColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      isOwner
                                          ? l10n.realTimeMonitoring
                                          : l10n.liveProgressPercent(percentInt),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: AppTheme.textPrimaryOf(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (list.hasPendingWrites) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: primaryColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.cloud_upload_outlined,
                                      size: 12,
                                      color: primaryColor,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      l10n.syncingChanges,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Text(
                              l10n.itemsBoughtShort(boughtItems, totalItems),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                color: primaryColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Semantics(
                          label: l10n.listProgressLabel,
                          value: l10n.listProgressValue(percentInt),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: TweenAnimationBuilder<double>(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 500),
                              curve: Curves.easeOutCubic,
                              tween: Tween<double>(begin: 0.0, end: progress),
                              builder: (context, animValue, child) {
                                return LinearProgressIndicator(
                                  value: animValue,
                                  minHeight: 10,
                                  backgroundColor: AppTheme.controlFillOf(context),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      primaryColor),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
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
                                          horizontal: 10, vertical: 5),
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
                                            size: 13,
                                            color: isOwner
                                                ? primaryColor
                                                : AppTheme.textSecondaryOf(context),
                                          ),
                                          const SizedBox(width: 5),
                                          Flexible(
                                            child: Text(
                                              assigneeLabel,
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                              style: TextStyle(
                                                fontSize: 12,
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
                                              size: 16,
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
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Grouped Items Checklist Stream
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.only(
                        left: 16,
                        right: 16,
                        bottom: isOwner ? 150 : 96,
                      ),
                      children: [
                        ...groupedItems.entries.map((entry) {
                          final catName = entry.key;
                          final catItems = entry.value;
                          if (catItems.isEmpty) return const SizedBox.shrink();

                          final match = categories.firstWhere(
                            (c) => c.name == catName,
                            orElse: () => CategoryModel(
                              id: '',
                              name: catName,
                              colorHex: '#CBD5E1',
                              iconName: 'shopping_bag',
                            ),
                          );

                          final catColor = Color(
                              int.parse(match.colorHex.replaceFirst('#', '0xFF')));

                          return _CategorySection(
                            title: localizedCategoryName(l10n, match),
                            color: catColor,
                            items: catItems,
                            categories: categories,
                            listId: widget.listId,
                            isOwner: isOwner,
                            onOutOfStockTap: (item, displayName) =>
                                _showOutOfStockDialog(
                                    context, list.title, item, displayName),
                          );
                        }),
                        const SizedBox(height: 140),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

          // Bottom Bar (Finish Shopping for Shopper OR Live Add Item Bar for Owner)
          bottomSheet: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.isDark(context)
                  ? bgGradient.colors.last.withValues(alpha: 0.95)
                  : Colors.white.withValues(alpha: 0.94),
              border: Border(
                top: BorderSide(
                  color: AppTheme.subtleBorderOf(context),
                  width: 1,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.isDark(context)
                      ? Colors.black.withValues(alpha: 0.5)
                      : const Color(0x140F172A),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: isOwner
                  ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Dynamic Category Selector Pills Bar for Owner
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: categories.map((cat) {
                            final catColor = Color(int.parse(
                                cat.colorHex.replaceFirst('#', '0xFF')));
                            return Padding(
                              padding: const EdgeInsetsDirectional.only(end: 8.0),
                              child: _CategoryPillChoice(
                                label: localizedCategoryName(l10n, cat),
                                color: catColor,
                                isSelected: _selectedCategory == cat.name,
                                onTap: () => setState(
                                    () => _selectedCategory = cat.name),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      if (_pendingLiveItemImage != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: primaryColor.withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.file(
                                  _pendingLiveItemImage!,
                                  width: 32,
                                  height: 32,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  l10n.photoAttachedToItem,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimaryOf(context),
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => setState(
                                    () => _pendingLiveItemImage = null),
                                child: Icon(Icons.close_rounded,
                                    size: 18, color: AppTheme.textSecondaryOf(context)),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          IconButton(
                            icon: _isUploadingBulkPhotos
                                ? SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: primaryColor,
                                    ),
                                  )
                                : Icon(
                                    _pendingLiveItemImage != null
                                        ? Icons.camera_alt_rounded
                                        : Icons.camera_alt_outlined,
                                    color: _pendingLiveItemImage != null
                                        ? primaryColor
                                        : AppTheme.textSecondaryOf(context),
                                  ),
                            tooltip: l10n.attachReferencePhoto,
                            onPressed: _isUploadingBulkPhotos
                                ? null
                                : _showImageSourcePicker,
                          ),
                          Expanded(
                            child: TextField(
                              controller: _quickAddController,
                              focusNode: _quickAddFocusNode,
                              textInputAction: TextInputAction.done,
                              style: TextStyle(color: AppTheme.textPrimaryOf(context)),
                              decoration: InputDecoration(
                                hintText: l10n.addItemLiveHint,
                              ),
                              onEditingComplete: _addItem,
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton.filled(
                            style: IconButton.styleFrom(
                              backgroundColor: primaryColor,
                              minimumSize: const Size(48, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: Icon(Icons.add_rounded,
                                color: onPrimary),
                            onPressed: _addItem,
                          ),
                        ],
                      ),
                    ],
                  )
                : ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: onPrimary,
                      minimumSize: const Size(double.infinity, 52),
                    ),
                    onPressed: () {
                      ref
                          .read(shoppingListControllerProvider.notifier)
                          .completeList(list);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.tripFinished),
                        ),
                      );
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: Text(
                      l10n.finishShoppingBtn,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
            ),
          ),
        );
      },
    );
  }
}

class _CategoryPillChoice extends StatelessWidget {
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryPillChoice({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      button: true,
      label: context.l10n.categoryLabel(label),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.25) : AppTheme.subtleFillOf(context),
            border: Border.all(color: isSelected ? color : AppTheme.subtleBorderOf(context)),
            borderRadius: BorderRadius.circular(50),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? color : AppTheme.textSecondaryOf(context),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategorySection extends ConsumerWidget {
  final String title;
  final Color color;
  final List<ShoppingItemModel> items;
  final List<CategoryModel> categories;
  final String listId;
  final bool isOwner;
  final void Function(ShoppingItemModel item, String displayName) onOutOfStockTap;

  const _CategorySection({
    required this.title,
    required this.color,
    required this.items,
    required this.categories,
    required this.listId,
    required this.isOwner,
    required this.onOutOfStockTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(top: 14, bottom: 8, start: 4),
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: color,
            ),
          ),
        ),
        ...items.asMap().entries.map((entry) {
          final itemIdx = entry.key;
          final item = entry.value;
          final isPhotoOnly = item.name.trim().isEmpty &&
              item.imageUrl != null &&
              item.imageUrl!.isNotEmpty;
          final displayName = item.name.trim().isEmpty
              ? l10n.photoItemLabel(itemIdx + 1)
              : item.name;
          final thumbSize = isPhotoOnly ? 72.0 : 40.0;
          final isBought = item.status == 'bought';
          final isOutOfStock = item.status == 'outOfStock';
          void toggleBought() {
            final newStatus = isBought ? 'pending' : 'bought';
            ref.read(shoppingListControllerProvider.notifier).updateItemStatus(
                  listId: listId,
                  itemId: item.id,
                  status: newStatus,
                );
          }

          Future<void> editItem() async {
            final result = await showEditItemDialog(
              context: context,
              item: item,
              categories: categories,
            );
            if (result == null || !context.mounted) return;
            await ref
                .read(shoppingListControllerProvider.notifier)
                .updateItemInList(
                  listId: listId,
                  item: item.copyWith(
                    name: result.name,
                    category: result.category,
                  ),
                  newImageFile: result.newImageFile,
                  removeImage: result.removeImage,
                );
            if (context.mounted) {
              final hasError =
                  ref.read(shoppingListControllerProvider).hasError;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    hasError ? context.l10n.error : context.l10n.itemUpdated,
                  ),
                  backgroundColor: hasError ? Colors.red.shade900 : null,
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          }

          Widget buildThumb() {
            return Semantics(
              button: true,
              label: l10n.viewPhotoOf(displayName),
              child: InkWell(
                onTap: () => showGlassImageViewerDialog(
                  context: context,
                  imageUrl: item.imageUrl!,
                  itemName: displayName,
                  category: title,
                ),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: thumbSize,
                  height: thumbSize,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: primaryColor.withValues(alpha: 0.4),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AppImageView(
                          imageUrl: item.imageUrl!,
                          width: thumbSize,
                          height: thumbSize,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Icon(
                              Icons.zoom_in_rounded,
                              color: Colors.white,
                              size: isPhotoOnly ? 14 : 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          return GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            onTap: isOwner ? editItem : toggleBought,
            child: Row(
              children: [
                // Status Check Indicator with 48x48dp Visual Target & Semantics
                Semantics(
                  checked: isBought,
                  label: isBought
                      ? l10n.markAsPending(displayName)
                      : l10n.markAsBought(displayName),
                  button: true,
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isBought
                            ? primaryColor
                            : (isOutOfStock
                                ? AppTheme.errorRedOf(context).withValues(alpha: 0.2)
                                : Colors.transparent),
                        border: Border.all(
                          color: isBought
                              ? primaryColor
                              : (isOutOfStock
                                  ? AppTheme.errorRedOf(context)
                                  : AppTheme.textSecondaryOf(context).withValues(alpha: 0.5)),
                          width: 2,
                        ),
                      ),
                      child: isBought
                          ? Icon(Icons.check_rounded,
                              size: 16, color: onPrimary)
                          : (isOutOfStock
                              ? Icon(Icons.close_rounded,
                                  size: 16, color: AppTheme.errorRedOf(context))
                              : null),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                if (isPhotoOnly) ...[
                  buildThumb(),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: TextStyle(
                          fontSize: isPhotoOnly ? 13 : 15,
                          fontWeight: FontWeight.w600,
                          color: isBought
                              ? AppTheme.textSecondaryOf(context)
                              : (isPhotoOnly
                                  ? AppTheme.textSecondaryOf(context)
                                  : AppTheme.textPrimaryOf(context)),
                          decoration:
                              isBought ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (item.note != null && item.note!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          l10n.notePrefix(item.note!),
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.errorRedOf(context),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!isPhotoOnly &&
                    item.imageUrl != null &&
                    item.imageUrl!.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  buildThumb(),
                ],
                if (isOwner) ...[
                  IconButton(
                    icon: Icon(Icons.edit_outlined,
                        color: AppTheme.textSecondaryOf(context), size: 19),
                    visualDensity: VisualDensity.compact,
                    tooltip: l10n.editItemTooltip(displayName),
                    onPressed: editItem,
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded,
                        color: AppTheme.errorRedOf(context), size: 20),
                    visualDensity: VisualDensity.compact,
                    tooltip: l10n.removeItemTooltip(displayName),
                    onPressed: () {
                      final removedItem = item;
                      final removedLabel = displayName;
                      final notifier =
                          ref.read(shoppingListControllerProvider.notifier);
                      final removedFuture = notifier.removeItemFromList(
                        listId: listId,
                        itemId: removedItem.id,
                      );
                      final messenger = ScaffoldMessenger.of(context);
                      messenger.hideCurrentSnackBar();
                      final snackController = messenger.showSnackBar(
                        SnackBar(
                          content: Text(l10n.itemRemoved(removedLabel)),
                          duration: const Duration(seconds: 5),
                          action: SnackBarAction(
                            label: l10n.undo,
                            textColor: primaryColor,
                            onPressed: () {
                              notifier.restoreItemToList(
                                listId: listId,
                                item: removedItem,
                              );
                            },
                          ),
                        ),
                      );
                      if (removedItem.imageUrl != null &&
                          removedItem.imageUrl!.isNotEmpty) {
                        snackController.closed.then((reason) async {
                          if (reason != SnackBarClosedReason.action &&
                              await removedFuture) {
                            notifier.deleteImageUrl(removedItem.imageUrl);
                          }
                        });
                      }
                      // Ensures Undo SnackBar dismisses after 5s even when
                      // Android reports accessibleNavigation = true.
                      Future.delayed(const Duration(seconds: 5), () {
                        try {
                          snackController.close();
                        } catch (_) {}
                      });
                    },
                  ),
                ]
                else if (!isBought)
                  IconButton(
                    tooltip: l10n.reportOutOfStock,
                    icon: Icon(
                      Icons.warning_amber_rounded,
                      color: isOutOfStock
                          ? AppTheme.errorRedOf(context)
                          : AppTheme.textSecondaryOf(context),
                      size: 22,
                    ),
                    onPressed: () => onOutOfStockTap(item, displayName),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _OutOfStockDialog extends StatefulWidget {
  final ShoppingItemModel item;
  final String displayName;
  final ValueChanged<String> onSave;

  const _OutOfStockDialog({
    required this.item,
    required this.displayName,
    required this.onSave,
  });

  @override
  State<_OutOfStockDialog> createState() => _OutOfStockDialogState();
}

class _OutOfStockDialogState extends State<_OutOfStockDialog> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.item.note ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      backgroundColor: AppTheme.surfaceContainerOf(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppTheme.glassBorderOf(context)),
      ),
      title: Text(
        l10n.outOfStockTitle(widget.displayName),
        style: TextStyle(color: AppTheme.textPrimaryOf(context)),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.outOfStockDesc,
            style: TextStyle(fontSize: 13, color: AppTheme.textSecondaryOf(context)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            style: TextStyle(color: AppTheme.textPrimaryOf(context)),
            decoration: InputDecoration(
              labelText: l10n.commentNoteLabel,
              hintText: l10n.commentNoteHint,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel, style: TextStyle(color: AppTheme.textSecondaryOf(context))),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.isDark(context)
                ? AppTheme.errorRed
                : const Color(0xFFDC2626),
            foregroundColor: AppTheme.isDark(context)
                ? const Color(0xFF690005)
                : Colors.white,
          ),
          onPressed: () {
            widget.onSave(_noteController.text);
            Navigator.pop(context);
          },
          child: Text(l10n.flagOutOfStock),
        ),
      ],
    );
  }
}
