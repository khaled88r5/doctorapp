import 'package:flutter/foundation.dart';
import '../models/appointment.dart';
import '../repositories/appointment_repository.dart';

class AppointmentProvider extends ChangeNotifier {
  final AppointmentRepository _appointmentRepository;
  List<Appointment> _appointments = [];
  AppointmentStatus _selectedStatus = AppointmentStatus.upcoming;
  bool _isLoading = false;
  String? _currentUserUid;

  AppointmentProvider({required AppointmentRepository appointmentRepository})
      : _appointmentRepository = appointmentRepository;

  bool get isLoading => _isLoading;

  /// Set the current user's UID — must be called after authentication.
  void setCurrentUserUid(String? uid) {
    if (_currentUserUid != uid) {
      _currentUserUid = uid;
      if (uid != null) {
        _initializeAppointments();
      } else {
        _appointments.clear();
        notifyListeners();
      }
    }
  }

  /// Initialize appointments with offline-first strategy.
  Future<void> _initializeAppointments() async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Load from Hive cache first for instant display
      final cached = _appointmentRepository.getCachedAppointments();
      if (cached.isNotEmpty) {
        _appointments = cached;
        notifyListeners();
      }

      // 2. Refresh from Firestore
      if (_currentUserUid != null) {
        final firestoreAppointments = await _appointmentRepository
            .fetchAndCacheAppointments(_currentUserUid!);
        if (firestoreAppointments.isNotEmpty) {
          _appointments = firestoreAppointments;
        }
      }
    } catch (e) {
      debugPrint('Error initializing appointments: $e');
      // Intentionally leaving _appointments empty on failure
      // rather than showing fake mock data.
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Appointment> get appointments {
    final filtered =
        _appointments.where((a) => a.status == _selectedStatus).toList();
    filtered.sort(
      (a, b) => _selectedStatus == AppointmentStatus.upcoming
          ? a.dateTime.compareTo(b.dateTime) // Ascending for upcoming
          : b.dateTime.compareTo(a.dateTime),
    ); // Descending for past appointments
    return filtered;
  }

  AppointmentStatus get selectedStatus => _selectedStatus;

  void setSelectedStatus(AppointmentStatus status) {
    _selectedStatus = status;
    notifyListeners();
  }

  Future<void> addAppointment(Appointment appointment) async {
    try {
      await _appointmentRepository.addAppointment(appointment, _appointments);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding appointment: $e');
    }
  }

  Future<void> updateAppointmentStatus(
    String id,
    AppointmentStatus status,
  ) async {
    try {
      await _appointmentRepository.updateAppointmentStatus(
          id, status, _appointments);
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating appointment status: $e');
    }
  }

  Future<void> rescheduleAppointment(String id, DateTime newDateTime) async {
    try {
      await _appointmentRepository.rescheduleAppointment(
          id, newDateTime, _appointments);
      notifyListeners();
    } catch (e) {
      debugPrint('Error rescheduling appointment: $e');
    }
  }

  Future<void> deleteAppointment(String id) async {
    try {
      await _appointmentRepository.deleteAppointment(id, _appointments);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting appointment: $e');
    }
  }

  Appointment? getNextAppointment() {
    final now = DateTime.now();
    final upcomingAppointments = _appointments
        .where(
          (a) =>
              a.status == AppointmentStatus.upcoming && a.dateTime.isAfter(now),
        )
        .toList();

    if (upcomingAppointments.isEmpty) return null;

    upcomingAppointments.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return upcomingAppointments.first;
  }

  // Get appointments by status
  List<Appointment> getAppointmentsByStatus(AppointmentStatus status) {
    return _appointments.where((a) => a.status == status).toList();
  }

  // Get all appointments (for admin purposes)
  List<Appointment> get allAppointments => List.from(_appointments);

  // Clear all appointments (for testing/reset purposes)
  Future<void> clearAllAppointments() async {
    try {
      _appointments.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing appointments: $e');
    }
  }

  /// Force refresh appointments from Firestore.
  Future<void> refreshAppointments() async {
    if (_currentUserUid == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      final appointments = await _appointmentRepository
          .fetchAndCacheAppointments(_currentUserUid!);
      _appointments = appointments;
    } catch (e) {
      debugPrint('Error refreshing appointments: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
