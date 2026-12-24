import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/config/theme.dart';
import '../../../core/utils/localization_helpers.dart';
import '../../../core/widgets/glass_card.dart';
import '../../auth/presentation/auth_controller.dart';
import 'household_controller.dart';

class HouseholdSetupScreen extends ConsumerStatefulWidget {
  const HouseholdSetupScreen({super.key});

  @override
  ConsumerState<HouseholdSetupScreen> createState() => _HouseholdSetupScreenState();
}

class _HouseholdSetupScreenState extends ConsumerState<HouseholdSetupScreen> {
  final _createFormKey = GlobalKey<FormState>();
  final _joinFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();

  bool _isJoining = false;

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _submitCreate() {
    if (!_createFormKey.currentState!.validate()) return;
    ref
        .read(householdControllerProvider.notifier)
        .createHousehold(_nameController.text);
  }

  void _submitJoin() {
    if (!_joinFormKey.currentState!.validate()) return;
    ref
        .read(householdControllerProvider.notifier)
        .requestJoin(_codeController.text);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(householdControllerProvider);
    final household = ref.watch(currentHouseholdProvider).value;
    final currentUser = ref.watch(userProfileProvider).value;

    final isPendingApproval = household != null &&
        currentUser != null &&
        household.pendingUserIds.contains(currentUser.uid);

    final l10n = context.l10n;
    ref.listen<AsyncValue<void>>(householdControllerProvider, (previous, next) {
      if (next.hasError) {
        String errorMsg = next.error.toString().replaceAll('Exception: ', '');
        if (errorMsg.contains('PERMISSION_DENIED') ||
            errorMsg.contains('Cloud Firestore API') ||
            errorMsg.contains('firestore.googleapis.com')) {
          errorMsg = l10n.firestoreDisabledNotice;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Colors.red.shade900,
            duration: const Duration(seconds: 7),
          ),
        );
      }
    });

    final bgGradient = ref.watch(activeGradientProvider);
    final primaryColor = Theme.of(context).colorScheme.primary;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    final isDark = AppTheme.isDark(context);

    return Scaffold(
      body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: bgGradient,
              ),
            ),

            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 540),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Custom Header
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24.0),
                          child: Column(
                            children: [
                              Text(
                                l10n.welcomeToHatly,
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.textPrimaryOf(context),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.setupSubtitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppTheme.textSecondaryOf(context),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Section 1: Pending Approval View (If user has sent join request)
                        if (isPendingApproval)
                          GlassCard(
                            padding: const EdgeInsets.all(28.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: primaryColor.withValues(alpha: 0.15),
                                    border: Border.all(
                                      color: primaryColor.withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.hourglass_top_rounded,
                                    color: primaryColor,
                                    size: 32,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  l10n.requestSentTitle(household.name),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimaryOf(context),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  l10n.requestSentBody,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondaryOf(context),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: AppTheme.errorRedOf(context)
                                          .withValues(alpha: 0.45),
                                    ),
                                  ),
                                  onPressed: () {
                                    ref
                                        .read(authControllerProvider.notifier)
                                        .signOut();
                                  },
                                  icon: Icon(
                                    Icons.logout_rounded,
                                    color: AppTheme.errorRedOf(context),
                                    size: 18,
                                  ),
                                  label: Text(
                                    l10n.signOut,
                                    style: TextStyle(
                                      color: AppTheme.errorRedOf(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )

                        // Glass Container Card for Create vs Join
                        else
                          GlassCard(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                            // Segmented Switcher (Create vs Join)
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppTheme.controlFillOf(context),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Semantics(
                                      selected: !_isJoining,
                                      button: true,
                                      label: l10n.createHouseholdTabLabel,
                                      child: GestureDetector(
                                        onTap: () {
                                          if (_isJoining) setState(() => _isJoining = false);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          decoration: BoxDecoration(
                                            color: !_isJoining
                                                ? (isDark
                                                    ? Colors.white
                                                        .withValues(alpha: 0.16)
                                                    : Colors.white)
                                                : Colors.transparent,
                                            borderRadius: BorderRadius.circular(10),
                                            boxShadow: !_isJoining && !isDark
                                                ? const [
                                                    BoxShadow(
                                                      color: Color(0x140F172A),
                                                      blurRadius: 6,
                                                      offset: Offset(0, 2),
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                          child: Text(
                                            l10n.createHousehold,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: !_isJoining
                                                  ? AppTheme.textPrimaryOf(context)
                                                  : AppTheme.textSecondaryOf(context),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Semantics(
                                      selected: _isJoining,
                                      button: true,
                                      label: l10n.joinHouseholdTabLabel,
                                      child: GestureDetector(
                                        onTap: () {
                                          if (!_isJoining) setState(() => _isJoining = true);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          decoration: BoxDecoration(
                                            color: _isJoining
                                                ? (isDark
                                                    ? Colors.white
                                                        .withValues(alpha: 0.16)
                                                    : Colors.white)
                                                : Colors.transparent,
                                            borderRadius: BorderRadius.circular(10),
                                            boxShadow: _isJoining && !isDark
                                                ? const [
                                                    BoxShadow(
                                                      color: Color(0x140F172A),
                                                      blurRadius: 6,
                                                      offset: Offset(0, 2),
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                          child: Text(
                                            l10n.joinHousehold,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: _isJoining
                                                  ? AppTheme.textPrimaryOf(context)
                                                  : AppTheme.textSecondaryOf(context),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 28),

                            // CREATE HOUSEHOLD FORM
                            if (!_isJoining)
                              Form(
                                key: _createFormKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      l10n.createNewHousehold,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.textPrimaryOf(context),
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      l10n.createHouseholdDesc,
                                      style: TextStyle(
                                          color: AppTheme.textSecondaryOf(context), fontSize: 13),
                                    ),
                                    const SizedBox(height: 20),
                                    TextFormField(
                                      controller: _nameController,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _submitCreate(),
                                      style: TextStyle(color: AppTheme.textPrimaryOf(context)),
                                      decoration: InputDecoration(
                                        labelText: l10n.familyName,
                                        hintText: l10n.familyNameHint,
                                        prefixIcon: const Icon(Icons.family_restroom_outlined),
                                      ),
                                      validator: (val) {
                                        if (val == null || val.trim().isEmpty) {
                                          return l10n.enterFamilyName;
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 24),
                                    ElevatedButton(
                                      onPressed: state.isLoading ? null : _submitCreate,
                                      child: state.isLoading
                                          ? SizedBox(
                                              height: 24,
                                              width: 24,
                                              child: CircularProgressIndicator(
                                                color: onPrimary,
                                                strokeWidth: 2.5,
                                              ),
                                            )
                                          : Text(l10n.createHousehold),
                                    ),
                                  ],
                                ),
                              )

                            // JOIN HOUSEHOLD FORM
                            else
                              Form(
                                key: _joinFormKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      l10n.joinExistingHousehold,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.textPrimaryOf(context),
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      l10n.joinHouseholdDesc,
                                      style: TextStyle(
                                          color: AppTheme.textSecondaryOf(context), fontSize: 13),
                                    ),
                                    const SizedBox(height: 20),
                                    TextFormField(
                                      controller: _codeController,
                                      textDirection: TextDirection.ltr,
                                      textCapitalization: TextCapitalization.characters,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _submitJoin(),
                                      style: TextStyle(
                                        color: AppTheme.textPrimaryOf(context),
                                        letterSpacing: 2.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: l10n.inviteCode,
                                        hintText: l10n.inviteCodeHint,
                                        prefixIcon: const Icon(Icons.vpn_key_outlined),
                                      ),
                                      validator: (val) {
                                        if (val == null || val.trim().isEmpty) {
                                          return l10n.enterInviteCode;
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 24),
                                    ElevatedButton(
                                      onPressed: state.isLoading ? null : _submitJoin,
                                      child: state.isLoading
                                          ? SizedBox(
                                              height: 24,
                                              width: 24,
                                              child: CircularProgressIndicator(
                                                color: onPrimary,
                                                strokeWidth: 2.5,
                                              ),
                                            )
                                          : Text(l10n.requestJoin),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
