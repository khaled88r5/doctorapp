import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/app_constants.dart';
import '../models/doctor.dart';
import '../models/user.dart';
import '../models/appointment.dart';
import '../models/sync_queue_item.dart';

/// Handles secure initialization and encryption of Hive boxes.
class LocalStorageService {
  static const _secureStorage = FlutterSecureStorage();
  static const _encryptionKeyName = 'hive_encryption_key';

  /// Initializes Hive and opens all required boxes securely.
  static Future<void> initialize() async {
    // Initialize Hive
    await Hive.initFlutter();

    // Register adapters
    _registerAdapters();

    // Get or generate encryption key
    final encryptionKey = await _getEncryptionKey();

    // Open encrypted boxes containing sensitive data
    await Future.wait([
      Hive.openBox<User>(
        AppConstants.usersBox,
        encryptionCipher: HiveAesCipher(encryptionKey),
      ),
      Hive.openBox<Appointment>(
        AppConstants.appointmentsBox,
        encryptionCipher: HiveAesCipher(encryptionKey),
      ),
      Hive.openBox(
        AppConstants.prescriptionsBox,
        encryptionCipher: HiveAesCipher(encryptionKey),
      ),
      Hive.openBox<SyncQueueItem>(
        AppConstants.syncQueueBox,
        encryptionCipher: HiveAesCipher(encryptionKey),
      ),
    ]);

    // Open unencrypted boxes (public data or preferences)
    await Future.wait([
      Hive.openBox<Doctor>(AppConstants.doctorsBox),
      Hive.openBox(AppConstants.preferencesBox),
      Hive.openBox(AppConstants.imageCacheBox),
    ]);
  }

  static void _registerAdapters() {
    Hive.registerAdapter(DoctorAdapter());
    Hive.registerAdapter(UserAdapter());
    Hive.registerAdapter(AppointmentAdapter());
    Hive.registerAdapter(AppointmentStatusAdapter());
    Hive.registerAdapter(SyncQueueItemAdapter());
  }

  /// Retrieves the existing encryption key or generates a new one.
  static Future<List<int>> _getEncryptionKey() async {
    try {
      String? encodedKey = await _secureStorage.read(key: _encryptionKeyName);
      if (encodedKey == null) {
        final key = Hive.generateSecureKey();
        await _secureStorage.write(
          key: _encryptionKeyName,
          value: base64UrlEncode(key),
        );
        return key;
      }
      return base64Url.decode(encodedKey);
    } catch (e) {
      debugPrint('Error accessing secure storage: $e');
      // Fallback to generating a non-persisted key for this session if secure storage completely fails
      // (This should only happen on completely broken keystore implementations)
      return Hive.generateSecureKey();
    }
  }

  /// Clears all local data (used on sign out or wipe).
  static Future<void> clearAllData() async {
    await Future.wait([
      Hive.box<User>(AppConstants.usersBox).clear(),
      Hive.box<Appointment>(AppConstants.appointmentsBox).clear(),
      Hive.box(AppConstants.prescriptionsBox).clear(),
      Hive.box<SyncQueueItem>(AppConstants.syncQueueBox).clear(),
      // Preferences box usually contains the current_user_uid, which is cleared by AuthRepository
    ]);
  }
}
