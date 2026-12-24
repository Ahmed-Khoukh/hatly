import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import '../../core/providers/firebase_providers.dart';
import '../../core/utils/localization_helpers.dart';
import '../../core/widgets/glass_card.dart';
import '../../features/auth/domain/user_model.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/household/presentation/household_controller.dart';
import '../../features/household/presentation/household_setup_screen.dart';
import '../../features/shopping_list/presentation/active_list_screen.dart';
import '../../features/shopping_list/presentation/create_list_screen.dart';
import 'main_shell_screen.dart';

/// Animated Glassmorphism Splash Screen shown during app boot, login transitions, and hot restart.
class AppSplashScreen extends ConsumerStatefulWidget {
  const AppSplashScreen({super.key});

  @override
  ConsumerState<AppSplashScreen> createState() => _AppSplashScreenState();
}

class _AppSplashScreenState extends ConsumerState<AppSplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );
    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.easeOutBack,
      ),
    );
    _animController.forward();

    // Start 2-second splash timer for smooth branding & data settling
    _startSplashTimer();
  }

  Future<void> _startSplashTimer() async {
    final startTime = DateTime.now();
    final auth = ref.read(firebaseAuthProvider);
    User? authUser = auth.currentUser;
    if (authUser == null) {
      try {
        authUser = await auth
            .authStateChanges()
            .first
            .timeout(const Duration(seconds: 3), onTimeout: () => null);
      } catch (e) {
        debugPrint('Splash auth restore check error: $e');
      }
    }

    if (authUser == null) {
      final elapsed = DateTime.now().difference(startTime).inMilliseconds;
      final remaining = 400 - elapsed;
      if (remaining > 0) await Future.delayed(Duration(milliseconds: remaining));
      if (!mounted || _hasNavigated) return;
      _hasNavigated = true;
      context.go('/login');
      return;
    }

    bool isApprovedMember = false;
    try {
      await ref.read(authRepositoryProvider).ensureUserProfile(authUser);

      final firestore = ref.read(firebaseFirestoreProvider);
      final userDoc = await firestore.collection('users').doc(authUser.uid).get();
      final householdId = userDoc.data()?['householdId'] as String?;

      if (householdId != null && householdId.isNotEmpty) {
        final hDoc = await firestore.collection('households').doc(householdId).get();
        if (hDoc.exists && hDoc.data() != null) {
          final memberIds = List<dynamic>.from(hDoc.data()?['memberIds'] ?? []);
          if (memberIds.contains(authUser.uid)) {
            isApprovedMember = true;
          }
        }
      }
    } catch (e) {
      debugPrint('Direct splash auth check error: $e');
    }

    final elapsed = DateTime.now().difference(startTime).inMilliseconds;
    final remaining = 400 - elapsed;
    if (remaining > 0) {
      await Future.delayed(Duration(milliseconds: remaining));
    }

    if (!mounted || _hasNavigated) return;
    _hasNavigated = true;

    if (isApprovedMember) {
      context.go('/');
    } else {
      context.go('/household-setup');
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgGradient = ref.watch(activeGradientProvider);
    final primaryColor = Theme.of(context).colorScheme.primary;
    final isDark = AppTheme.isDark(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: bgGradient,
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? primaryColor : const Color(0x1F0F172A),
                        width: isDark ? 2 : 1.5,
                      ),
                      boxShadow: isDark
                          ? [
                              BoxShadow(
                                color: primaryColor.withValues(alpha: 0.3),
                                blurRadius: 20,
                                spreadRadius: 2,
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
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        cacheWidth: 240,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.appTitle,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 38,
                      color: primaryColor,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.splashTagline,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 13,
                      color: AppTheme.textSecondaryOf(context),
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 36),
                  GlassCard(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: primaryColor,
                            strokeWidth: 2.5,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          context.l10n.loadingWorkspace,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimaryOf(context),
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
    );
  }
}

/// Helper building smooth fade & slide page transitions for GoRouter.
Page<dynamic> _buildFadeSlidePage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final fadeAnimation = CurvedAnimation(
        parent: animation,
        curve: Curves.easeInOut,
      );
      final slideAnimation = Tween<Offset>(
        begin: const Offset(0.04, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      ));

      return FadeTransition(
        opacity: fadeAnimation,
        child: SlideTransition(
          position: slideAnimation,
          child: child,
        ),
      );
    },
    transitionDuration: const Duration(milliseconds: 300),
  );
}

/// ChangeNotifier that triggers GoRouter redirects whenever Auth or Household states change.
class RouterNotifier extends ChangeNotifier {
  bool _isAuthResolved = false;
  bool _isLoggedIn = false;
  bool _isApprovedMember = false;
  bool _isInitialDataLoaded = false;
  bool _notifyScheduled = false;
  bool _disposed = false;

  RouterNotifier(Ref ref) {
    final authState = ref.read(authStateProvider);
    final cachedUser =
        authState.value ?? ref.read(firebaseAuthProvider).currentUser;
    _isLoggedIn = cachedUser != null;
    _isAuthResolved = authState.hasValue || cachedUser != null;
    _isApprovedMember = ref.read(isApprovedMemberProvider);
    final initState = ref.read(appInitialDataLoaderProvider);
    _isInitialDataLoaded = initState.hasValue && (initState.value ?? false);

    ref.listen<AsyncValue<User?>>(
      authStateProvider,
      (_, next) {
        if (next.hasValue) {
          _isAuthResolved = true;
          _isLoggedIn = next.value != null;
          _scheduleNotify();
        }
      },
    );
    ref.listen<AsyncValue<UserModel?>>(
      userProfileProvider,
      (_, _) => _scheduleNotify(),
    );
    ref.listen<bool>(
      isApprovedMemberProvider,
      (_, next) {
        _isApprovedMember = next;
        _scheduleNotify();
      },
    );
    ref.listen<AsyncValue<bool>>(
      appInitialDataLoaderProvider,
      (_, next) {
        _isInitialDataLoaded = next.hasValue && (next.value ?? false);
        _scheduleNotify();
      },
    );
  }

  void _scheduleNotify() {
    if (_disposed || _notifyScheduled) return;
    _notifyScheduled = true;
    // Defer outside Riverpod's dependency flush to avoid mutating _dependents mid-iteration.
    Future.microtask(() {
      _notifyScheduled = false;
      if (!_disposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  static String? evaluateRedirect({
    required bool isLoggedIn,
    required String location,
    required bool isApprovedMember,
    required bool isInitialDataLoaded,
    bool isAuthResolved = true,
  }) {
    if (location == '/splash') return null;
    if (!isAuthResolved) return null;
    if (!isLoggedIn) return location == '/login' ? null : '/login';
    if (location == '/login') return '/splash';
    if (isApprovedMember && location == '/household-setup') return '/';
    if (isInitialDataLoaded && !isApprovedMember && location != '/household-setup') {
      return '/household-setup';
    }
    return null;
  }

  String? redirect(BuildContext context, GoRouterState state) {
    return evaluateRedirect(
      isLoggedIn: _isLoggedIn,
      location: state.matchedLocation,
      isApprovedMember: _isApprovedMember,
      isInitialDataLoaded: _isInitialDataLoaded,
      isAuthResolved: _isAuthResolved,
    );
  }
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  final notifier = RouterNotifier(ref);
  ref.onDispose(notifier.dispose);
  return notifier;
});

/// Provider for [GoRouter] with authentication, preloading, and household redirect guards.
final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => _buildFadeSlidePage(
          key: state.pageKey,
          child: const AppSplashScreen(),
        ),
      ),
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => _buildFadeSlidePage(
          key: state.pageKey,
          child: const MainShellScreen(),
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _buildFadeSlidePage(
          key: state.pageKey,
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/household-setup',
        pageBuilder: (context, state) => _buildFadeSlidePage(
          key: state.pageKey,
          child: const HouseholdSetupScreen(),
        ),
      ),
      GoRoute(
        path: '/create-list',
        pageBuilder: (context, state) => _buildFadeSlidePage(
          key: state.pageKey,
          child: const CreateListScreen(),
        ),
      ),
      GoRoute(
        path: '/shopping-list/:id',
        pageBuilder: (context, state) {
          final listId = state.pathParameters['id'] ?? '';
          return _buildFadeSlidePage(
            key: state.pageKey,
            child: ActiveListScreen(listId: listId),
          );
        },
      ),
    ],
  );
});
