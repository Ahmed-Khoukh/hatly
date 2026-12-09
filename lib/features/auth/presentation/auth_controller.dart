import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/firebase_providers.dart';
import '../../../core/services/notification_service.dart';
import '../../household/presentation/household_controller.dart';
import '../data/auth_repository.dart';
import '../domain/user_model.dart';

/// Provider for [AuthRepository].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    auth: ref.watch(firebaseAuthProvider),
    firestore: ref.watch(firebaseFirestoreProvider),
  );
});

/// StreamProvider listening to Firebase Auth state changes.
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

/// StreamProvider watching the current logged-in user's Firestore profile.
/// Pure read-only stream delegating to repository without any Firestore write side-effects.
final userProfileProvider = StreamProvider<UserModel?>((ref) async* {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) {
    yield null;
    return;
  }

  yield* ref.watch(authRepositoryProvider).watchUserProfile(authUser.uid);
});

/// Provider checking if initial app data has finished loading (ONLY triggers on cold boot, not stream refreshes).
final appInitialDataLoaderProvider = Provider<AsyncValue<bool>>((ref) {
  final authUser = ref.watch(authStateProvider).value;
  if (authUser == null) {
    return const AsyncValue.data(false);
  }

  final userProfileState = ref.watch(userProfileProvider);
  final householdState = ref.watch(currentHouseholdProvider);

  // Return loading until BOTH userProfile AND currentHousehold initial stream values are fully resolved
  if (!userProfileState.hasValue || !householdState.hasValue) {
    return const AsyncValue.loading();
  }

  return const AsyncValue.data(true);
});

/// StateNotifier for managing auth actions (sign in, sign up, sign out, profile updates).
class AuthController extends StateNotifier<AsyncValue<void>> {
  final AuthRepository repository;
  final NotificationService notificationService;

  AuthController({
    required this.repository,
    required this.notificationService,
  }) : super(const AsyncValue.data(null));

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => repository.signInWithEmail(
          email: email,
          password: password,
        ));
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => repository.signUpWithEmail(
          email: email,
          password: password,
          name: name,
        ));
  }

  Future<void> updateProfile(String name) async {
    final user = repository.currentUser;
    if (user == null) return;

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => repository.updateUserProfile(
        uid: user.uid,
        name: name,
      ),
    );
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await notificationService.cleanupOnSignOut();
      await repository.signOut();
    });
  }
}

/// StateNotifierProvider for [AuthController].
final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController(
    repository: ref.watch(authRepositoryProvider),
    notificationService: ref.watch(notificationServiceProvider),
  );
});
