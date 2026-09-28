import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../domain/user_model.dart';

class AuthRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  AuthRepository({
    required this.auth,
    required this.firestore,
  });

  /// Stream of Firebase Authentication state changes.
  Stream<User?> get authStateChanges => auth.authStateChanges();

  /// Get currently signed-in Firebase user.
  User? get currentUser => auth.currentUser;

  /// Stream of user profile from Firestore.
  Stream<UserModel?> watchUserProfile(String uid) {
    return firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }

  /// Sign in with email and password. Ensures Firestore user profile exists.
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    if (credential.user != null) {
      await ensureUserProfile(credential.user!);
    }

    return credential;
  }

  /// Ensures Firestore user document exists and links to their household if unlinked.
  Future<void> ensureUserProfile(User user) async {
    try {
      final docRef = firestore.collection('users').doc(user.uid);
      final doc = await docRef.get();

      final fallbackName = (user.displayName != null && user.displayName!.isNotEmpty)
          ? user.displayName!
          : (user.email != null && user.email!.isNotEmpty
              ? user.email!.split('@')[0]
              : 'Family Member');
      final fallbackEmail = user.email ?? '';

      if (!doc.exists || doc.data() == null) {
        await docRef.set({
          'uid': user.uid,
          'name': fallbackName,
          'email': fallbackEmail,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } else {
        final data = doc.data()!;
        final updates = <String, dynamic>{};
        if (data['name'] == null) updates['name'] = fallbackName;
        if (data['email'] == null) updates['email'] = fallbackEmail;
        if (updates.isNotEmpty) {
          updates['updatedAt'] = FieldValue.serverTimestamp();
          await docRef.set(updates, SetOptions(merge: true));
        }
      }

      // Check if user has no householdId, but belongs to a household in Firestore
      final freshDoc = await docRef.get();
      final currentHouseholdId = freshDoc.data()?['householdId'] as String?;
      if (currentHouseholdId == null || currentHouseholdId.isEmpty) {
        final query = await firestore
            .collection('households')
            .where('memberIds', arrayContains: user.uid)
            .limit(1)
            .get();

        if (query.docs.isNotEmpty) {
          await docRef.set({
            'householdId': query.docs.first.id,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      }
    } catch (e) {
      debugPrint('AuthRepository: ensureUserProfile error: $e');
    }
  }

  /// Sign up with email, password, and display name.
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim();

    final credential = await auth.createUserWithEmailAndPassword(
      email: cleanEmail,
      password: password,
    );

    if (credential.user != null) {
      final uid = credential.user!.uid;

      // 1. Update Firebase Auth display name
      try {
        await credential.user!.updateDisplayName(cleanName);
      } catch (e) {
        debugPrint('AuthRepository: updateDisplayName warning: $e');
      }

      // 2. Save complete user profile in Firestore users collection
      try {
        await firestore.collection('users').doc(uid).set({
          'uid': uid,
          'name': cleanName,
          'email': cleanEmail,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (e) {
        // Fallback retry if token propagation was pending right after account creation
        await Future.delayed(const Duration(milliseconds: 500));
        await firestore.collection('users').doc(uid).set({
          'uid': uid,
          'name': cleanName,
          'email': cleanEmail,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    }

    return credential;
  }

  /// Update user profile display name & email in Firestore & Firebase Auth.
  Future<void> updateUserProfile({
    required String uid,
    required String name,
    String? email,
  }) async {
    final cleanName = name.trim();

    final Map<String, dynamic> updates = {
      'name': cleanName,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (email != null && email.trim().isNotEmpty) {
      updates['email'] = email.trim();
    }

    await firestore
        .collection('users')
        .doc(uid)
        .set(updates, SetOptions(merge: true));

    if (auth.currentUser != null && auth.currentUser!.uid == uid) {
      await auth.currentUser!.updateDisplayName(cleanName);
    }
  }

  /// Sign out the current user and clear their FCM device token.
  Future<void> signOut() async {
    final uid = auth.currentUser?.uid;
    if (uid != null) {
      try {
        await firestore.collection('users').doc(uid).update({
          'fcmToken': FieldValue.delete(),
        });
      } catch (e) {
        debugPrint('AuthRepository: clear fcmToken on signout warning: $e');
      }
    }
    await auth.signOut();
  }
}
