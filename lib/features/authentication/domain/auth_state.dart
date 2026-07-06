/// Represents the current authentication state of the application.
sealed class AuthState {
  const AuthState();
}

/// Initial state — authentication status has not been determined yet.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Currently checking authentication status (e.g., on app start).
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// User is authenticated and their profile is available.
class AuthAuthenticated extends AuthState {
  final String uid;
  final String email;
  final String displayName;

  const AuthAuthenticated({
    required this.uid,
    required this.email,
    required this.displayName,
  });
}

/// User is not authenticated.
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Authentication encountered an error.
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);
}
