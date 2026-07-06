import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../core/app_constants.dart';

/// Manages local caching of downloaded images for offline access.
///
/// Maps Firebase Storage download URLs to local file paths so images
/// can be displayed without network access.
class ImageCacheService {
  /// Get the base cache directory for images.
  Future<Directory> get _cacheDir async {
    final appDir = await getApplicationDocumentsDirectory();
    final cacheDir = Directory(p.join(appDir.path, 'image_cache'));
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    return cacheDir;
  }

  /// Get the Hive box that maps URLs to local file paths.
  Box get _cacheBox => Hive.box(AppConstants.imageCacheBox);

  /// Download an image from [url] and cache it locally.
  ///
  /// Returns the local file path. If the image is already cached, returns
  /// the existing path without re-downloading.
  Future<String?> cacheImage(String url) async {
    try {
      // Check if already cached
      final existingPath = getLocalPath(url);
      if (existingPath != null && File(existingPath).existsSync()) {
        return existingPath;
      }

      // Download using dart:io HttpClient
      final httpClient = HttpClient();
      final request = await httpClient.getUrl(Uri.parse(url));
      final response = await request.close();

      if (response.statusCode != 200) {
        debugPrint('Failed to download image: ${response.statusCode}');
        httpClient.close();
        return null;
      }

      final bytes = await consolidateHttpClientResponseBytes(response);
      httpClient.close();

      // Generate local filename from URL hash
      final fileName = '${url.hashCode.abs()}.img';
      final dir = await _cacheDir;
      final file = File(p.join(dir.path, fileName));

      // Write to disk
      await file.writeAsBytes(bytes);

      // Store mapping
      await _cacheBox.put(url, file.path);

      return file.path;
    } catch (e) {
      debugPrint('Error caching image: $e');
      return null;
    }
  }

  /// Get the local cached file path for a given [url], or null if not cached.
  String? getLocalPath(String url) {
    return _cacheBox.get(url) as String?;
  }

  /// Check if an image URL has a valid local cache entry.
  bool isCached(String url) {
    final path = getLocalPath(url);
    if (path == null) return false;
    return File(path).existsSync();
  }

  /// Cache a local file and associate it with a URL (used after upload).
  Future<void> cacheLocalFile(String url, String localPath) async {
    await _cacheBox.put(url, localPath);
  }

  /// Remove a cached image by URL.
  Future<void> removeCachedImage(String url) async {
    final path = getLocalPath(url);
    if (path != null) {
      try {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (e) {
        debugPrint('Error deleting cached image file: $e');
      }
      await _cacheBox.delete(url);
    }
  }

  /// Clear all cached images (e.g., on full sign-out cleanup).
  Future<void> clearAll() async {
    try {
      final dir = await _cacheDir;
      if (await dir.exists()) {
        await dir.delete(recursive: true);
        await dir.create(recursive: true);
      }
      await _cacheBox.clear();
    } catch (e) {
      debugPrint('Error clearing image cache: $e');
    }
  }
}
