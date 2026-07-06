import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'image_cache_service.dart';

/// Handles image uploads to Firebase Storage, downloads, and local caching.
///
/// Supports:
/// - Uploading local images to Firebase Storage
/// - Getting download URLs after upload
/// - Caching downloaded images for offline access
/// - Storing captured images locally before upload
class ImageStorageService {
  final FirebaseStorage _storage;
  final ImageCacheService _cacheService;
  final _uuid = const Uuid();

  ImageStorageService({
    FirebaseStorage? storage,
    required ImageCacheService cacheService,
  })  : _storage = storage ?? FirebaseStorage.instance,
        _cacheService = cacheService;

  /// Upload a local image file to Firebase Storage.
  ///
  /// [localPath] — path to the local file.
  /// [storagePath] — desired path in Firebase Storage (e.g., 'prescriptions/user123/img.jpg').
  ///
  /// Returns the download URL on success, or null on failure.
  Future<String?> uploadImage({
    required String localPath,
    required String storagePath,
  }) async {
    try {
      final file = File(localPath);
      if (!await file.exists()) {
        debugPrint('Image file not found: $localPath');
        return null;
      }

      final ref = _storage.ref().child(storagePath);

      // Upload with metadata
      final metadata = SettableMetadata(
        contentType: _getContentType(localPath),
      );

      final uploadTask = ref.putFile(file, metadata);

      // Wait for upload to complete
      final snapshot = await uploadTask;

      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();

      // Cache the local path against the download URL
      await _cacheService.cacheLocalFile(downloadUrl, localPath);

      debugPrint('Image uploaded successfully: $storagePath');
      return downloadUrl;
    } on FirebaseException catch (e) {
      debugPrint('Firebase Storage upload error: ${e.code} - ${e.message}');
      return null;
    } catch (e) {
      debugPrint('Error uploading image: $e');
      return null;
    }
  }

  /// Save a captured image locally for later upload (when offline).
  ///
  /// Returns the local file path where the image was stored.
  Future<String?> saveImageLocally({
    required List<int> imageBytes,
    required String fileName,
  }) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final pendingDir = Directory(p.join(appDir.path, 'pending_uploads'));
      if (!await pendingDir.exists()) {
        await pendingDir.create(recursive: true);
      }

      // Generate unique filename to avoid collisions
      final uniqueName = '${_uuid.v4()}_$fileName';
      final file = File(p.join(pendingDir.path, uniqueName));
      await file.writeAsBytes(imageBytes);

      return file.path;
    } catch (e) {
      debugPrint('Error saving image locally: $e');
      return null;
    }
  }

  /// Download an image and cache it locally for offline access.
  ///
  /// Returns the local file path on success.
  Future<String?> downloadAndCache(String downloadUrl) async {
    return await _cacheService.cacheImage(downloadUrl);
  }

  /// Get the local cached path for a download URL, or null if not cached.
  String? getCachedPath(String downloadUrl) {
    return _cacheService.getLocalPath(downloadUrl);
  }

  /// Check if an image is available offline (cached locally).
  bool isAvailableOffline(String downloadUrl) {
    return _cacheService.isCached(downloadUrl);
  }

  /// Generate a Firebase Storage path for user-specific images.
  String generateStoragePath({
    required String userUid,
    required String category,
    required String fileName,
  }) {
    final uniqueName = '${_uuid.v4()}_$fileName';
    return '$category/$userUid/$uniqueName';
  }

  /// Determine content type from file extension.
  String _getContentType(String filePath) {
    final ext = p.extension(filePath).toLowerCase();
    switch (ext) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.gif':
        return 'image/gif';
      case '.webp':
        return 'image/webp';
      default:
        return 'application/octet-stream';
    }
  }
}
