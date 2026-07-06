/// Represents the synchronization status of a local operation.
enum SyncStatus {
  /// The operation is queued and waiting to be synced.
  pendingSync,

  /// The operation is currently being uploaded/synced.
  uploading,

  /// The operation has been successfully synced.
  synced,

  /// The operation failed to sync after retries.
  failed,
}
