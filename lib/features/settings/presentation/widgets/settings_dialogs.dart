import 'package:flutter/material.dart';
import '../../../../app/config/theme.dart';
import '../../../../core/utils/localization_helpers.dart';
import '../../../auth/domain/user_model.dart';
import '../../../household/domain/category_model.dart';

class AddSubgroupDialog extends StatefulWidget {
  final ValueChanged<String> onAdd;

  const AddSubgroupDialog({super.key, required this.onAdd});

  @override
  State<AddSubgroupDialog> createState() => _AddSubgroupDialogState();
}

class _AddSubgroupDialogState extends State<AddSubgroupDialog> {
  late final TextEditingController _groupNameCtrl;

  @override
  void initState() {
    super.initState();
    _groupNameCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _groupNameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = Theme.of(context).colorScheme.primary;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;

    return AlertDialog(
      backgroundColor: AppTheme.surfaceContainerOf(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppTheme.glassBorderOf(context)),
      ),
      title: Text(
        l10n.addNewSubgroupTitle,
        style: TextStyle(color: AppTheme.textPrimaryOf(context)),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _groupNameCtrl,
            style: TextStyle(color: AppTheme.textPrimaryOf(context)),
            decoration: InputDecoration(
              labelText: l10n.subgroupNameLabel,
              hintText: l10n.subgroupNameHint,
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
            backgroundColor: primary,
            foregroundColor: onPrimary,
          ),
          onPressed: () {
            final groupName = _groupNameCtrl.text.trim();
            if (groupName.isEmpty) return;

            widget.onAdd(groupName);
            Navigator.pop(context);
          },
          child: Text(
            l10n.addSubgroupBtn,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

/// Shared modal dialog for creating a new store category or editing an existing one.
class CategoryEditorDialog extends StatefulWidget {
  final CategoryModel? initialCategory;
  final ValueChanged<CategoryModel> onSave;

  const CategoryEditorDialog({
    super.key,
    this.initialCategory,
    required this.onSave,
  });

  @override
  State<CategoryEditorDialog> createState() => _CategoryEditorDialogState();
}

class _CategoryEditorDialogState extends State<CategoryEditorDialog> {
  late final TextEditingController _nameCtrl;
  late String _selectedColorHex;
  late String _selectedIconName;

  static const _colorOptions = [
    '#64DD91',
    '#38BDF8',
    '#FBBF24',
    '#F87171',
    '#A855F7',
    '#EC4899',
    '#10B981',
    '#CBD5E1',
  ];

  static const _iconOptions = [
    'shopping_cart',
    'local_pharmacy',
    'bakery_dining',
    'restaurant',
    'fastfood',
    'pets',
    'cleaning_services',
    'shopping_bag',
    'local_grocery_store',
    'sports',
    'florist',
    'more_horiz',
  ];

  bool get _isEditing => widget.initialCategory != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialCategory?.name ?? '');
    _selectedColorHex = widget.initialCategory?.colorHex ?? '#64DD91';
    _selectedIconName = widget.initialCategory?.iconName ?? 'shopping_cart';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selectedColor = Color(
      int.parse(_selectedColorHex.replaceFirst('#', '0xFF')),
    );
    final initialCatDisplay = _isEditing
        ? localizedCategoryName(l10n, widget.initialCategory!)
        : '';

    return AlertDialog(
      backgroundColor: AppTheme.surfaceContainerOf(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppTheme.glassBorderOf(context)),
      ),
      title: Text(
        _isEditing ? l10n.editCategoryTitle(initialCatDisplay) : l10n.addStoreCategoryTitle,
        style: TextStyle(color: AppTheme.textPrimaryOf(context)),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameCtrl,
              style: TextStyle(color: AppTheme.textPrimaryOf(context)),
              decoration: InputDecoration(
                labelText: l10n.categoryNameLabel,
                hintText: _isEditing ? null : l10n.categoryNameHint,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _isEditing ? l10n.categoryColorLabel : l10n.chooseCategoryColorLabel,
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryOf(context)),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _colorOptions.map((hex) {
                final isSelected = _selectedColorHex == hex;
                final colorInt = int.parse(hex.replaceFirst('#', '0xFF'));
                return GestureDetector(
                  onTap: () => setState(() => _selectedColorHex = hex),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(colorInt),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.textPrimaryOf(context)
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              _isEditing ? l10n.categoryIconLabel : l10n.chooseCategoryIconLabel,
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryOf(context)),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _iconOptions.map((iconName) {
                final isSelected = _selectedIconName == iconName;
                final dummyCat = CategoryModel(
                  id: '',
                  name: '',
                  colorHex: _selectedColorHex,
                  iconName: iconName,
                );

                return GestureDetector(
                  onTap: () => setState(() => _selectedIconName = iconName),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? selectedColor.withValues(alpha: 0.25)
                          : AppTheme.subtleFillOf(context),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? selectedColor : AppTheme.subtleBorderOf(context),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Icon(
                      dummyCat.iconData,
                      size: 20,
                      color: isSelected ? selectedColor : AppTheme.textSecondaryOf(context),
                    ),
                  ),
                );
              }).toList(),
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
            final name = _nameCtrl.text.trim();
            if (name.isEmpty) return;

            final result = _isEditing
                ? widget.initialCategory!.copyWith(
                    name: name,
                    colorHex: _selectedColorHex,
                    iconName: _selectedIconName,
                  )
                : CategoryModel(
                    id: '${DateTime.now().millisecondsSinceEpoch}',
                    name: name,
                    colorHex: _selectedColorHex,
                    iconName: _selectedIconName,
                  );

            widget.onSave(result);
            Navigator.pop(context);
          },
          child: Text(
            _isEditing ? l10n.saveChanges : l10n.saveCategory,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

class AssignSubgroupDialog extends StatefulWidget {
  final UserModel member;
  final Map<String, List<String>> subgroups;
  final ValueChanged<Map<String, List<String>>> onSave;

  const AssignSubgroupDialog({
    super.key,
    required this.member,
    required this.subgroups,
    required this.onSave,
  });

  @override
  State<AssignSubgroupDialog> createState() => _AssignSubgroupDialogState();
}

class _AssignSubgroupDialogState extends State<AssignSubgroupDialog> {
  late final TextEditingController _newSubgroupCtrl;
  late String _selectedSubgroup;
  bool _isCreatingNewSubgroup = false;
  late final List<String> _availableGroupNames;

  @override
  void initState() {
    super.initState();
    _newSubgroupCtrl = TextEditingController();
    _selectedSubgroup = 'None';
    widget.subgroups.forEach((groupName, memberList) {
      if (memberList.contains(widget.member.uid)) {
        _selectedSubgroup = groupName;
      }
    });
    _availableGroupNames = <String>{
      'None',
      'Sons',
      'Parents',
      ...widget.subgroups.keys,
    }.toList();
  }

  @override
  void dispose() {
    _newSubgroupCtrl.dispose();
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
        l10n.assignSubgroupTitle(widget.member.name),
        style: TextStyle(color: AppTheme.textPrimaryOf(context)),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ..._availableGroupNames.map((groupName) {
              final isSelected =
                  !_isCreatingNewSubgroup && _selectedSubgroup == groupName;
              return GestureDetector(
                onTap: () => setState(() {
                  _isCreatingNewSubgroup = false;
                  _selectedSubgroup = groupName;
                }),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)
                        : AppTheme.subtleFillOf(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : AppTheme.subtleBorderOf(context),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          groupName == 'None'
                              ? l10n.unassignedNone
                              : l10n.subgroupLabel(groupName),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppTheme.textPrimaryOf(context),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          Icons.check_circle_rounded,
                          color: Theme.of(context).colorScheme.primary,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              );
            }),
            if (!_isCreatingNewSubgroup)
              Padding(
                padding: const EdgeInsets.only(top: 6.0),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    side: BorderSide(color: Theme.of(context).colorScheme.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      _isCreatingNewSubgroup = true;
                    });
                  },
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l10n.createNewSubgroup),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: TextField(
                  controller: _newSubgroupCtrl,
                  autofocus: true,
                  style: TextStyle(color: AppTheme.textPrimaryOf(context)),
                  decoration: InputDecoration(
                    labelText: l10n.newSubgroupNameLabel,
                    hintText: l10n.newSubgroupNameHint,
                  ),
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
            final updatedSubgroups = Map<String, List<String>>.from(widget.subgroups);

            updatedSubgroups.forEach((key, list) {
              list.remove(widget.member.uid);
            });

            String targetGroup = _selectedSubgroup;
            if (_isCreatingNewSubgroup) {
              final newGroupInput = _newSubgroupCtrl.text.trim();
              if (newGroupInput.isNotEmpty) {
                targetGroup = newGroupInput;
              }
            }

            if (targetGroup != 'None' && targetGroup.isNotEmpty) {
              updatedSubgroups.putIfAbsent(targetGroup, () => []);
              if (!updatedSubgroups[targetGroup]!.contains(widget.member.uid)) {
                updatedSubgroups[targetGroup]!.add(widget.member.uid);
              }
            }

            widget.onSave(updatedSubgroups);
            Navigator.pop(context);
          },
          child: Text(
            l10n.saveAssignment,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
