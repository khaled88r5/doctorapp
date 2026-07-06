import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/app_constants.dart';
import '../models/appointment.dart';
import '../services/firestore_service.dart';

class AppointmentRepository {
  final FirestoreService _firestoreService;

  AppointmentRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  List<Appointment> getCachedAppointments() {
    try {
      final box = Hive.box<Appointment>(AppConstants.appointmentsBox);
      return box.values.toList();
    } catch (e) {
      debugPrint('Error loading cached appointments: $e');
      return [];
    }
  }

  Future<List<Appointment>> fetchAndCacheAppointments(String userUid) async {
    try {
      final appointments = await _firestoreService.getAppointments(userUid);
      await _cacheAppointments(appointments);
      return appointments;
    } catch (e) {
      debugPrint('Error fetching appointments from Firestore: $e');
      return getCachedAppointments();
    }
  }

  Future<void> addAppointment(
      Appointment appointment, List<Appointment> currentList) async {
    await _firestoreService.addAppointment(appointment);
    currentList.add(appointment);
    await _cacheAppointments(currentList);
  }

  Future<void> updateAppointmentStatus(String id, AppointmentStatus status,
      List<Appointment> currentList) async {
    final index = currentList.indexWhere((a) => a.id == id);
    if (index != -1) {
      final appointment = currentList[index];
      final updatedAppointment = Appointment(
        id: appointment.id,
        doctor: appointment.doctor,
        dateTime: appointment.dateTime,
        reason: appointment.reason,
        status: status,
        userUid: appointment.userUid,
      );
      currentList[index] = updatedAppointment;
      await _firestoreService.updateAppointmentStatus(id, status);
      await _cacheAppointments(currentList);
    }
  }

  Future<void> rescheduleAppointment(
      String id, DateTime newDateTime, List<Appointment> currentList) async {
    final index = currentList.indexWhere((a) => a.id == id);
    if (index != -1) {
      final appointment = currentList[index];
      final updatedAppointment = Appointment(
        id: appointment.id,
        doctor: appointment.doctor,
        dateTime: newDateTime,
        reason: appointment.reason,
        status: appointment.status,
        userUid: appointment.userUid,
      );
      currentList[index] = updatedAppointment;
      await _firestoreService.addAppointment(updatedAppointment);
      await _cacheAppointments(currentList);
    }
  }

  Future<void> deleteAppointment(
      String id, List<Appointment> currentList) async {
    currentList.removeWhere((a) => a.id == id);
    await _firestoreService.updateAppointmentStatus(
        id, AppointmentStatus.canceled);
    await _cacheAppointments(currentList);
  }

  Future<void> _cacheAppointments(List<Appointment> appointments) async {
    try {
      final box = Hive.box<Appointment>(AppConstants.appointmentsBox);
      await box.clear();
      for (final appointment in appointments) {
        await box.put(appointment.id, appointment);
      }
    } catch (e) {
      debugPrint('Error caching appointments: $e');
    }
  }
}
