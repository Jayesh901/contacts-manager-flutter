import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:contant_management/core/network/network_info.dart';
import 'package:contant_management/data/datasources/contacts_local_datasource.dart';
import 'package:contant_management/data/datasources/contacts_remote_datasource.dart';
import 'package:contant_management/data/models/contact_model.dart';
import 'package:contant_management/data/sync/sync_manager.dart';
import 'package:contant_management/domain/entities/sync_queue_item.dart';
import 'package:contant_management/domain/entities/sync_status.dart';

class MockContactsLocalDataSource extends Mock implements ContactsLocalDataSource {}
class MockContactsRemoteDataSource extends Mock implements ContactsRemoteDataSource {}
class MockNetworkInfo extends Mock implements NetworkInfo {}
class FakeContactModel extends Fake implements ContactModel {}
class FakeSyncQueueItem extends Fake implements SyncQueueItem {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeContactModel());
    registerFallbackValue(FakeSyncQueueItem());
    registerFallbackValue(SyncOperation.create);
  });

  late SyncManager syncManager;
  late MockContactsLocalDataSource mockLocalDataSource;
  late MockContactsRemoteDataSource mockRemoteDataSource;
  late MockNetworkInfo mockNetworkInfo;

  const tContactModel = ContactModel(
    id: 1,
    firstName: 'John',
    lastName: 'Doe',
    email: 'john@example.com',
    phone: '+1234567890',
    syncStatus: SyncStatus.pending,
  );

  setUp(() {
    mockLocalDataSource = MockContactsLocalDataSource();
    mockRemoteDataSource = MockContactsRemoteDataSource();
    mockNetworkInfo = MockNetworkInfo();

    when(() => mockNetworkInfo.onConnectivityChanged).thenAnswer((_) => const Stream.empty());

    syncManager = SyncManager(
      localDataSource: mockLocalDataSource,
      remoteDataSource: mockRemoteDataSource,
      networkInfo: mockNetworkInfo,
    );
  });

  tearDown(() {
    syncManager.dispose();
  });

  group('SyncManager Conflict Resolution Tests', () {
    test('handleOfflineMutation (Delete): cancels pending offline create queue items', () async {
      const contactId = 101;
      final existingQueueItem = SyncQueueItem(
        id: 1,
        contactId: contactId,
        operation: SyncOperation.create,
        payloadJson: jsonEncode(tContactModel.toJson()),
        createdAt: DateTime.now(),
      );

      when(() => mockLocalDataSource.getPendingSyncItemForContact(contactId))
          .thenAnswer((_) async => existingQueueItem);
      when(() => mockLocalDataSource.deleteSyncItemsForContact(contactId))
          .thenAnswer((_) async => {});

      await syncManager.handleOfflineMutation(
        contactId: contactId,
        operation: SyncOperation.delete,
        contact: tContactModel,
      );

      verify(() => mockLocalDataSource.deleteSyncItemsForContact(contactId)).called(1);
      verifyNever(() => mockLocalDataSource.enqueueSyncItem(any()));
    });

    test('handleOfflineMutation (Update): coalesces Create + Update payloads for unsynced contact', () async {
      const contactId = 101;
      final existingQueueItem = SyncQueueItem(
        id: 1,
        contactId: contactId,
        operation: SyncOperation.create,
        payloadJson: jsonEncode(tContactModel.toJson()),
        createdAt: DateTime.now(),
      );

      when(() => mockLocalDataSource.getPendingSyncItemForContact(contactId))
          .thenAnswer((_) async => existingQueueItem);
      when(() => mockLocalDataSource.updateSyncItem(any()))
          .thenAnswer((_) async => {});

      const updatedContact = ContactModel(
        id: contactId,
        firstName: 'John',
        lastName: 'Updated',
        email: 'john.updated@example.com',
        phone: '+1234567890',
      );

      await syncManager.handleOfflineMutation(
        contactId: contactId,
        operation: SyncOperation.update,
        contact: updatedContact,
      );

      verify(() => mockLocalDataSource.updateSyncItem(any(
            that: isA<SyncQueueItem>().having(
              (i) => i.payloadJson,
              'payloadJson',
              contains('Updated'),
            ),
          ))).called(1);
    });
  });

  group('SyncManager Queue Processing Tests', () {
    test('syncPendingMutations processes queue and calls remoteDataSource when connected', () async {
      final queueItem = SyncQueueItem(
        id: 1,
        contactId: 1,
        operation: SyncOperation.create,
        payloadJson: jsonEncode(tContactModel.toJson()),
        createdAt: DateTime.now(),
      );

      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockLocalDataSource.getPendingSyncItems()).thenAnswer((_) async => [queueItem]);
      when(() => mockRemoteDataSource.createUser(any())).thenAnswer((_) async => tContactModel);
      when(() => mockLocalDataSource.saveContact(any())).thenAnswer((_) async => {});
      when(() => mockLocalDataSource.removeSyncItem(1)).thenAnswer((_) async => {});

      await syncManager.syncPendingMutations();

      verify(() => mockRemoteDataSource.createUser(any())).called(1);
      verify(() => mockLocalDataSource.removeSyncItem(1)).called(1);
    });
  });
}
