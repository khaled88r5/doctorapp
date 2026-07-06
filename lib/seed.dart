import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:doctorapp/firebase_options.dart';
import 'package:doctorapp/services/firestore_service.dart';
import 'package:doctorapp/data/doctor_data.dart';
import 'package:doctorapp/data/prescription_data.dart';
import 'package:doctorapp/data/appointment_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final service = FirestoreService();

  print('Seeding Doctors...');
  await service.seedDoctors(DoctorData.doctors);
  print('Doctors seeded.');

  print('Seeding Prescriptions...');
  await service.seedPrescriptions(PrescriptionData.prescriptions);
  print('Prescriptions seeded.');

  print('Seeding Appointments...');
  await service.seedAppointments(AppointmentData.defaultAppointments);
  print('Appointments seeded.');

  print('Seeding COMPLETE.');
}
