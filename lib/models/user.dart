import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 1)
class User extends HiveObject {
  /// Firebase Auth UID — the authoritative identifier for this user.
  @HiveField(0)
  final String uid;

  @HiveField(1)
  final String email;

  @HiveField(2)
  final String fullName;

  @HiveField(3)
  final DateTime createdAt;

  /// Download URL from Firebase Storage for the profile image.
  @HiveField(4)
  final String? profileImageUrl;

  /// Local cached file path for offline access to the profile image.
  @HiveField(5)
  final String? profileImageLocalPath;

  User({
    required this.uid,
    required this.email,
    required this.fullName,
    DateTime? createdAt,
    this.profileImageUrl,
    this.profileImageLocalPath,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'createdAt': createdAt.toIso8601String(),
      if (profileImageUrl != null) 'profileImageUrl': profileImageUrl,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      fullName: map['fullName'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      profileImageUrl: map['profileImageUrl'],
    );
  }

  /// Creates a copy of this User with optionally overridden fields.
  User copyWith({
    String? uid,
    String? email,
    String? fullName,
    DateTime? createdAt,
    String? profileImageUrl,
    String? profileImageLocalPath,
  }) {
    return User(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      createdAt: createdAt ?? this.createdAt,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      profileImageLocalPath:
          profileImageLocalPath ?? this.profileImageLocalPath,
    );
  }

  @override
  String toString() {
    return 'User(uid: $uid, email: $email, fullName: $fullName)';
  }
}
