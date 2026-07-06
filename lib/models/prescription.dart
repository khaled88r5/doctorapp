class Prescription {
  final String id;
  final String title;
  final String date;
  final String doctor;
  final String description;
  final String type;
  final String status;
  final String prescription;
  final String? userUid;
  final String? imageUrl;

  const Prescription({
    required this.id,
    required this.title,
    required this.date,
    required this.doctor,
    required this.description,
    required this.type,
    required this.status,
    required this.prescription,
    this.userUid,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'doctor': doctor,
      'description': description,
      'type': type,
      'status': status,
      'prescription': prescription,
      if (userUid != null) 'userUid': userUid,
      if (imageUrl != null) 'imageUrl': imageUrl,
    };
  }

  factory Prescription.fromMap(Map<String, dynamic> map, {String? id}) {
    return Prescription(
      id: id ?? map['id'] ?? '',
      title: map['title'] ?? '',
      date: map['date'] ?? '',
      doctor: map['doctor'] ?? '',
      description: map['description'] ?? '',
      type: map['type'] ?? '',
      status: map['status'] ?? '',
      prescription: map['prescription'] ?? '',
      userUid: map['userUid'] ?? map['userEmail'],
      imageUrl: map['imageUrl'],
    );
  }
}
