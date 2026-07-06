import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/foundation.dart';

/// Thin wrapper around Firebase Authentication SDK.
///
/// This is the ONLY place in the app that interacts with FirebaseAuth directly.
/// All authentication flows go through this service.
class AuthService {
  final firebase_auth.FirebaseAuth _firebaseAuth;

  AuthService({firebase_auth.FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance;

  /// Stream of auth state changes (sign-in, sign-out).
  Stream<firebase_auth.User?> get authStateChanges =>
      _firebaseAuth.authStateChanges();

  /// The currently signed-in Firebase user, or null.
  firebase_auth.User? get currentUser => _firebaseAuth.currentUser;

  /// Whether a user is currently signed in.
  bool get isAuthenticated => _firebaseAuth.currentUser != null;

  /// Sign in with email and password via Firebase Auth.
  ///
  /// Throws [firebase_auth.FirebaseAuthException] on failure with codes like:
  /// - `user-not-found`
  /// - `wrong-password`
  /// - `invalid-email`
  /// - `user-disabled`
  Future<firebase_auth.UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on firebase_auth.FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuth signIn error: ${e.code} - ${e.message}');
      rethrow;
    }
  }

  /// Create a new user account with email and password via Firebase Auth.
  ///
  /// Throws [firebase_auth.FirebaseAuthException] on failure with codes like:
  /// - `email-already-in-use`
  /// - `weak-password`
  /// - `invalid-email`
  Future<firebase_auth.UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on firebase_auth.FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuth signUp error: ${e.code} - ${e.message}');
      rethrow;
    }
  }

  /// Sign out the current user.
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  /// Send a password reset email.
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on firebase_auth.FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuth password reset error: ${e.code} - ${e.message}');
      rethrow;
    }
  }
}
