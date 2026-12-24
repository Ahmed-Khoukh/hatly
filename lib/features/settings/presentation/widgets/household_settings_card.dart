import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/config/theme.dart';
import '../../../../core/utils/localization_helpers.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/glass_dialog.dart';
import '../../../auth/domain/user_model.dart';
import '../../../household/domain/household_model.dart';
import '../../../household/presentation/household_controller.dart';

class HouseholdSettingsCard extends ConsumerWidget {
  final HouseholdModel household;
  final bool isOwner;
  final bool isCopied;
  final AsyncValue<List<UserModel>> pendingState;
  final AsyncValue<List<UserModel>> membersState;
  final ThemePreset currentTheme;
  final ValueChanged<String> onCopyInviteCode;
  final VoidCallback onAddSubgroup;
  final void Function(UserModel member, Map<String, List<String>> subgroups)
      onAssignSubgroup;

  const HouseholdSettingsCard({
    super.key,
    required this.household,
    required this.isOwner,
    required this.isCopied,
    required this.pendingState,
    required this.membersState,
    required this.currentTheme,
    required this.onCopyInviteCode,
    required this.onAddSubgroup,
    required this.onAssignSubgroup,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.familyGroupManagementUpper,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppTheme.textSecondaryOf(context),
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            household.name,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimaryOf(context),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.subtleFillOf(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.subtleBorderOf(context)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.inviteCodeUpper,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textSecondaryOf(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      household.inviteCode,
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        fontSize: 22,
                        color: primaryColor,
                        letterSpacing: 2.5,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: Icon(
                    isCopied ? Icons.check_rounded : Icons.copy_rounded,
                    size: 18,
                    color: primaryColor,
                  ),
                  onPressed: () => onCopyInviteCode(household.inviteCode),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n.familySubgroupsUpper,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textSecondaryOf(context),
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              if (isOwner)
                TextButton.icon(
                  onPressed: onAddSubgroup,
                  icon: Icon(Icons.add_rounded, size: 16, color: primaryColor),
                  label: Text(
                    l10n.addGroup,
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
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: household.subgroups.keys.map<Widget>((groupName) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(
                    color: primaryColor.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.subgroupLabel(groupName),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    if (isOwner) ...[
                      const SizedBox(width: 4),
                      Semantics(
                        button: true,
                        label: l10n.deleteSubgroupTooltip(groupName),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () async {
                            final confirmed = await showGlassConfirmationDialog(
                              context: context,
                              title: l10n.removeSubgroupTitle,
                              content: l10n.removeSubgroupConfirm(groupName),
                              confirmLabel: l10n.remove,
                              confirmColor: AppTheme.errorRed,
                            );
                            if (confirmed == true) {
                              ref
                                  .read(householdControllerProvider.notifier)
                                  .removeSubgroup(groupName);
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          if (isOwner)
            pendingState.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (pendingUsers) {
                if (pendingUsers.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.pendingJoinRequests,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppTheme.textPrimaryOf(context),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: primaryColor,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Text(
                            l10n.pendingNewCount(pendingUsers.length),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...pendingUsers.map((user) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.subtleFillOf(context),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.textPrimaryOf(context),
                                    ),
                                  ),
                                  Text(
                                    user.email,
                                    textDirection: TextDirection.ltr,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textSecondaryOf(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.check_circle_rounded,
                                  color: primaryColor),
                              onPressed: () {
                                ref
                                    .read(householdControllerProvider.notifier)
                                    .approveJoin(user.uid);
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.cancel_rounded,
                                  color: AppTheme.errorRedOf(context)),
                              onPressed: () {
                                ref
                                    .read(householdControllerProvider.notifier)
                                    .rejectJoin(user.uid);
                              },
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                  ],
                );
              },
            ),
          Text(
            l10n.approvedFamilyMembers,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppTheme.textPrimaryOf(context),
            ),
          ),
          const SizedBox(height: 10),
          membersState.when(
            loading: () => Center(
              child: CircularProgressIndicator(color: primaryColor),
            ),
            error: (e, _) => Text(
              l10n.errorLoadingMembers('$e'),
              style: TextStyle(color: AppTheme.errorRedOf(context)),
            ),
            data: (members) {
              return Column(
                children: members.map((member) {
                  final isMemberAdmin = member.uid == household.adminId;

                  String? memberSubgroup;
                  household.subgroups.forEach((groupName, uids) {
                    if (uids.contains(member.uid)) {
                      memberSubgroup = groupName;
                    }
                  });
                  final subgroupDisplay = memberSubgroup ?? l10n.unassigned;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.subtleFillOf(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.subtleBorderOf(context)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isMemberAdmin
                                ? primaryColor.withValues(alpha: 0.2)
                                : AppTheme.controlFillOf(context),
                          ),
                          child: Center(
                            child: Text(
                              member.name.isNotEmpty
                                  ? member.name[0].toUpperCase()
                                  : 'M',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isMemberAdmin
                                    ? primaryColor
                                    : AppTheme.textPrimaryOf(context),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      member.name,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textPrimaryOf(context),
                                      ),
                                    ),
                                  ),
                                  if (isMemberAdmin) ...[
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.workspace_premium_rounded,
                                      size: 12,
                                      color: primaryColor,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      l10n.admin,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: primaryColor,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                member.email,
                                textDirection: TextDirection.ltr,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textSecondaryOf(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!isMemberAdmin)
                          InkWell(
                            onTap: isOwner
                                ? () => onAssignSubgroup(
                                      member,
                                      household.subgroups.map(
                                        (k, v) => MapEntry(k, List<String>.from(v)),
                                      ),
                                    )
                                : null,
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: memberSubgroup != null
                                    ? primaryColor.withValues(alpha: 0.15)
                                    : AppTheme.controlFillOf(context),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: memberSubgroup != null
                                      ? primaryColor.withValues(alpha: 0.4)
                                      : AppTheme.glassBorderOf(context),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    subgroupDisplay,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: memberSubgroup != null
                                          ? primaryColor
                                          : AppTheme.textSecondaryOf(context),
                                    ),
                                  ),
                                  if (isOwner) ...[
                                    const SizedBox(width: 4),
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
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
