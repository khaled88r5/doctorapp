import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:doctorapp/features/authentication/data/auth_service.dart';

void main() {
  late MockFirebaseAuth mockAuth;
  late AuthService authService;

  setUp(() {
    mockAuth = MockFirebaseAuth();
    authService = AuthService(firebaseAuth: mockAuth);
  });

  test('isAuthenticated is false initially', () {
    expect(authService.isAuthenticated, isFalse);
    expect(authService.currentUser, isNull);
  });

  test('signInWithEmailAndPassword updates auth state', () async {
    // Add a mock user
    mockAuth = MockFirebaseAuth(
        mockUser: MockUser(
      isAnonymous: false,
      uid: 'someuid',
      email: 'test@example.com',
      displayName: 'Test User',
    ));
    authService = AuthService(firebaseAuth: mockAuth);

    final creds = await authService.signInWithEmailAndPassword(
      email: 'test@example.com',
      password: 'password123',
    );

    expect(creds.user, isNotNull);
    expect(creds.user!.uid, 'someuid');
    expect(authService.isAuthenticated, isTrue);
    expect(authService.currentUser?.email, 'test@example.com');
  });

  test('signOut clears auth state', () async {
    // Start with a signed in user
    mockAuth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(
          uid: 'someuid',
          email: 'test@example.com',
        ));
    authService = AuthService(firebaseAuth: mockAuth);

    expect(authService.isAuthenticated, isTrue);

    await authService.signOut();

    expect(authService.isAuthenticated, isFalse);
    expect(authService.currentUser, isNull);
  });
}
