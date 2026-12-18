import 'dart:async';
import 'dart:convert';
import 'dart:math';
import '../../core/network/network_info.dart';
import '../../domain/entities/sync_queue_item.dart';
import '../../domain/entities/sync_status.dart';
import '../datasources/contacts_local_datasource.dart';
import '../datasources/contacts_remote_datasource.dart';
import '../models/contact_model.dart';

class SyncManager {
  final ContactsLocalDataSource localDataSource;
  final ContactsRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  final _syncStatusController = StreamController<bool>.broadcast();
  Stream<bool> get isSyncingStream => _syncStatusController.stream;

  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;

  StreamSubscription<bool>? _networkSubscription;

  SyncManager({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.networkInfo,
  }) {
    // Automatically trigger sync when connectivity is restored
    _networkSubscription = networkInfo.onConnectivityChanged.listen((isConnected) {
      if (isConnected) {
        syncPendingMutations();
      }
    });
  }

  void dispose() {
    _networkSubscription?.cancel();
    _syncStatusController.close();
  }

  Future<void> syncPendingMutations() async {
    if (_isSyncing) return;

    final isConnected = await networkInfo.isConnected;
    if (!isConnected) return;

    _isSyncing = true;
    _syncStatusController.add(true);

    try {
      final pendingItems = await localDataSource.getPendingSyncItems();
      for (final item in pendingItems) {
        if (!await networkInfo.isConnected) break;

        // Exponential backoff check
        if (item.retryCount > 0) {
          final backoffSeconds = pow(2, min(item.retryCount, 6)).toInt();
          final nextAllowedTime = item.createdAt.add(Duration(seconds: backoffSeconds));
          if (DateTime.now().isBefore(nextAllowedTime)) {
            continue; // Skip until backoff window passes
          }
        }

        try {
          await _processSyncItem(item);
          // On success, remove from queue
          await localDataSource.removeSyncItem(item.id!);
        } catch (e) {
          // On failure, increment retry count and mark failed status
          final updatedItem = item.copyWith(
            retryCount: item.retryCount + 1,
            lastError: e.toString(),
          );
          await localDataSource.updateSyncItem(updatedItem);

          // Update contact sync status to failed
          final contact = await localDataSource.getContactById(item.contactId);
          if (contact != null) {
            await localDataSource.saveContact(
              ContactModel.fromEntity(
                contact.copyWith(syncStatus: SyncStatus.failed),
              ),
            );
          }
        }
      }
    } finally {
      _isSyncing = false;
      _syncStatusController.add(false);
    }
  }

  Future<void> _processSyncItem(SyncQueueItem item) async {
    final payloadMap = jsonDecode(item.payloadJson) as Map<String, dynamic>;
    final contactModel = ContactModel.fromJson(payloadMap);

    switch (item.operation) {
      case SyncOperation.create:
        final createdRemote = await remoteDataSource.createUser(contactModel);
        // Preserve local custom fields (company, address) if mock API response stripped them
        final mergedModel = createdRemote.copyWith(
          id: item.contactId, // Keep local ID consistent
          company: (createdRemote.company != null && createdRemote.company!.isNotEmpty)
              ? createdRemote.company
              : contactModel.company,
          address: (createdRemote.address != null && createdRemote.address!.isNotEmpty)
              ? createdRemote.address
              : contactModel.address,
          syncStatus: SyncStatus.synced,
          isLocalOnly: false,
        );
        await localDataSource.saveContact(ContactModel.fromEntity(mergedModel));
        break;

      case SyncOperation.update:
        final updatedRemote = await remoteDataSource.updateUser(contactModel);
        final mergedModel = updatedRemote.copyWith(
          id: item.contactId,
          company: (updatedRemote.company != null && updatedRemote.company!.isNotEmpty)
              ? updatedRemote.company
              : contactModel.company,
          address: (updatedRemote.address != null && updatedRemote.address!.isNotEmpty)
              ? updatedRemote.address
              : contactModel.address,
          syncStatus: SyncStatus.synced,
          isLocalOnly: false,
        );
        await localDataSource.saveContact(ContactModel.fromEntity(mergedModel));
        break;

      case SyncOperation.delete:
        await remoteDataSource.deleteUser(item.contactId);
        // Ensure deleted from local DB
        await localDataSource.deleteContact(item.contactId);
        break;
    }
  }

  /// Conflict Resolution Helper:
  /// Handles offline create, edit, and delete ordering conflicts.
  Future<void> handleOfflineMutation({
    required int contactId,
    required SyncOperation operation,
    required ContactModel contact,
  }) async {
    final existingQueueItem = await localDataSource.getPendingSyncItemForContact(contactId);

    if (operation == SyncOperation.delete) {
      // Conflict Case 1: If contact was created offline and is still pending,
      // cancel the pending create/update queue items completely!
      if (existingQueueItem != null) {
        await localDataSource.deleteSyncItemsForContact(contactId);
      } else {
        // Enqueue delete operation for remote sync
        await localDataSource.enqueueSyncItem(
          SyncQueueItem(
            contactId: contactId,
            operation: SyncOperation.delete,
            payloadJson: jsonEncode(contact.toJson()),
            createdAt: DateTime.now(),
          ),
        );
      }
      return;
    }

    if (operation == SyncOperation.update && existingQueueItem != null) {
      // Conflict Case 2: Contact was created offline and updated offline before sync.
      // Coalesce Create + Edit into a single Create queue item with updated payload!
      if (existingQueueItem.operation == SyncOperation.create) {
        final updatedQueueItem = existingQueueItem.copyWith(
          payloadJson: jsonEncode(contact.toJson()),
          createdAt: DateTime.now(),
        );
        await localDataSource.updateSyncItem(updatedQueueItem);
        return;
      }
    }

    // Default: Enqueue mutation normally
    await localDataSource.enqueueSyncItem(
      SyncQueueItem(
        contactId: contactId,
        operation: operation,
        payloadJson: jsonEncode(contact.toJson()),
        createdAt: DateTime.now(),
      ),
    );
  }
}
