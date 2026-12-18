import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:contant_management/core/network/network_info.dart';
import 'package:contant_management/data/datasources/contacts_local_datasource.dart';
import 'package:contant_management/data/datasources/contacts_remote_datasource.dart';
import 'package:contant_management/data/models/contact_model.dart';
import 'package:contant_management/data/repositories/contacts_repository_impl.dart';
import 'package:contant_management/data/sync/sync_manager.dart';
import 'package:contant_management/domain/entities/contact.dart';
import 'package:contant_management/domain/entities/sync_status.dart';

import 'package:contant_management/domain/entities/sync_queue_item.dart';

class MockContactsLocalDataSource extends Mock implements ContactsLocalDataSource {}
class MockContactsRemoteDataSource extends Mock implements ContactsRemoteDataSource {}
class MockNetworkInfo extends Mock implements NetworkInfo {}
class MockSyncManager extends Mock implements SyncManager {}
class FakeContactModel extends Fake implements ContactModel {}
class FakeContact extends Fake implements Contact {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeContactModel());
    registerFallbackValue(FakeContact());
    registerFallbackValue(SyncOperation.create);
  });

  late ContactsRepositoryImpl repository;
  late MockContactsLocalDataSource mockLocalDataSource;
  late MockContactsRemoteDataSource mockRemoteDataSource;
  late MockNetworkInfo mockNetworkInfo;
  late MockSyncManager mockSyncManager;

  const tContactModel = ContactModel(
    id: 1,
    firstName: 'John',
    lastName: 'Doe',
    email: 'john.doe@example.com',
    phone: '+1234567890',
    syncStatus: SyncStatus.synced,
  );

  setUp(() {
    mockLocalDataSource = MockContactsLocalDataSource();
    mockRemoteDataSource = MockContactsRemoteDataSource();
    mockNetworkInfo = MockNetworkInfo();
    mockSyncManager = MockSyncManager();

    repository = ContactsRepositoryImpl(
      localDataSource: mockLocalDataSource,
      remoteDataSource: mockRemoteDataSource,
      networkInfo: mockNetworkInfo,
      syncManager: mockSyncManager,
    );
  });

  group('ContactsRepository Tests', () {
    test('should return local contacts when offline', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      when(() => mockLocalDataSource.getContacts(limit: 20, skip: 0))
          .thenAnswer((_) async => [tContactModel]);

      final result = await repository.getContacts(limit: 20, skip: 0);

      expect(result, equals([tContactModel]));
      verify(() => mockLocalDataSource.getContacts(limit: 20, skip: 0)).called(1);
      verifyZeroInteractions(mockRemoteDataSource);
    });

    test('should save contact locally and trigger offline sync when created', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      when(() => mockLocalDataSource.saveContact(any())).thenAnswer((_) async => {});
      when(() => mockSyncManager.handleOfflineMutation(
            contactId: any(named: 'contactId'),
            operation: any(named: 'operation'),
            contact: any(named: 'contact'),
          )).thenAnswer((_) async => {});

      const newContact = Contact(
        id: 101,
        firstName: 'Alice',
        lastName: 'Smith',
        email: 'alice@example.com',
        phone: '+9876543210',
      );

      final result = await repository.createContact(newContact);

      expect(result.firstName, equals('Alice'));
      verify(() => mockLocalDataSource.saveContact(any())).called(1);
      verify(() => mockSyncManager.handleOfflineMutation(
            contactId: 101,
            operation: any(named: 'operation'),
            contact: any(named: 'contact'),
          )).called(1);
    });
  });
}
