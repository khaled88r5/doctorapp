import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/app_constants.dart';
import '../models/user.dart';
import '../services/firestore_service.dart';

/// Manages user **profile** data (read/write/cache).
///
/// Authentication is handled entirely by [AuthProvider].
/// This provider focuses on profile viewing and editing,
/// with Hive caching for offline access.
class UserProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  User? _currentUser;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  /// Get current user profile (may be from cache when offline).
  User? get currentUser => _currentUser;

  /// Check if a user profile is loaded.
  bool get hasUser => _currentUser != null;

  /// Set the current user from the auth flow (called by AuthProvider/screens).
  void setCurrentUser(User? user) {
    _currentUser = user;
    if (user != null) {
      _cacheUser(user);
    }
    notifyListeners();
  }

  /// Load user profile by UID. Tries Firestore first, falls back to Hive cache.
  Future<void> loadUserProfile(String uid) async {
    _isLoading = true;
    notifyListeners();
    try {
      // Try Firestore first
      final user = await _firestoreService.getUserByUid(uid);
      if (user != null) {
        _currentUser = user;
        await _cacheUser(user);
      } else {
        // Fall back to Hive cache
        await _loadCachedUser(uid);
      }
    } catch (e) {
      debugPrint('Error loading user profile from Firestore: $e');
      // Fall back to Hive cache on network error
      await _loadCachedUser(uid);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update user profile name. Syncs to Firestore and updates local cache.
  Future<void> updateUserProfile({
    required String uid,
    required String fullName,
  }) async {
    try {
      if (_currentUser != null && _currentUser!.uid == uid) {
        final updatedUser = _currentUser!.copyWith(fullName: fullName);
        await _firestoreService.updateUser(updatedUser);
        _currentUser = updatedUser;
        await _cacheUser(updatedUser);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating user profile: $e');
    }
  }

  /// Get user initials for avatar.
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

  /// Clear user data on sign-out.
  void clearUser() {
    _currentUser = null;
    notifyListeners();
  }

  /// Cache user in Hive for offline access.
  Future<void> _cacheUser(User user) async {
    try {
      final usersBox = Hive.box<User>(AppConstants.usersBox);
      await usersBox.put(user.uid, user);
    } catch (e) {
      debugPrint('Error caching user: $e');
    }
  }

  /// Load cached user from Hive.
  Future<void> _loadCachedUser(String uid) async {
    try {
      final usersBox = Hive.box<User>(AppConstants.usersBox);
      final cachedUser = usersBox.get(uid);
      if (cachedUser != null) {
        _currentUser = cachedUser;
      }
    } catch (e) {
      debugPrint('Error loading cached user: $e');
    }
  }
}
