import 'package:hive/hive.dart';

part 'doctor.g.dart';

@HiveType(typeId: 0)
class Doctor extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String specialty;
  @HiveField(3)
  final String location;
  @HiveField(4)
  final double rating;
  @HiveField(5)
  final bool isAvailable;
  @HiveField(6)
  final String imageUrl;
  @HiveField(7)
  final String about;
  @HiveField(8)
  final List<String> availableDays;
  @HiveField(9)
  final List<String> availableTimeSlots;
  @HiveField(10)
  final String experience;
  @HiveField(11)
  final int patientsServed;
  @HiveField(12)
  final double consultationFee;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.location,
    required this.rating,
    required this.isAvailable,
    required this.imageUrl,
    required this.about,
    required this.availableDays,
    required this.availableTimeSlots,
    required this.experience,
    required this.patientsServed,
    required this.consultationFee,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'specialty': specialty,
      'location': location,
      'rating': rating,
      'isAvailable': isAvailable,
      'imageUrl': imageUrl,
      'about': about,
      'availableDays': availableDays,
      'availableTimeSlots': availableTimeSlots,
      'experience': experience,
      'patientsServed': patientsServed,
      'consultationFee': consultationFee,
    };
  }

  factory Doctor.fromMap(Map<String, dynamic> map, {String? id}) {
    return Doctor(
      id: id ?? map['id'] ?? '',
      name: map['name'] ?? '',
      specialty: map['specialty'] ?? '',
      location: map['location'] ?? '',
      rating: (map['rating'] ?? 0.0).toDouble(),
      isAvailable: map['isAvailable'] ?? false,
      imageUrl: map['imageUrl'] ?? '',
      about: map['about'] ?? '',
      availableDays: List<String>.from(map['availableDays'] ?? []),
      availableTimeSlots: List<String>.from(map['availableTimeSlots'] ?? []),
      experience: map['experience'] ?? '',
      patientsServed: map['patientsServed']?.toInt() ?? 0,
      consultationFee: (map['consultationFee'] ?? 0.0).toDouble(),
    );
  }
}
