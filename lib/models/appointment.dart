import 'package:hive/hive.dart';
import 'doctor.dart';

part 'appointment.g.dart';

@HiveType(typeId: 3)
enum AppointmentStatus {
  @HiveField(0)
  upcoming,
  @HiveField(1)
  completed,
  @HiveField(2)
  canceled,
}

@HiveType(typeId: 2)
class Appointment extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final Doctor doctor;

  @HiveField(2)
  final DateTime dateTime;

  @HiveField(3)
  final String reason;

  @HiveField(4)
  final AppointmentStatus status;

  @HiveField(5)
  final String? userUid;

  Appointment({
    required this.id,
    required this.doctor,
    required this.dateTime,
    required this.reason,
    required this.status,
    this.userUid,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'doctor': doctor.toMap(),
      'dateTime': dateTime.toIso8601String(),
      'reason': reason,
      'status': status.name,
      if (userUid != null) 'userUid': userUid,
    };
  }

  factory Appointment.fromMap(Map<String, dynamic> map, {String? id}) {
    return Appointment(
      id: id ?? map['id'] ?? '',
      doctor: Doctor.fromMap(map['doctor'] ?? {}),
      dateTime: DateTime.tryParse(map['dateTime'] ?? '') ?? DateTime.now(),
      reason: map['reason'] ?? '',
      status: AppointmentStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => AppointmentStatus.upcoming,
      ),
      userUid: map['userUid'] ?? map['userEmail'],
    );
  }
}
