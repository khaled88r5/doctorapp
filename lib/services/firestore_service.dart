import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/doctor.dart';
import '../models/prescription.dart';
import '../models/appointment.dart';
import '../models/user.dart';

/// Service for all Firestore operations.
///
/// This service uses Firebase Auth UIDs as document identifiers for users
/// (not email addresses). All user data operations reference UID.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  FirestoreService() {
    // Enable Firestore offline persistence (enabled by default on mobile,
    // but this ensures consistent behavior).
    _db.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  // ──────────────────────────────────────────────
  // Users (keyed by Firebase Auth UID)
  // ──────────────────────────────────────────────

  /// Get a user profile by Firebase Auth UID.
  Future<User?> getUserByUid(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return User.fromMap(doc.data()!);
    }
    return null;
  }

  /// Create or overwrite a user profile document (keyed by UID).
  Future<void> addUser(User user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  /// Update specific fields on a user profile.
  Future<void> updateUser(User user) async {
    await _db.collection('users').doc(user.uid).update({
      'fullName': user.fullName,
      if (user.profileImageUrl != null) 'profileImageUrl': user.profileImageUrl,
    });
  }

  // ──────────────────────────────────────────────
  // Doctors
  // ──────────────────────────────────────────────

  Future<List<Doctor>> getDoctors() async {
    final snapshot = await _db.collection('doctors').get();
    return snapshot.docs
        .map((doc) => Doctor.fromMap(doc.data(), id: doc.id))
        .toList();
  }

  Future<void> seedDoctors(List<Doctor> doctors) async {
    final batch = _db.batch();
    for (var doctor in doctors) {
      final docRef = _db.collection('doctors').doc(doctor.id);
      batch.set(docRef, doctor.toMap());
    }
    await batch.commit();
  }

  // ──────────────────────────────────────────────
  // Prescriptions
  // ──────────────────────────────────────────────

  Future<List<Prescription>> getPrescriptions(String userUid) async {
    final snapshot = await _db
        .collection('prescriptions')
        .where('userUid', isEqualTo: userUid)
        .get();
    return snapshot.docs
        .map((doc) => Prescription.fromMap(doc.data(), id: doc.id))
        .toList();
  }

  Future<String> addPrescription(Prescription prescription) async {
    final docRef = _db.collection('prescriptions').doc();
    final p = Prescription(
      id: docRef.id,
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
    await docRef.set(p.toMap());
    return docRef.id;
  }

  Future<void> seedPrescriptions(List<Prescription> prescriptions) async {
    final batch = _db.batch();
    for (var p in prescriptions) {
      final docRef = _db.collection('prescriptions').doc(p.id);
      batch.set(docRef, p.toMap());
    }
    await batch.commit();
  }

  // ──────────────────────────────────────────────
  // Appointments
  // ──────────────────────────────────────────────

  Future<List<Appointment>> getAppointments(String userUid) async {
    final snapshot = await _db
        .collection('appointments')
        .where('userUid', isEqualTo: userUid)
        .get();
    return snapshot.docs
        .map((doc) => Appointment.fromMap(doc.data(), id: doc.id))
        .toList();
  }

  Future<void> addAppointment(Appointment appointment) async {
    await _db
        .collection('appointments')
        .doc(appointment.id)
        .set(appointment.toMap());
  }

  Future<void> updateAppointmentStatus(
      String appointmentId, AppointmentStatus status) async {
    await _db.collection('appointments').doc(appointmentId).update({
      'status': status.name,
    });
  }

  Future<void> seedAppointments(List<Appointment> appointments) async {
    final batch = _db.batch();
    for (var a in appointments) {
      final docRef = _db.collection('appointments').doc(a.id);
      batch.set(docRef, a.toMap());
    }
    await batch.commit();
  }

  // ──────────────────────────────────────────────
  // Generic helpers (used by SyncService)
  // ──────────────────────────────────────────────

  /// Update a single field (image URL) on any document.
  Future<void> updateImageUrl({
    required String collection,
    required String docId,
    required String field,
    required String url,
  }) async {
    await _db.collection(collection).doc(docId).update({field: url});
  }

  /// Update arbitrary fields on a document.
  Future<void> updateFields({
    required String collection,
    required String docId,
    required Map<String, dynamic> fields,
  }) async {
    await _db.collection(collection).doc(docId).update(fields);
  }

  /// Set (create or overwrite) a document with given data.
  Future<void> setDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    await _db.collection(collection).doc(docId).set(data);
  }
}
