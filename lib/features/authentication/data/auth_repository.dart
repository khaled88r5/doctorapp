import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/app_constants.dart';
import '../../../models/user.dart';
import '../../../services/firestore_service.dart';
import 'auth_service.dart';

/// Coordinates between Firebase Auth and Firestore for user operations.
///
/// Handles the full lifecycle:
/// - Sign up: Firebase Auth account → Firestore profile document
/// - Sign in: Firebase Auth → Fetch/cache Firestore profile
/// - Sign out: Firebase Auth sign-out → Clear local cache
/// - Profile sync: Read/write profile data to Firestore, cache in Hive
class AuthRepository {
  final AuthService _authService;
  final FirestoreService _firestoreService;

  AuthRepository({
    required AuthService authService,
    required FirestoreService firestoreService,
  })  : _authService = authService,
        _firestoreService = firestoreService;

  /// Create a new account via Firebase Auth, then create a Firestore profile.
  ///
  /// Returns the created [User] profile.
  Future<User> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    // 1. Create Firebase Auth account
    final credential = await _authService.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final firebaseUser = credential.user!;

    // 2. Update display name in Firebase Auth
    await firebaseUser.updateDisplayName(fullName);

    // 3. Create Firestore profile document
    final user = User(
      uid: firebaseUser.uid,
      email: email,
      fullName: fullName,
    );

    await _firestoreService.addUser(user);

    // 4. Cache locally
    await _cacheUser(user);

    return user;
  }

  /// Sign in via Firebase Auth and fetch the Firestore profile.
  ///
  /// Returns the [User] profile.
  Future<User> signIn({
    required String email,
    required String password,
  }) async {
    // 1. Authenticate with Firebase Auth
    final credential = await _authService.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final firebaseUser = credential.user!;

    // 2. Fetch profile from Firestore
    User? user = await _firestoreService.getUserByUid(firebaseUser.uid);

    // If profile doesn't exist yet (e.g., user was created via Firebase console),
    // create a basic profile from the Firebase Auth data.
    if (user == null) {
      user = User(
        uid: firebaseUser.uid,
        email: firebaseUser.email ?? email,
        fullName: firebaseUser.displayName ?? email.split('@').first,
      );
      await _firestoreService.addUser(user);
    }

    // 3. Cache locally
    await _cacheUser(user);

    return user;
  }

  /// Sign out: clears Firebase Auth session and local user cache.
  Future<void> signOut() async {
    await _authService.signOut();
    await _clearCachedUser();
  }

  /// Get the cached user profile from Hive (for offline access).
  Future<User?> getCachedUser() async {
    try {
      final box = Hive.box(AppConstants.preferencesBox);
      final uid = box.get('current_user_uid');
      if (uid == null) return null;

      final usersBox = Hive.box<User>(AppConstants.usersBox);
      return usersBox.get(uid);
    } catch (e) {
      debugPrint('Error getting cached user: $e');
      return null;
    }
  }

  /// Refresh the user profile from Firestore and update local cache.
  Future<User?> refreshUserProfile(String uid) async {
    try {
      final user = await _firestoreService.getUserByUid(uid);
      if (user != null) {
        await _cacheUser(user);
      }
      return user;
    } catch (e) {
      debugPrint('Error refreshing user profile: $e');
      return null;
    }
  }

  /// Update the user profile in Firestore and local cache.
  Future<void> updateProfile(User user) async {
    await _firestoreService.updateUser(user);
    await _cacheUser(user);
  }

  /// Cache user profile data in Hive.
  Future<void> _cacheUser(User user) async {
    try {
      final box = Hive.box(AppConstants.preferencesBox);
      await box.put('current_user_uid', user.uid);

      final usersBox = Hive.box<User>(AppConstants.usersBox);
      await usersBox.put(user.uid, user);
    } catch (e) {
      debugPrint('Error caching user: $e');
    }
  }

  /// Clear cached user data on sign-out.
  Future<void> _clearCachedUser() async {
    try {
      final box = Hive.box(AppConstants.preferencesBox);
      await box.delete('current_user_uid');
      // Note: We don't clear the users box entirely — only the reference.
      // Cached profile can remain for offline re-display if needed.
    } catch (e) {
      debugPrint('Error clearing cached user: $e');
    }
  }
}
