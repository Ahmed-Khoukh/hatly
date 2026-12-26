import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/config/theme.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/household/presentation/household_controller.dart';
import '../../features/shopping_list/domain/shopping_list_model.dart';
import '../../features/shopping_list/presentation/shopping_list_controller.dart';
import '../utils/localization_helpers.dart';

/// Centralized helper to display the Reassign List dialog across screens.
Future<void> showReassignListDialog({
  required BuildContext context,
  required WidgetRef ref,
  required ShoppingListModel list,
}) async {
  final membersState = ref.read(householdMembersProvider);
  final currentUser = ref.read(userProfileProvider).value;
  final household = ref.read(currentHouseholdProvider).value;
  final currentUid = currentUser?.uid;

  final members = membersState.value ?? [];
  final otherMembers = members.where((m) => m.uid != currentUid).toList();
  final subgroupKeys = <String>{'Sons', 'Parents', ...?household?.subgroups.keys};

  final isDraft = list.status == 'draft';
  String selectedAssignedTo = isDraft ? 'All' : list.assignedTo;
  String selectedAssignedToName = isDraft ? 'All Family' : list.assignedToName;

  return showDialog(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          final l10n = context.l10n;
          final List<DropdownMenuItem<String>> dropdownItems = [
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
                child: Text(member.name.isEmpty ? member.email : member.name),
              ),
            ),
          ];

          final currentValue = selectedAssignedTo.trim().toLowerCase() == 'all'
              ? 'All|All Family'
              : '$selectedAssignedTo|$selectedAssignedToName';
          final hasCurrentValue =
              dropdownItems.any((item) => item.value == currentValue);

          return AlertDialog(
            backgroundColor: AppTheme.surfaceContainerOf(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: AppTheme.glassBorderOf(context)),
            ),
            title: Text(
              isDraft
                  ? l10n.assignDraftTitle(list.title)
                  : l10n.reassignTitle(list.title),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppTheme.textPrimaryOf(context),
                fontSize: 16,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isDraft ? l10n.assignDraftDesc : l10n.reassignDesc,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondaryOf(context),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue:
                      hasCurrentValue ? currentValue : 'All|All Family',
                  dropdownColor: AppTheme.surfaceContainerOf(context),
                  items: dropdownItems.map((item) {
                    return DropdownMenuItem<String>(
                      value: item.value,
                      child: Text(
                        (item.child as Text).data ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppTheme.textPrimaryOf(context),
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      final parts = val.split('|');
                      setDialogState(() {
                        selectedAssignedTo = parts[0];
                        selectedAssignedToName = parts[1];
                      });
                    }
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  l10n.cancel,
                  style: TextStyle(color: AppTheme.textSecondaryOf(ctx)),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.primary,
                  foregroundColor: Theme.of(ctx).colorScheme.onPrimary,
                ),
                onPressed: () async {
                  Navigator.pop(ctx);
                  final notifier =
                      ref.read(shoppingListControllerProvider.notifier);
                  if (isDraft) {
                    await notifier.publishDraftList(
                      listId: list.id,
                      listTitle: list.title,
                      assignedTo: selectedAssignedTo,
                      assignedToName: selectedAssignedToName,
                    );
                  } else {
                    await notifier.updateListAssignment(
                      listId: list.id,
                      listTitle: list.title,
                      newAssignedTo: selectedAssignedTo,
                      newAssignedToName: selectedAssignedToName,
                    );
                  }

                  if (context.mounted) {
                    final displayTarget = localizedAssigneeName(
                      context.l10n,
                      selectedAssignedTo,
                      selectedAssignedToName,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isDraft
                              ? context.l10n.draftSentSuccess(displayTarget)
                              : context.l10n.listReassigned(displayTarget),
                        ),
                      ),
                    );
                  }
                },
                child: Text(
                  isDraft ? l10n.assignAndSend : l10n.saveAndNotify,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}
