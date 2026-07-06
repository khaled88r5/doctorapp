import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/app_constants.dart';
import '../models/prescription.dart';
import '../services/firestore_service.dart';

class PrescriptionRepository {
  final FirestoreService _firestoreService;

  PrescriptionRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  List<Prescription> getCachedPrescriptions() {
    try {
      final box = Hive.box(AppConstants.prescriptionsBox);
      final prescriptions = <Prescription>[];
      for (final key in box.keys) {
        final Map<dynamic, dynamic> map = box.get(key);
        prescriptions.add(Prescription.fromMap(Map<String, dynamic>.from(map),
            id: key.toString()));
      }
      return prescriptions;
    } catch (e) {
      debugPrint('Error loading cached prescriptions: $e');
      return [];
    }
  }

  Future<List<Prescription>> fetchAndCachePrescriptions(String userUid) async {
    try {
      final prescriptions = await _firestoreService.getPrescriptions(userUid);
      await _cachePrescriptions(prescriptions);
      return prescriptions;
    } catch (e) {
      debugPrint('Error fetching prescriptions from Firestore: $e');
      return getCachedPrescriptions();
    }
  }

  Future<void> addPrescription(
      Prescription prescription, List<Prescription> currentList) async {
    final docId = await _firestoreService.addPrescription(prescription);
    final newPrescription = Prescription(
      id: docId,
      title: prescription.title,
      date: prescription.date,
      doctor: prescription.doctor,
      description: prescription.description,
      type: prescription.type,
      status: prescription.status,
      prescription: prescription.prescription,
      userUid: prescription.userUid,
      imageUrl: prescription.imageUrl,
    );
    currentList.add(newPrescription);
    await _cachePrescriptions(currentList);
  }

  Future<void> _cachePrescriptions(List<Prescription> prescriptions) async {
    try {
      final box = Hive.box(AppConstants.prescriptionsBox);
      await box.clear();
      for (final p in prescriptions) {
        await box.put(p.id, p.toMap());
      }
    } catch (e) {
      debugPrint('Error caching prescriptions: $e');
    }
  }
}
