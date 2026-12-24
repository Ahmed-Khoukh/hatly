import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/config/theme.dart';
import '../../../core/utils/localization_helpers.dart';
import '../../../core/widgets/glass_card.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  bool _isSignUp = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (_isSignUp) {
      final name = _nameController.text.trim();
      ref.read(authControllerProvider.notifier).signUp(
            email: email,
            password: password,
            name: name,
          );
    } else {
      ref.read(authControllerProvider.notifier).signIn(
            email: email,
            password: password,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final authUser = ref.watch(authStateProvider).value;
    final initialDataState = ref.watch(appInitialDataLoaderProvider);

    final isPreloading = authUser != null && initialDataState.isLoading;
    final l10n = context.l10n;
    final bgGradient = ref.watch(activeGradientProvider);
    final primaryColor = Theme.of(context).colorScheme.primary;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    final isDark = AppTheme.isDark(context);

    ref.listen<AsyncValue<void>>(authControllerProvider, (previous, next) {
      if (next.hasError) {
        final error = next.error;
        final errStr = error.toString();

        // Ignore internal Android IPC serialization / permission-denied transition warnings
        if (errStr.contains('PigeonUserDetails') ||
            errStr.contains('permission-denied') ||
            errStr.contains('PERMISSION_DENIED')) {
          return;
        }

        String errorMsg = l10n.authUnexpectedError;

        if (error is FirebaseAuthException) {
          if (error.code == 'user-not-found' ||
              error.code == 'wrong-password' ||
              error.code == 'invalid-credential') {
            errorMsg = l10n.authInvalidCredential;
          } else if (error.code == 'email-already-in-use') {
            errorMsg = l10n.authEmailInUse;
          } else if (error.code == 'weak-password') {
            errorMsg = l10n.authWeakPassword;
          } else {
            errorMsg = error.message ?? error.code;
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Colors.red.shade900,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    });

    if (isPreloading) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: bgGradient,
          ),
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: primaryColor.withValues(alpha: 0.4),
                          ),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/hatly_icon.png',
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                            cacheWidth: 192,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          color: primaryColor,
                          strokeWidth: 3,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.loadingLists,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimaryOf(context),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.preparingWorkspace,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondaryOf(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: bgGradient,
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                    // App Branding Emblem
                    Center(
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark
                                ? primaryColor.withValues(alpha: 0.45)
                                : const Color(0x1F0F172A),
                            width: isDark ? 2 : 1.5,
                          ),
                          boxShadow: isDark
                              ? [
                                  BoxShadow(
                                    color: primaryColor.withValues(alpha: 0.25),
                                    blurRadius: 18,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : const [
                                  BoxShadow(
                                    color: Color(0x1F0F172A),
                                    blurRadius: 16,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/hatly_icon.png',
                            width: 96,
                            height: 96,
                            fit: BoxFit.cover,
                            cacheWidth: 288,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.appTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimaryOf(context),
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.loginSubtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondaryOf(context),
                          ),
                    ),
                    const SizedBox(height: 28),

                    // Auth Glass Form Card
                    GlassCard(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Segmented Tab Switcher (Sign In vs Sign Up)
                            Container(
                              decoration: BoxDecoration(
                                color: AppTheme.controlFillOf(context),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.all(4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Semantics(
                                      selected: !_isSignUp,
                                      button: true,
                                      label: l10n.signInTabLabel,
                                      child: GestureDetector(
                                        onTap: () => setState(() => _isSignUp = false),
                                        child: AnimatedContainer(
                                          duration: MediaQuery.disableAnimationsOf(context)
                                              ? Duration.zero
                                              : const Duration(milliseconds: 200),
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          decoration: BoxDecoration(
                                            color: !_isSignUp
                                                ? (isDark
                                                    ? Colors.white
                                                        .withValues(alpha: 0.16)
                                                    : Colors.white)
                                                : Colors.transparent,
                                            borderRadius: BorderRadius.circular(10),
                                            boxShadow: !_isSignUp && !isDark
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
                                            l10n.signIn,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: !_isSignUp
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
                                      selected: _isSignUp,
                                      button: true,
                                      label: l10n.signUpTabLabel,
                                      child: GestureDetector(
                                        onTap: () => setState(() => _isSignUp = true),
                                        child: AnimatedContainer(
                                          duration: MediaQuery.disableAnimationsOf(context)
                                              ? Duration.zero
                                              : const Duration(milliseconds: 200),
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          decoration: BoxDecoration(
                                            color: _isSignUp
                                                ? (isDark
                                                    ? Colors.white
                                                        .withValues(alpha: 0.16)
                                                    : Colors.white)
                                                : Colors.transparent,
                                            borderRadius: BorderRadius.circular(10),
                                            boxShadow: _isSignUp && !isDark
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
                                            l10n.signUp,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: _isSignUp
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
                            const SizedBox(height: 20),

                            // Auth Fields (Autofill & Android Keyboard Chaining)
                            AutofillGroup(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (_isSignUp) ...[
                                    TextFormField(
                                      controller: _nameController,
                                      textInputAction: TextInputAction.next,
                                      autofillHints: const [AutofillHints.name],
                                      style: TextStyle(color: AppTheme.textPrimaryOf(context)),
                                      decoration: InputDecoration(
                                        labelText: l10n.fullName,
                                        prefixIcon: const Icon(Icons.person_outline),
                                      ),
                                      validator: (val) {
                                        if (_isSignUp && (val == null || val.trim().isEmpty)) {
                                          return l10n.enterFullName;
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                  ],

                                  // Email Address (always LTR)
                                  TextFormField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    textDirection: TextDirection.ltr,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.email],
                                    style: TextStyle(color: AppTheme.textPrimaryOf(context)),
                                    decoration: InputDecoration(
                                      labelText: l10n.emailAddress,
                                      prefixIcon: const Icon(Icons.email_outlined),
                                    ),
                                    validator: (val) {
                                      if (val == null || val.trim().isEmpty) {
                                        return l10n.enterEmail;
                                      }
                                      if (!val.contains('@')) {
                                        return l10n.enterValidEmail;
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 16),

                                  // Password
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    textDirection: TextDirection.ltr,
                                    textInputAction: TextInputAction.done,
                                    autofillHints: [
                                      _isSignUp
                                          ? AutofillHints.newPassword
                                          : AutofillHints.password,
                                    ],
                                    onFieldSubmitted: (_) => _submit(),
                                    style: TextStyle(color: AppTheme.textPrimaryOf(context)),
                                    decoration: InputDecoration(
                                      labelText: l10n.password,
                                      prefixIcon: const Icon(Icons.lock_outline),
                                      suffixIcon: IconButton(
                                        tooltip: _obscurePassword
                                            ? l10n.showPassword
                                            : l10n.hidePassword,
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _obscurePassword = !_obscurePassword;
                                          });
                                        },
                                      ),
                                    ),
                                    validator: (val) {
                                      if (val == null || val.trim().isEmpty) {
                                        return l10n.enterPassword;
                                      }
                                      if (val.length < 6) {
                                        return l10n.passwordMinLength;
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Submit Button
                            ElevatedButton(
                              onPressed: authState.isLoading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: authState.isLoading
                                  ? SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: onPrimary,
                                      ),
                                    )
                                  : Text(
                                      _isSignUp ? l10n.createAccount : l10n.signIn,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ],
                        ),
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
