import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/nav_bar.dart';
import '../widgets/account_button.dart';
import '../widgets/next_appointment_card.dart';
import '../features/authentication/presentation/auth_provider.dart';
import '../services/connectivity_service.dart';
import '../services/sync_service.dart';
import '../models/sync_status.dart';
import 'doctor_search_screen.dart';
import 'prescriptions_screen.dart';
import 'appointments_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const PrescriptionsScreen(),
    const AppointmentsScreen(),
    const DoctorSearchScreen(),
    const Center(
        child: Text('Medical Records', style: TextStyle(color: Colors.white))),
  ];

  void setSelectedIndex(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Sync/connectivity status banner
          const _SyncStatusBanner(),
          Expanded(child: _screens[_selectedIndex]),
        ],
      ),
      bottomNavigationBar: NavBar(
        selectedIndex: _selectedIndex,
        onItemSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}

/// Shows a small banner when offline or when sync operations are pending.
class _SyncStatusBanner extends StatelessWidget {
  const _SyncStatusBanner();

  @override
  Widget build(BuildContext context) {
    return Consumer2<ConnectivityService, SyncService>(
      builder: (context, connectivity, syncService, _) {
        if (connectivity.isOnline && !syncService.hasPendingItems) {
          return const SizedBox.shrink();
        }

        Color bannerColor;
        IconData bannerIcon;
        String bannerText;

        if (!connectivity.isOnline) {
          bannerColor = Colors.orange.shade800;
          bannerIcon = Icons.cloud_off;
          bannerText = 'You are offline — changes will sync when reconnected';
        } else if (syncService.overallStatus == SyncStatus.uploading) {
          bannerColor = Colors.blue.shade800;
          bannerIcon = Icons.cloud_upload;
          bannerText = 'Syncing ${syncService.pendingCount} pending items...';
        } else if (syncService.overallStatus == SyncStatus.failed) {
          bannerColor = Colors.red.shade800;
          bannerIcon = Icons.error_outline;
          bannerText = 'Some items failed to sync';
        } else {
          bannerColor = Colors.orange.shade800;
          bannerIcon = Icons.hourglass_empty;
          bannerText = '${syncService.pendingCount} items pending sync';
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: bannerColor,
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                Icon(bannerIcon, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    bannerText,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
                if (syncService.overallStatus == SyncStatus.failed)
                  TextButton(
                    onPressed: () => syncService.processQueue(),
                    child: const Text(
                      'Retry',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final _HomeScreenState? homeState =
        context.findAncestorStateOfType<_HomeScreenState>();
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Welcome back,',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Consumer<AuthProvider>(
                        builder: (context, authProvider, _) {
                          return Text(
                            authProvider.currentUser?.fullName ?? 'Guest',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.secondary,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const AccountButton(),
                ],
              ),
              const SizedBox(height: 32),
              NextAppointmentCard(
                onTap: () {
                  // Navigate to appointments screen
                  if (homeState != null) {
                    homeState.setSelectedIndex(
                        2); // Index of the appointments screen
                  }
                },
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  const Text(
                    'Recent Prescriptions',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      // Navigate to prescriptions screen
                      if (homeState != null) {
                        homeState.setSelectedIndex(
                            1); // Index of the prescriptions screen
                      }
                    },
                    child: Row(
                      children: [
                        Text(
                          'View All',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward,
                          color: Theme.of(context).colorScheme.secondary,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/prescription.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
