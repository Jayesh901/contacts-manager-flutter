import '../../core/network/network_info.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/sync_queue_item.dart';
import '../../domain/entities/sync_status.dart';
import '../../domain/repositories/contacts_repository.dart';
import '../datasources/contacts_local_datasource.dart';
import '../datasources/contacts_remote_datasource.dart';
import '../models/contact_model.dart';
import '../sync/sync_manager.dart';

class ContactsRepositoryImpl implements ContactsRepository {
  final ContactsLocalDataSource localDataSource;
  final ContactsRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;
  final SyncManager syncManager;

  ContactsRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.networkInfo,
    required this.syncManager,
  });

  @override
  Stream<bool> get isSyncingStream => syncManager.isSyncingStream;

  @override
  Future<List<Contact>> getContacts({
    int limit = 20,
    int skip = 0,
    bool forceRefresh = false,
  }) async {
    final localContacts = await localDataSource.getContacts(limit: limit, skip: skip);

    final isConnected = await networkInfo.isConnected;
    if (isConnected && (localContacts.isEmpty || forceRefresh)) {
      try {
        final remoteContacts = await remoteDataSource.fetchUsers(limit: limit, skip: skip);
        if (remoteContacts.isNotEmpty) {
          await localDataSource.saveContacts(remoteContacts);
          return await localDataSource.getContacts(limit: limit, skip: skip);
        }
      } catch (_) {
        // Fall back gracefully to local database if network fetch fails
      }
    }

    return localContacts;
  }

  @override
  Future<List<Contact>> searchContacts(String query) async {
    if (query.trim().isEmpty) {
      return getContacts(limit: 50, skip: 0);
    }

    final isConnected = await networkInfo.isConnected;
    if (isConnected) {
      try {
        final remoteResults = await remoteDataSource.searchUsers(query);
        if (remoteResults.isNotEmpty) {
          await localDataSource.saveContacts(remoteResults);
        }
      } catch (_) {
        // Fall back to local search if remote fails
      }
    }

    // Always search against local database (works both offline and online)
    return await localDataSource.searchContacts(query);
  }

  @override
  Future<Contact?> getContactById(int id) async {
    final localContact = await localDataSource.getContactById(id);
    if (localContact != null) return localContact;

    final isConnected = await networkInfo.isConnected;
    if (isConnected) {
      try {
        final remoteContact = await remoteDataSource.fetchUserById(id);
        await localDataSource.saveContact(remoteContact);
        return remoteContact;
      } catch (_) {}
    }
    return null;
  }

  @override
  Future<Contact> createContact(Contact contact) async {
    final isConnected = await networkInfo.isConnected;

    final contactModel = ContactModel.fromEntity(
      contact.copyWith(
        syncStatus: isConnected ? SyncStatus.synced : SyncStatus.pending,
        isLocalOnly: true,
      ),
    );

    // Save locally immediately (Optimistic Update)
    await localDataSource.saveContact(contactModel);

    // Handle sync queue / mutation
    await syncManager.handleOfflineMutation(
      contactId: contactModel.id,
      operation: SyncOperation.create,
      contact: contactModel,
    );

    if (isConnected) {
      syncManager.syncPendingMutations();
    }

    return contactModel;
  }

  @override
  Future<Contact> updateContact(Contact contact) async {
    final isConnected = await networkInfo.isConnected;

    final updatedModel = ContactModel.fromEntity(
      contact.copyWith(
        syncStatus: isConnected ? SyncStatus.synced : SyncStatus.pending,
      ),
    );

    // Save locally immediately
    await localDataSource.saveContact(updatedModel);

    // Handle sync queue / mutation
    await syncManager.handleOfflineMutation(
      contactId: updatedModel.id,
      operation: SyncOperation.update,
      contact: updatedModel,
    );

    if (isConnected) {
      syncManager.syncPendingMutations();
    }

    return updatedModel;
  }

  @override
  Future<void> deleteContact(int id) async {
    final localContact = await localDataSource.getContactById(id);
    if (localContact == null) return;

    final isConnected = await networkInfo.isConnected;

    // Remove locally immediately (Optimistic Deletion)
    await localDataSource.deleteContact(id);

    // Handle sync queue / conflict resolution
    await syncManager.handleOfflineMutation(
      contactId: id,
      operation: SyncOperation.delete,
      contact: localContact,
    );

    if (isConnected) {
      syncManager.syncPendingMutations();
    }
  }

  @override
  Future<void> syncPendingMutations() async {
    await syncManager.syncPendingMutations();
  }
}
