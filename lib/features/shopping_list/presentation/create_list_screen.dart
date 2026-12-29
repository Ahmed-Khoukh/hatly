import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../app/config/preferences_controller.dart';
import '../../../app/config/theme.dart';
import '../../../core/utils/localization_helpers.dart';
import '../../../core/widgets/edit_item_dialog.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/hatly_header_bar.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../household/domain/category_model.dart';
import '../../household/presentation/household_controller.dart';
import '../domain/shopping_item_model.dart';
import '../utils/whatsapp_parser.dart';
import 'shopping_list_controller.dart';

class CreateListScreen extends ConsumerStatefulWidget {
  const CreateListScreen({super.key});

  @override
  ConsumerState<CreateListScreen> createState() => _CreateListScreenState();
}

class _CreateListScreenState extends ConsumerState<CreateListScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _itemInputController = TextEditingController();
  final _itemFocusNode = FocusNode();
  final _whatsappTextController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  String _selectedAssignedTo = 'All';
  String _selectedAssignedToName = 'All Family';
  String _selectedCategory = 'Supermarket';

  final List<ShoppingItemModel> _items = [];
  final Map<String, File> _itemImageFiles = {};
  File? _pendingItemImage;

  @override
  void dispose() {
    _titleController.dispose();
    _itemInputController.dispose();
    _itemFocusNode.dispose();
    _whatsappTextController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 75,
      );
      if (picked != null) {
        setState(() {
          _pendingItemImage = File(picked.path);
        });
      }
    } catch (_) {}
  }

  Future<void> _pickMultiplePhotos() async {
    try {
      final pickedFiles = await _imagePicker.pickMultiImage(
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 75,
        limit: 15,
      );
      if (pickedFiles.isEmpty || !mounted) return;
      final selected = pickedFiles.take(15).toList();
      final now = DateTime.now().millisecondsSinceEpoch;
      setState(() {
        for (var i = 0; i < selected.length; i++) {
          final itemId = '${now}_${_items.length + i}';
          _items.add(
            ShoppingItemModel(
              id: itemId,
              name: '',
              category: _selectedCategory,
            ),
          );
          _itemImageFiles[itemId] = File(selected[i].path);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.photosAddedCount(selected.length)),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (_) {}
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
              ],
            ),
          ),
        );
      },
    );
  }

  void _addItem() {
    final text = _itemInputController.text.trim();
    if (text.isEmpty && _pendingItemImage == null) {
      if (!ref.read(keepKeyboardOpenProvider)) _itemFocusNode.unfocus();
      return;
    }

    final itemId = '${DateTime.now().millisecondsSinceEpoch}_${_items.length}';
    final imageFile = _pendingItemImage;

    setState(() {
      _items.add(
        ShoppingItemModel(
          id: itemId,
          name: text,
          category: _selectedCategory,
        ),
      );
      if (imageFile != null) {
        _itemImageFiles[itemId] = imageFile;
        _pendingItemImage = null;
      }
      _itemInputController.clear();
    });

    if (ref.read(keepKeyboardOpenProvider)) {
      _itemFocusNode.requestFocus();
    } else {
      _itemFocusNode.unfocus();
    }
  }

  Future<void> _editDraftItem(int index, List<CategoryModel> categories) async {
    final current = _items[index];
    final result = await showEditItemDialog(
      context: context,
      item: current,
      categories: categories,
      initialLocalImage: _itemImageFiles[current.id],
    );
    if (result == null || !mounted) return;
    setState(() {
      _items[index] = current.copyWith(
        name: result.name,
        category: result.category,
      );
      if (result.removeImage) {
        _itemImageFiles.remove(current.id);
      } else if (result.newImageFile != null) {
        _itemImageFiles[current.id] = result.newImageFile!;
      }
    });
  }

  void _openWhatsAppImportDialog() {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.surfaceContainerOf(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: AppTheme.glassBorderOf(context)),
          ),
          title: Text(
            l10n.parseBulkTitle,
            style: TextStyle(color: AppTheme.textPrimaryOf(context)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.parseBulkDesc,
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondaryOf(context)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _whatsappTextController,
                  maxLines: 6,
                  style: TextStyle(color: AppTheme.textPrimaryOf(context)),
                  decoration: InputDecoration(
                    hintText: l10n.parseBulkHint,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel, style: TextStyle(color: AppTheme.textSecondaryOf(context))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
              onPressed: () {
                final parsed = WhatsAppParser.parseRawText(
                  _whatsappTextController.text,
                );
                if (parsed.isNotEmpty) {
                  setState(() {
                    _items.addAll(parsed);
                  });
                  _whatsappTextController.clear();
                }
                Navigator.pop(context);
              },
              child: Text(l10n.parseAndAddItems,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submit({bool isDraft = false}) async {
    final l10n = context.l10n;
    if (!_formKey.currentState!.validate()) return;
    if (!isDraft && _items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.addAtLeastOneItem),
        ),
      );
      return;
    }

    await ref.read(shoppingListControllerProvider.notifier).createList(
          title: _titleController.text,
          assignedTo: _selectedAssignedTo,
          assignedToName: _selectedAssignedToName,
          items: List.from(_items),
          itemImageFiles: _itemImageFiles,
          isDraft: isDraft,
        );

    final resultState = ref.read(shoppingListControllerProvider);

    if (mounted) {
      if (resultState.hasError) {
        String errorMsg = resultState.error.toString();
        if (!errorMsg.contains('PigeonUserDetails')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.errorCreatingList(errorMsg)),
              backgroundColor: Colors.red.shade900,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isDraft
                  ? context.l10n.draftSavedSuccess
                  : context.l10n.listCreatedSuccess,
            ),
          ),
        );
        _titleController.clear();
        setState(() {
          _items.clear();
          _itemImageFiles.clear();
          _pendingItemImage = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final membersState = ref.watch(householdMembersProvider);
    final state = ref.watch(shoppingListControllerProvider);
    final household = ref.watch(currentHouseholdProvider).value;

    final l10n = context.l10n;
    final categories = household?.activeCategories ?? CategoryModel.defaultCategories;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            HatlyHeaderBar(title: l10n.createListHeader),

            // Form Scrollable Feed
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                    left: 16, right: 16, top: 16, bottom: 120),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Section 1: "List Details Card"
                        GlassCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.listDetailsUpper,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textSecondaryOf(context),
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _titleController,
                                style: TextStyle(color: AppTheme.textPrimaryOf(context)),
                                decoration: InputDecoration(
                                  hintText: l10n.listTitleHint,
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return l10n.enterListTitle;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.assignToUpper,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textSecondaryOf(context),
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 8),
                              membersState.when(
                                loading: () => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  child: Row(
                                    children: [
                                      const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        l10n.loadingMembers,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: AppTheme.textSecondaryOf(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                error: (_, _) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  child: Text(
                                    l10n.membersLoadFallback,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.errorRedOf(context),
                                    ),
                                  ),
                                ),
                                data: (members) {
                                  final currentUser = ref.watch(userProfileProvider).value;
                                  final household = ref.watch(currentHouseholdProvider).value;
                                  final currentUid = currentUser?.uid;

                                  final otherMembers = members
                                      .where((m) => m.uid != currentUid)
                                      .toList();

                                  final subgroupKeys = <String>{'Sons', 'Parents', ...?household?.subgroups.keys};

                                  final List<DropdownMenuItem<String>>
                                      dropdownItems = [
                                    DropdownMenuItem(
                                      value: 'All|All Family',
                                      child: Text(l10n.allFamily),
                                    ),
                                    ...subgroupKeys.map(
                                      (key) => DropdownMenuItem(
                                        value: '$key|$key Subgroup',
                                        child: Text(l10n.subgroupLabel(key)),
                                      ),
                                    ),
                                    ...otherMembers.map(
                                      (member) => DropdownMenuItem(
                                        value:
                                            '${member.uid}|${member.name.isEmpty ? member.email : member.name}',
                                        child: Text(member.name.isEmpty
                                            ? member.email
                                            : member.name),
                                      ),
                                    ),
                                  ];

                                  final rawValue = '$_selectedAssignedTo|$_selectedAssignedToName';
                                  final safeValue = dropdownItems.any((i) => i.value == rawValue)
                                      ? rawValue
                                      : 'All|All Family';
                                  if (safeValue != rawValue) {
                                    WidgetsBinding.instance.addPostFrameCallback((_) {
                                      if (mounted &&
                                          '$_selectedAssignedTo|$_selectedAssignedToName' == rawValue) {
                                        setState(() {
                                          _selectedAssignedTo = 'All';
                                          _selectedAssignedToName = 'All Family';
                                        });
                                      }
                                    });
                                  }

                                  return DropdownButtonFormField<String>(
                                    key: ValueKey(safeValue),
                                    isExpanded: true,
                                    initialValue: safeValue,
                                    dropdownColor: AppTheme.surfaceContainerOf(context),
                                    items: dropdownItems.map((item) {
                                      return DropdownMenuItem<String>(
                                        value: item.value,
                                        child: Text(
                                          (item.child as Text).data ?? '',
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                              color: AppTheme.textPrimaryOf(context)),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        final parts = val.split('|');
                                        setState(() {
                                          _selectedAssignedTo = parts[0];
                                          _selectedAssignedToName = parts[1];
                                        });
                                      }
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Section 2: "QUICK ADD" Card with Dynamic Category Selector Pills
                        GlassCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.quickAddUpper,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textSecondaryOf(context),
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Dynamic Category Selector Pills Row
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: categories.map((cat) {
                                    final catColor = Color(int.parse(
                                        cat.colorHex.replaceFirst('#', '0xFF')));
                                    return Padding(
                                      padding: const EdgeInsetsDirectional.only(end: 8.0),
                                      child: _CategorySelectorPill(
                                        icon: cat.iconData,
                                        label: localizedCategoryName(l10n, cat),
                                        color: catColor,
                                        isSelected:
                                            _selectedCategory == cat.name,
                                        onTap: () => setState(
                                            () => _selectedCategory = cat.name),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                              const SizedBox(height: 14),

                              // Item Input Box & Add Button Row
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _itemInputController,
                                      focusNode: _itemFocusNode,
                                      textInputAction: TextInputAction.done,
                                      style: TextStyle(
                                          color: AppTheme.textPrimaryOf(context)),
                                      decoration: InputDecoration(
                                        hintText: l10n.typeItemHint,
                                        suffixIcon: IconButton(
                                          tooltip: l10n.attachReferencePhoto,
                                          icon: Icon(
                                            _pendingItemImage != null
                                                ? Icons.add_photo_alternate_rounded
                                                : Icons.camera_alt_outlined,
                                            color: _pendingItemImage != null
                                                ? primaryColor
                                                : AppTheme.textSecondaryOf(context),
                                            size: 22,
                                          ),
                                          onPressed: _showImageSourcePicker,
                                        ),
                                      ),
                                      onEditingComplete: _addItem,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  IconButton.filled(
                                    tooltip: l10n.addItemToList,
                                    style: IconButton.styleFrom(
                                      backgroundColor: primaryColor
                                          .withValues(alpha: 0.2),
                                      side: BorderSide(
                                          color: primaryColor),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      minimumSize: const Size(48, 48),
                                    ),
                                    onPressed: _addItem,
                                    icon: Icon(
                                      Icons.add_rounded,
                                      color: primaryColor,
                                    ),
                                  ),
                                ],
                              ),

                              // Pending Photo Attachment Preview Chip
                              if (_pendingItemImage != null) ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: primaryColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: primaryColor.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.file(
                                          _pendingItemImage!,
                                          width: 34,
                                          height: 34,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        l10n.photoAttached,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textPrimaryOf(context),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      IconButton(
                                        icon: Icon(
                                          Icons.close_rounded,
                                          size: 16,
                                          color: AppTheme.errorRedOf(context),
                                        ),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        tooltip: l10n.removePhoto,
                                        onPressed: () => setState(
                                            () => _pendingItemImage = null),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 14),

                              // Add Multiple Photos & Parse Bulk Text / WhatsApp Buttons
                              Center(
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  alignment: WrapAlignment.center,
                                  children: [
                                    TextButton.icon(
                                      onPressed: _pickMultiplePhotos,
                                      icon: Icon(
                                        Icons.add_photo_alternate_rounded,
                                        size: 16,
                                        color: primaryColor,
                                      ),
                                      label: Text(
                                        l10n.addMultiplePhotos,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: primaryColor,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                    ),
                                    TextButton.icon(
                                      onPressed: _openWhatsAppImportDialog,
                                      icon: Icon(
                                        Icons.content_paste_rounded,
                                        size: 16,
                                        color: primaryColor,
                                      ),
                                      label: Text(
                                        l10n.pasteFromWhatsApp,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: primaryColor,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Section 3: "Items" Feed Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.itemsTitle,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimaryOf(context),
                              ),
                            ),
                            Text(
                              l10n.itemsCount(_items.length),
                              style: TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondaryOf(context),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Items Feed List
                        if (_items.isEmpty)
                          GlassCard(
                            padding: const EdgeInsets.all(28),
                            child: Center(
                              child: Text(
                                l10n.noItemsAddedYet,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppTheme.textSecondaryOf(context)),
                              ),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _items.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = _items[index];
                              final displayName = item.name.trim().isEmpty
                                  ? l10n.photoItemLabel(index + 1)
                                  : item.name;
                              final hasLocalImage = _itemImageFiles.containsKey(item.id);
                              final localFile = _itemImageFiles[item.id];

                              final match = categories.firstWhere(
                                (c) => c.name == item.category,
                                orElse: () => CategoryModel(
                                  id: '',
                                  name: item.category,
                                  colorHex: '#CBD5E1',
                                  iconName: 'shopping_bag',
                                ),
                              );
                              final catColor = Color(int.parse(
                                  match.colorHex.replaceFirst('#', '0xFF')));

                              return GlassCard(
                                padding: const EdgeInsets.all(12),
                                onTap: () => _editDraftItem(index, categories),
                                child: Row(
                                  children: [
                                    if (hasLocalImage && localFile != null)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.file(
                                          localFile,
                                          width: 44,
                                          height: 44,
                                          cacheWidth: 160,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    else
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: catColor.withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                              color: catColor.withValues(alpha: 0.3)),
                                        ),
                                        child: Icon(match.iconData,
                                            color: catColor, size: 22),
                                      ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            displayName,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                              color: AppTheme.textPrimaryOf(context),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                    horizontal: 10, vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: catColor.withValues(alpha: 0.15),
                                                  borderRadius:
                                                      BorderRadius.circular(50),
                                                  border: Border.all(
                                                      color: catColor.withValues(
                                                          alpha: 0.3)),
                                                ),
                                                child: Text(
                                                  localizedCategoryName(l10n, match),
                                                  style: TextStyle(
                                                    color: catColor,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              if (hasLocalImage) ...[
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                      horizontal: 8, vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: primaryColor.withValues(alpha: 0.15),
                                                    borderRadius:
                                                        BorderRadius.circular(50),
                                                    border: Border.all(
                                                        color: primaryColor.withValues(
                                                            alpha: 0.3)),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Icon(Icons.photo_rounded,
                                                          size: 11,
                                                          color: primaryColor),
                                                      const SizedBox(width: 3),
                                                      Text(
                                                        l10n.photo,
                                                        style: TextStyle(
                                                          color: primaryColor,
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: l10n.editItemTooltip(displayName),
                                      visualDensity: VisualDensity.compact,
                                      icon: Icon(
                                        Icons.edit_outlined,
                                        color: AppTheme.textSecondaryOf(context),
                                        size: 19,
                                      ),
                                      onPressed: () =>
                                          _editDraftItem(index, categories),
                                    ),
                                    IconButton(
                                      tooltip: l10n.deleteItemTooltip(displayName),
                                      visualDensity: VisualDensity.compact,
                                      icon: Icon(
                                          Icons.delete_outline_rounded,
                                          color: AppTheme.errorRedOf(context),
                                          size: 20),
                                      onPressed: () {
                                        final removedIndex = index;
                                        final removedItem = _items[removedIndex];
                                        final removedLabel = displayName;
                                        final removedImageFile =
                                            _itemImageFiles[removedItem.id];
                                        setState(() {
                                          _itemImageFiles.remove(removedItem.id);
                                          _items.removeAt(removedIndex);
                                        });
                                        final messenger =
                                            ScaffoldMessenger.of(context);
                                        messenger.hideCurrentSnackBar();
                                        final snackController =
                                            messenger.showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              l10n.itemRemoved(removedLabel),
                                            ),
                                            duration:
                                                const Duration(seconds: 5),
                                            action: SnackBarAction(
                                              label: l10n.undo,
                                              textColor: primaryColor,
                                              onPressed: () {
                                                if (!mounted) return;
                                                setState(() {
                                                  final insertAt = removedIndex
                                                      .clamp(0, _items.length);
                                                  _items.insert(
                                                      insertAt, removedItem);
                                                  if (removedImageFile !=
                                                      null) {
                                                    _itemImageFiles[
                                                            removedItem.id] =
                                                        removedImageFile;
                                                  }
                                                });
                                              },
                                            ),
                                          ),
                                        );
                                        Future.delayed(
                                          const Duration(seconds: 5),
                                          () {
                                            try {
                                              snackController.close();
                                            } catch (_) {}
                                          },
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        const SizedBox(height: 28),

                        // Bottom Submit Button
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: onPrimary,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 4,
                            shadowColor: primaryColor
                                .withValues(alpha: 0.4),
                          ),
                          onPressed: state.isLoading ? null : () => _submit(),
                          icon: state.isLoading
                              ? const SizedBox.shrink()
                              : const Icon(Icons.near_me_rounded, size: 20),
                          label: state.isLoading
                              ? SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    color: onPrimary,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Text(
                                  l10n.createAndSendList,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 48),
                            side: BorderSide(
                              color: AppTheme.glassBorderOf(context),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: state.isLoading
                              ? null
                              : () => _submit(isDraft: true),
                          icon: Icon(
                            Icons.drafts_outlined,
                            size: 18,
                            color: AppTheme.textPrimaryOf(context),
                          ),
                          label: Text(
                            l10n.saveAsDraft,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimaryOf(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
}

class _CategorySelectorPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategorySelectorPill({
    required this.icon,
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.22) : AppTheme.subtleFillOf(context),
            border: Border.all(
              color: isSelected ? color : AppTheme.subtleBorderOf(context),
            ),
            borderRadius: BorderRadius.circular(50),
          ),
          child: Row(
            children: [
              Icon(icon, size: 16, color: isSelected ? color : AppTheme.textSecondaryOf(context)),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? color : AppTheme.textSecondaryOf(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
