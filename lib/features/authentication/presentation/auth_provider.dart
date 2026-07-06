import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/foundation.dart';
import '../../../models/user.dart';
import '../data/auth_service.dart';
import '../data/auth_repository.dart';
import '../domain/auth_state.dart';

/// ChangeNotifier that manages authentication state for the entire app.
///
/// Listens to Firebase Auth state changes and exposes the current [AuthState]
/// along with the user's profile. This is the single source of truth for
/// whether a user is authenticated.
class AuthProvider with ChangeNotifier {
  final AuthService _authService;
  final AuthRepository _authRepository;

  AuthState _state = const AuthInitial();
  User? _currentUser;
  StreamSubscription<firebase_auth.User?>? _authSubscription;

  AuthProvider({
    required AuthService authService,
    required AuthRepository authRepository,
  })  : _authService = authService,
        _authRepository = authRepository {
    _init();
  }

  AuthState get state => _state;
  User? get currentUser => _currentUser;
  bool get isAuthenticated => _state is AuthAuthenticated;
  bool get isLoading => _state is AuthLoading;

  /// Get user initials for avatar display.
  String getUserInitials() {
    if (_currentUser == null) return '';

    List<String> nameParts = _currentUser!.fullName.split(' ');
    if (nameParts.length > 1) {
      return '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
    } else if (nameParts.isNotEmpty && nameParts[0].isNotEmpty) {
      return nameParts[0][0].toUpperCase();
    }
    return '';
  }

  /// Initialize by listening to Firebase Auth state changes.
  void _init() {
    _state = const AuthLoading();
    notifyListeners();

    _authSubscription = _authService.authStateChanges.listen(
      _onAuthStateChanged,
      onError: (error) {
        _state = AuthError(error.toString());
        _currentUser = null;
        notifyListeners();
      },
    );
  }

  /// Called whenever Firebase Auth state changes (sign-in or sign-out).
  Future<void> _onAuthStateChanged(firebase_auth.User? firebaseUser) async {
    if (firebaseUser == null) {
      // User is signed out
      _state = const AuthUnauthenticated();
      _currentUser = null;
      notifyListeners();
    } else {
      // User is signed in — fetch/refresh profile
      _state = const AuthLoading();
      notifyListeners();

      try {
        // Try to refresh from Firestore first
        User? user = await _authRepository.refreshUserProfile(firebaseUser.uid);

        // Fall back to cached profile if Firestore is unreachable
        user ??= await _authRepository.getCachedUser();

        if (user != null) {
          _currentUser = user;
          _state = AuthAuthenticated(
            uid: user.uid,
            email: user.email,
            displayName: user.fullName,
          );
        } else {
          // Firebase Auth user exists but no profile — create a basic one
          _currentUser = User(
            uid: firebaseUser.uid,
            email: firebaseUser.email ?? '',
            fullName: firebaseUser.displayName ?? 'User',
          );
          _state = AuthAuthenticated(
            uid: _currentUser!.uid,
            email: _currentUser!.email,
            displayName: _currentUser!.fullName,
          );
        }
      } catch (e) {
        debugPrint('Error fetching user profile: $e');
        // Try cached profile on network error
        final cached = await _authRepository.getCachedUser();
        if (cached != null) {
          _currentUser = cached;
          _state = AuthAuthenticated(
            uid: cached.uid,
            email: cached.email,
            displayName: cached.fullName,
          );
        } else {
          _state = AuthError('Failed to load user profile: $e');
          _currentUser = null;
        }
      }
      notifyListeners();
    }
  }

  /// Sign in with email and password.
  ///
  /// Returns the authenticated [User] on success.
  /// Throws on failure with a user-friendly error message.
  Future<User> signIn({
    required String email,
    required String password,
  }) async {
    _state = const AuthLoading();
    notifyListeners();

    try {
      final user = await _authRepository.signIn(
        email: email,
        password: password,
      );
      _currentUser = user;
      _state = AuthAuthenticated(
        uid: user.uid,
        email: user.email,
        displayName: user.fullName,
      );
      notifyListeners();
      return user;
    } on firebase_auth.FirebaseAuthException catch (e) {
      final message = _mapFirebaseAuthError(e.code);
      _state = AuthError(message);
      _currentUser = null;
      notifyListeners();
      throw Exception(message);
    } catch (e) {
      _state = AuthError(e.toString());
      _currentUser = null;
      notifyListeners();
      rethrow;
    }
  }

  /// Register a new account with email, password, and full name.
  ///
  /// Returns the created [User] on success.
  /// Throws on failure with a user-friendly error message.
  Future<User> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    _state = const AuthLoading();
    notifyListeners();

    try {
      final user = await _authRepository.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
      // Sign out after registration so user goes to login screen
      await _authRepository.signOut();
      _state = const AuthUnauthenticated();
      _currentUser = null;
      notifyListeners();
      return user;
    } on firebase_auth.FirebaseAuthException catch (e) {
      final message = _mapFirebaseAuthError(e.code);
      _state = AuthError(message);
      _currentUser = null;
      notifyListeners();
      throw Exception(message);
    } catch (e) {
      _state = AuthError(e.toString());
      _currentUser = null;
      notifyListeners();
      rethrow;
    }
  }

  /// Sign out the current user, clearing local cached user data.
  Future<void> signOut() async {
    try {
      await _authRepository.signOut();
      _currentUser = null;
      _state = const AuthUnauthenticated();
      notifyListeners();
    } catch (e) {
      debugPrint('Error signing out: $e');
      _state = AuthError('Failed to sign out: $e');
      notifyListeners();
    }
  }

  /// Send a password reset email.
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _authService.sendPasswordResetEmail(email: email);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw Exception(_mapFirebaseAuthError(e.code));
    }
  }

  /// Map Firebase Auth error codes to user-friendly messages.
  String _mapFirebaseAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid email or password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak. Please use at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many sign-in attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return 'Authentication failed. Please try again. ($code)';
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
