import 'package:hive/hive.dart';

part 'sync_queue_item.g.dart';

/// Represents a pending synchronization operation queued for upload.
@HiveType(typeId: 10)
class SyncQueueItem extends HiveObject {
  @HiveField(0)
  final String id;

  /// The type of operation: 'image_upload', 'profile_update', 'appointment_create', etc.
  @HiveField(1)
  final String operationType;

  /// The entity ID this operation relates to (e.g., prescription ID, user UID).
  @HiveField(2)
  final String entityId;

  /// JSON-encoded data payload for the operation.
  @HiveField(3)
  final String data;

  /// Current status: 'pending', 'uploading', 'synced', 'failed'.
  @HiveField(4)
  String status;

  /// Number of retry attempts so far.
  @HiveField(5)
  int retryCount;

  /// When the item was first created/queued.
  @HiveField(6)
  final DateTime createdAt;

  /// Optional local file path (for image uploads).
  @HiveField(7)
  final String? localFilePath;

  /// Optional target storage path (for image uploads).
  @HiveField(8)
  final String? storagePath;

  SyncQueueItem({
    required this.id,
    required this.operationType,
    required this.entityId,
    required this.data,
    this.status = 'pending',
    this.retryCount = 0,
    DateTime? createdAt,
    this.localFilePath,
    this.storagePath,
  }) : createdAt = createdAt ?? DateTime.now();
}
