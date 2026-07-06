import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../core/app_constants.dart';
import '../models/sync_queue_item.dart';
import '../models/sync_status.dart';
import 'connectivity_service.dart';
import 'image_storage_service.dart';
import 'firestore_service.dart';

/// Orchestrates offline-first synchronization.
///
/// Maintains a persistent queue of pending operations in Hive.
/// When connectivity is restored, processes the queue in FIFO order
/// with exponential backoff retry on failures.
class SyncService with ChangeNotifier {
  final ConnectivityService _connectivityService;
  final ImageStorageService _imageStorageService;
  final FirestoreService _firestoreService;
  final _uuid = const Uuid();

  StreamSubscription<bool>? _connectivitySubscription;
  bool _isSyncing = false;
  int _pendingCount = 0;

  /// Current sync state for UI display.
  SyncStatus _overallStatus = SyncStatus.synced;
  SyncStatus get overallStatus => _overallStatus;

  int get pendingCount => _pendingCount;
  bool get isSyncing => _isSyncing;
  bool get hasPendingItems => _pendingCount > 0;

  Box<SyncQueueItem> get _syncBox =>
      Hive.box<SyncQueueItem>(AppConstants.syncQueueBox);

  SyncService({
    required ConnectivityService connectivityService,
    required ImageStorageService imageStorageService,
    required FirestoreService firestoreService,
  })  : _connectivityService = connectivityService,
        _imageStorageService = imageStorageService,
        _firestoreService = firestoreService {
    _init();
  }

  void _init() {
    _updatePendingCount();

    // Listen for connectivity changes
    _connectivitySubscription =
        _connectivityService.onConnectivityChanged.listen((isOnline) {
      if (isOnline) {
        debugPrint('SyncService: Device came online — processing queue...');
        processQueue();
      }
    });

    // Process any pending items on startup if online
    if (_connectivityService.isOnline) {
      processQueue();
    }
  }

  /// Add an image upload operation to the sync queue.
  ///
  /// The image stays local until connectivity is available.
  Future<void> queueImageUpload({
    required String entityId,
    required String localFilePath,
    required String storagePath,
    Map<String, dynamic>? metadata,
  }) async {
    // Check for duplicates (same entity + operation type)
    final existingItems = _syncBox.values.where(
      (item) =>
          item.entityId == entityId &&
          item.operationType == 'image_upload' &&
          item.status != 'synced',
    );

    if (existingItems.isNotEmpty) {
      debugPrint(
          'SyncService: Duplicate image upload for $entityId — skipping');
      return;
    }

    final item = SyncQueueItem(
      id: _uuid.v4(),
      operationType: 'image_upload',
      entityId: entityId,
      data: jsonEncode(metadata ?? {}),
      localFilePath: localFilePath,
      storagePath: storagePath,
    );

    await _syncBox.put(item.id, item);
    _updatePendingCount();

    debugPrint('SyncService: Queued image upload for $entityId');

    // Try to process immediately if online
    if (_connectivityService.isOnline) {
      processQueue();
    }
  }

  /// Add a generic data sync operation to the queue.
  Future<void> queueDataSync({
    required String operationType,
    required String entityId,
    required Map<String, dynamic> data,
  }) async {
    // Deduplicate: if same entity + operation is already pending, update it
    final existingItems = _syncBox.values.where(
      (item) =>
          item.entityId == entityId &&
          item.operationType == operationType &&
          item.status != 'synced',
    );

    for (final existing in existingItems) {
      await _syncBox.delete(existing.id);
    }

    final item = SyncQueueItem(
      id: _uuid.v4(),
      operationType: operationType,
      entityId: entityId,
      data: jsonEncode(data),
    );

    await _syncBox.put(item.id, item);
    _updatePendingCount();

    if (_connectivityService.isOnline) {
      processQueue();
    }
  }

  /// Process all pending items in the sync queue.
  Future<void> processQueue() async {
    if (_isSyncing) return; // Prevent concurrent processing
    _isSyncing = true;
    _overallStatus = SyncStatus.uploading;
    notifyListeners();

    try {
      final pendingItems = _syncBox.values
          .where((item) => item.status == 'pending' || item.status == 'failed')
          .toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt)); // FIFO order

      for (final item in pendingItems) {
        if (!_connectivityService.isOnline) {
          debugPrint('SyncService: Lost connectivity — pausing queue');
          break;
        }

        await _processItem(item);
      }

      // Clean up completed items
      await _cleanupSyncedItems();
    } catch (e) {
      debugPrint('SyncService: Error processing queue: $e');
    } finally {
      _isSyncing = false;
      _updatePendingCount();
      _updateOverallStatus();
      notifyListeners();
    }
  }

  /// Process a single sync queue item.
  Future<void> _processItem(SyncQueueItem item) async {
    // Update status to uploading
    item.status = 'uploading';
    await _syncBox.put(item.id, item);
    notifyListeners();

    try {
      switch (item.operationType) {
        case 'image_upload':
          await _processImageUpload(item);
          break;
        case 'profile_update':
          await _processProfileUpdate(item);
          break;
        case 'appointment_create':
          await _processAppointmentCreate(item);
          break;
        default:
          debugPrint(
              'SyncService: Unknown operation type: ${item.operationType}');
          item.status = 'failed';
          await _syncBox.put(item.id, item);
      }
    } catch (e) {
      debugPrint('SyncService: Error processing item ${item.id}: $e');
      item.retryCount++;

      if (item.retryCount >= AppConstants.maxRetryCount) {
        item.status = 'failed';
        debugPrint(
            'SyncService: Item ${item.id} permanently failed after ${item.retryCount} retries');
      } else {
        item.status = 'pending';
        // Exponential backoff delay
        final delay = AppConstants.retryBaseDelay * (1 << item.retryCount);
        debugPrint(
            'SyncService: Will retry item ${item.id} after ${delay.inSeconds}s (attempt ${item.retryCount})');
        await Future.delayed(delay);
      }

      await _syncBox.put(item.id, item);
    }
  }

  /// Process an image upload sync item.
  Future<void> _processImageUpload(SyncQueueItem item) async {
    if (item.localFilePath == null || item.storagePath == null) {
      throw Exception('Missing localFilePath or storagePath for image upload');
    }

    final downloadUrl = await _imageStorageService.uploadImage(
      localPath: item.localFilePath!,
      storagePath: item.storagePath!,
    );

    if (downloadUrl == null) {
      throw Exception('Upload returned null download URL');
    }

    // Update Firestore with the download URL
    final metadata = jsonDecode(item.data) as Map<String, dynamic>;
    if (metadata.containsKey('collection') && metadata.containsKey('docId')) {
      await _firestoreService.updateImageUrl(
        collection: metadata['collection'],
        docId: metadata['docId'],
        field: metadata['field'] ?? 'imageUrl',
        url: downloadUrl,
      );
    }

    item.status = 'synced';
    await _syncBox.put(item.id, item);
    debugPrint('SyncService: Image upload completed for ${item.entityId}');
  }

  /// Process a profile update sync item.
  Future<void> _processProfileUpdate(SyncQueueItem item) async {
    final data = jsonDecode(item.data) as Map<String, dynamic>;
    await _firestoreService.updateFields(
      collection: 'users',
      docId: item.entityId,
      fields: data,
    );
    item.status = 'synced';
    await _syncBox.put(item.id, item);
  }

  /// Process an appointment creation sync item.
  Future<void> _processAppointmentCreate(SyncQueueItem item) async {
    final data = jsonDecode(item.data) as Map<String, dynamic>;
    await _firestoreService.setDocument(
      collection: 'appointments',
      docId: item.entityId,
      data: data,
    );
    item.status = 'synced';
    await _syncBox.put(item.id, item);
  }

  /// Remove successfully synced items from the queue.
  Future<void> _cleanupSyncedItems() async {
    final syncedItems =
        _syncBox.values.where((item) => item.status == 'synced').toList();
    for (final item in syncedItems) {
      await _syncBox.delete(item.id);
    }
  }

  void _updatePendingCount() {
    _pendingCount =
        _syncBox.values.where((item) => item.status != 'synced').length;
  }

  void _updateOverallStatus() {
    final items = _syncBox.values.toList();
    if (items.isEmpty) {
      _overallStatus = SyncStatus.synced;
    } else if (items.any((item) => item.status == 'failed')) {
      _overallStatus = SyncStatus.failed;
    } else if (items.any((item) => item.status == 'uploading')) {
      _overallStatus = SyncStatus.uploading;
    } else if (items.any((item) => item.status == 'pending')) {
      _overallStatus = SyncStatus.pendingSync;
    } else {
      _overallStatus = SyncStatus.synced;
    }
  }

  /// Get the sync status for a specific entity.
  SyncStatus getEntityStatus(String entityId) {
    final items = _syncBox.values.where((item) => item.entityId == entityId);
    if (items.isEmpty) return SyncStatus.synced;

    final statuses = items.map((item) => item.status).toSet();
    if (statuses.contains('failed')) return SyncStatus.failed;
    if (statuses.contains('uploading')) return SyncStatus.uploading;
    if (statuses.contains('pending')) return SyncStatus.pendingSync;
    return SyncStatus.synced;
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
