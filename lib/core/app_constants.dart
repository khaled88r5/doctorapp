class AppConstants {
  static const String appTitle = 'Doctor App';

  // Hive box names
  static const String doctorsBox = 'doctors';
  static const String usersBox = 'users';
  static const String appointmentsBox = 'appointments';
  static const String preferencesBox = 'user_preferences';
  static const String syncQueueBox = 'sync_queue';
  static const String imageCacheBox = 'image_cache';
  static const String prescriptionsBox = 'prescriptions';

  static const String defaultSpecialty = 'All';

  // Default user references (for seeded data only — not for auth)
  static const String defaultUserEmail = 'khaled88r51@gmail.com';
  static const String defaultUserFullName = 'Khaled Magde';

  // Sync constants
  static const int maxRetryCount = 3;
  static const Duration retryBaseDelay = Duration(seconds: 2);
}
