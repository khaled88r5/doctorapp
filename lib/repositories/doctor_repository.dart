import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/app_constants.dart';
import '../models/doctor.dart';
import '../services/firestore_service.dart';

/// Repository for handling Doctor data.
/// Abstracts the data source (Firestore vs Hive Cache) from the presentation layer.
class DoctorRepository {
  final FirestoreService _firestoreService;

  DoctorRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  /// Fetch doctors, preferring local cache first, then refreshing from Firestore.
  /// Note: The refresh logic is usually handled by the caller to update UI,
  /// so here we expose methods to get cached and remote data separately,
  /// or a combined stream/future.

  /// Get cached doctors immediately.
  List<Doctor> getCachedDoctors() {
    try {
      final box = Hive.box<Doctor>(AppConstants.doctorsBox);
      return box.values.toList();
    } catch (e) {
      debugPrint('Error loading cached doctors: $e');
      return [];
    }
  }

  /// Fetch doctors from Firestore and update the local cache.
  Future<List<Doctor>> fetchAndCacheDoctors() async {
    try {
      final doctors = await _firestoreService.getDoctors();
      if (doctors.isNotEmpty) {
        await _cacheDoctors(doctors);
      }
      return doctors;
    } catch (e) {
      debugPrint('Error fetching doctors from Firestore: $e');
      // On failure, return whatever we have in the cache
      return getCachedDoctors();
    }
  }

  /// Cache doctors list in Hive for offline access.
  Future<void> _cacheDoctors(List<Doctor> doctors) async {
    try {
      final box = Hive.box<Doctor>(AppConstants.doctorsBox);
      await box.clear();
      for (final doctor in doctors) {
        await box.put(doctor.id, doctor);
      }
    } catch (e) {
      debugPrint('Error caching doctors: $e');
    }
  }
}
