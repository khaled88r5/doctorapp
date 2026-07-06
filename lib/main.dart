import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'core/app_constants.dart';
import 'core/app_config.dart';
import 'theme/app_theme.dart';

import 'features/authentication/data/auth_service.dart';
import 'features/authentication/data/auth_repository.dart';
import 'features/authentication/presentation/auth_provider.dart';
import 'features/authentication/domain/auth_state.dart';

import 'services/firestore_service.dart';
import 'services/connectivity_service.dart';
import 'services/image_cache_service.dart';
import 'services/image_storage_service.dart';
import 'services/sync_service.dart';
import 'services/local_storage_service.dart';

import 'repositories/doctor_repository.dart';
import 'repositories/appointment_repository.dart';
import 'repositories/prescription_repository.dart';

import 'providers/doctor_provider.dart';
import 'providers/appointment_provider.dart';
import 'providers/prescription_provider.dart';
import 'providers/user_provider.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize Hive securely and asynchronously
  await LocalStorageService.initialize();

  // Initialize services
  final firestoreService = FirestoreService();
  final authService = AuthService();
  final authRepository = AuthRepository(
    authService: authService,
    firestoreService: firestoreService,
  );
  final connectivityService = ConnectivityService();
  final imageCacheService = ImageCacheService();
  final imageStorageService = ImageStorageService(
    cacheService: imageCacheService,
  );
  final syncService = SyncService(
    connectivityService: connectivityService,
    imageStorageService: imageStorageService,
    firestoreService: firestoreService,
  );

  // Initialize Repositories
  final doctorRepository = DoctorRepository(firestoreService: firestoreService);
  final appointmentRepository =
      AppointmentRepository(firestoreService: firestoreService);
  final prescriptionRepository =
      PrescriptionRepository(firestoreService: firestoreService);

  runApp(MyApp(
    authService: authService,
    authRepository: authRepository,
    connectivityService: connectivityService,
    syncService: syncService,
    imageStorageService: imageStorageService,
    imageCacheService: imageCacheService,
    doctorRepository: doctorRepository,
    appointmentRepository: appointmentRepository,
    prescriptionRepository: prescriptionRepository,
  ));
}

class MyApp extends StatelessWidget {
  final AuthService authService;
  final AuthRepository authRepository;
  final ConnectivityService connectivityService;
  final SyncService syncService;
  final ImageStorageService imageStorageService;
  final ImageCacheService imageCacheService;
  final DoctorRepository doctorRepository;
  final AppointmentRepository appointmentRepository;
  final PrescriptionRepository prescriptionRepository;

  const MyApp({
    super.key,
    required this.authService,
    required this.authRepository,
    required this.connectivityService,
    required this.syncService,
    required this.imageStorageService,
    required this.imageCacheService,
    required this.doctorRepository,
    required this.appointmentRepository,
    required this.prescriptionRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 1) Authentication provider (Firebase Auth)
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            authService: authService,
            authRepository: authRepository,
          ),
        ),

        // 2) Connectivity service
        ChangeNotifierProvider.value(value: connectivityService),

        // 3) Sync service
        ChangeNotifierProvider.value(value: syncService),

        // 4) User profile provider
        ChangeNotifierProvider(create: (_) => UserProvider()),

        // 5) Doctor list & filters
        ChangeNotifierProvider(
            create: (_) => DoctorProvider(doctorRepository: doctorRepository)),

        // 6) Appointments store
        ChangeNotifierProvider(
            create: (_) => AppointmentProvider(
                appointmentRepository: appointmentRepository)),

        // 7) Prescriptions store, depends on DoctorProvider for images
        ChangeNotifierProxyProvider<DoctorProvider, PrescriptionProvider>(
          create: (_) => PrescriptionProvider(
              prescriptionRepository: prescriptionRepository),
          update: (_, dp, previous) => previous!..setDoctorProvider(dp),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appTitle,
        debugShowCheckedModeBanner: !AppConfig.isProduction,
        theme: AppTheme.theme,
        home: const AuthGate(),
      ),
    );
  }
}

/// Routes the user to the correct screen based on authentication state.
///
/// Listens to [AuthProvider] and automatically navigates between
/// the login screen and the home screen.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final state = authProvider.state;

        if (state is AuthLoading || state is AuthInitial) {
          // Show a loading/splash screen while checking auth state
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppConstants.appTitle,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.secondary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is AuthAuthenticated) {
          // Sync user data to dependent providers
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final userProvider =
                Provider.of<UserProvider>(context, listen: false);
            final appointmentProvider =
                Provider.of<AppointmentProvider>(context, listen: false);
            final prescriptionProvider =
                Provider.of<PrescriptionProvider>(context, listen: false);

            if (authProvider.currentUser != null) {
              userProvider.setCurrentUser(authProvider.currentUser);
              appointmentProvider.setCurrentUserUid(state.uid);
              prescriptionProvider.setCurrentUserUid(state.uid);
            }
          });

          return const HomeScreen();
        }

        // AuthUnauthenticated or AuthError → show login
        return const LoginScreen();
      },
    );
  }
}
