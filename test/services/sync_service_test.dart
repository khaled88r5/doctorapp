import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:doctorapp/core/app_constants.dart';
import 'package:doctorapp/models/sync_queue_item.dart';
import 'package:doctorapp/services/sync_service.dart';
import 'package:doctorapp/services/connectivity_service.dart';
import 'package:doctorapp/services/image_storage_service.dart';
import 'package:doctorapp/services/firestore_service.dart';

import 'sync_service_test.mocks.dart';

@GenerateMocks([ConnectivityService, ImageStorageService, FirestoreService])
void main() {
  late SyncService syncService;
  late MockConnectivityService mockConnectivityService;
  late MockImageStorageService mockImageStorageService;
  late MockFirestoreService mockFirestoreService;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(10)) {
      Hive.registerAdapter(SyncQueueItemAdapter());
    }
    await Hive.openBox<SyncQueueItem>(AppConstants.syncQueueBox);

    mockConnectivityService = MockConnectivityService();
    mockImageStorageService = MockImageStorageService();
    mockFirestoreService = MockFirestoreService();

    when(mockConnectivityService.onConnectivityChanged)
        .thenAnswer((_) => const Stream.empty());
    when(mockConnectivityService.isOnline).thenReturn(false);

    syncService = SyncService(
      connectivityService: mockConnectivityService,
      imageStorageService: mockImageStorageService,
      firestoreService: mockFirestoreService,
    );
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('queueDataSync adds item to queue and updates pending count', () async {
    await syncService.queueDataSync(
      operationType: 'profile_update',
      entityId: 'user_123',
      data: {'name': 'Test User'},
    );

    expect(syncService.pendingCount, 1);
    final box = Hive.box<SyncQueueItem>(AppConstants.syncQueueBox);
    expect(box.values.length, 1);
    expect(box.values.first.entityId, 'user_123');
    expect(box.values.first.operationType, 'profile_update');
    expect(box.values.first.status, 'pending');
  });

  test('processQueue skips processing if offline', () async {
    await syncService.queueDataSync(
      operationType: 'profile_update',
      entityId: 'user_123',
      data: {'name': 'Test User'},
    );

    // Online check returns false by default in setUp
    await syncService.processQueue();

    expect(syncService.pendingCount, 1);
    verifyNever(mockFirestoreService.updateFields(
      collection: anyNamed('collection'),
      docId: anyNamed('docId'),
      fields: anyNamed('fields'),
    ));
  });

  test('processQueue processes pending items when online', () async {
    when(mockConnectivityService.isOnline).thenReturn(true);
    when(mockFirestoreService.updateFields(
      collection: anyNamed('collection'),
      docId: anyNamed('docId'),
      fields: anyNamed('fields'),
    )).thenAnswer((_) async {});

    await syncService.queueDataSync(
      operationType: 'profile_update',
      entityId: 'user_123',
      data: {'name': 'Test User'},
    );

    // Automatically processes since isOnline is true in queueDataSync
    // Just to be sure, await for processing
    await Future.delayed(const Duration(milliseconds: 100));

    expect(syncService.pendingCount, 0);
    verify(mockFirestoreService.updateFields(
      collection: 'users',
      docId: 'user_123',
      fields: {'name': 'Test User'},
    )).called(1);
  });
}
