import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../app/config/theme.dart';
import '../../features/household/domain/category_model.dart';
import '../../features/shopping_list/domain/shopping_item_model.dart';
import '../utils/localization_helpers.dart';
import 'app_image_view.dart';

class EditItemResult {
  final String name;
  final String category;
  final File? newImageFile;
  final bool removeImage;

  const EditItemResult({
    required this.name,
    required this.category,
    this.newImageFile,
    this.removeImage = false,
  });
}

Future<EditItemResult?> showEditItemDialog({
  required BuildContext context,
  required ShoppingItemModel item,
  required List<CategoryModel> categories,
  File? initialLocalImage,
}) {
  return showDialog<EditItemResult>(
    context: context,
    builder: (_) => _EditItemDialog(
      item: item,
      categories: categories,
      initialLocalImage: initialLocalImage,
    ),
  );
}

class _EditItemDialog extends StatefulWidget {
  final ShoppingItemModel item;
  final List<CategoryModel> categories;
  final File? initialLocalImage;

  const _EditItemDialog({
    required this.item,
    required this.categories,
    this.initialLocalImage,
  });

  @override
  State<_EditItemDialog> createState() => _EditItemDialogState();
}

class _EditItemDialogState extends State<_EditItemDialog> {
  late final TextEditingController _nameController;
  late String _selectedCategory;
  File? _newImageFile;
  bool _removeImage = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item.name);
    _selectedCategory = widget.item.category;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 75,
      );
      if (picked != null && mounted) {
        setState(() {
          _newImageFile = File(picked.path);
          _removeImage = false;
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    final hasRemotePhoto =
        !_removeImage && widget.item.imageUrl != null && widget.item.imageUrl!.isNotEmpty;
    final File? activeLocalFile =
        _removeImage ? null : (_newImageFile ?? widget.initialLocalImage);
    final hasAnyPhoto = activeLocalFile != null || hasRemotePhoto;
    final canSave = _nameController.text.trim().isNotEmpty || hasAnyPhoto;

    return AlertDialog(
      backgroundColor: AppTheme.surfaceContainerOf(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppTheme.glassBorderOf(context)),
      ),
      title: Text(
        l10n.editItemTitle,
        style: TextStyle(color: AppTheme.textPrimaryOf(context)),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              style: TextStyle(color: AppTheme.textPrimaryOf(context)),
              decoration: InputDecoration(
                labelText: l10n.itemNameLabel,
                hintText: hasAnyPhoto ? l10n.optionalItemNameHint : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: widget.categories.map((cat) {
                  final catColor = Color(
                    int.parse(cat.colorHex.replaceFirst('#', '0xFF')),
                  );
                  final isSelected = _selectedCategory == cat.name;
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedCategory = cat.name),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? catColor.withValues(alpha: 0.22)
                              : AppTheme.subtleFillOf(context),
                          border: Border.all(
                            color: isSelected
                                ? catColor
                                : AppTheme.subtleBorderOf(context),
                          ),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Text(
                          localizedCategoryName(l10n, cat),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected
                                ? catColor
                                : AppTheme.textSecondaryOf(context),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            if (hasAnyPhoto) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: activeLocalFile != null
                    ? Image.file(
                        activeLocalFile,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : AppImageView(
                        imageUrl: widget.item.imageUrl!,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
              ),
              const SizedBox(height: 10),
            ],
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined, size: 16),
                  label: Text(l10n.takePhotoCamera),
                ),
                OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined, size: 16),
                  label: Text(l10n.chooseFromGallery),
                ),
                if (hasAnyPhoto)
                  TextButton.icon(
                    onPressed: () => setState(() {
                      _newImageFile = null;
                      _removeImage = true;
                    }),
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 16,
                      color: AppTheme.errorRedOf(context),
                    ),
                    label: Text(
                      l10n.removePhotoBtn,
                      style: TextStyle(color: AppTheme.errorRedOf(context)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            l10n.cancel,
            style: TextStyle(color: AppTheme.textSecondaryOf(context)),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: onPrimary,
          ),
          onPressed: canSave
              ? () => Navigator.pop(
                    context,
                    EditItemResult(
                      name: _nameController.text.trim(),
                      category: _selectedCategory,
                      newImageFile: _newImageFile,
                      removeImage: _removeImage,
                    ),
                  )
              : null,
          child: Text(
            l10n.saveChanges,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
