import 'package:sqflite/sqflite.dart';
import '../models/contact_model.dart';
import '../../domain/entities/sync_queue_item.dart';
import 'database_helper.dart';

abstract class ContactsLocalDataSource {
  Future<List<ContactModel>> getContacts({int limit = 20, int skip = 0});
  Future<List<ContactModel>> searchContacts(String query);
  Future<ContactModel?> getContactById(int id);
  Future<void> saveContact(ContactModel contact);
  Future<void> saveContacts(List<ContactModel> contacts);
  Future<void> deleteContact(int id);

  // Sync queue operations
  Future<int> enqueueSyncItem(SyncQueueItem item);
  Future<List<SyncQueueItem>> getPendingSyncItems();
  Future<void> removeSyncItem(int id);
  Future<void> updateSyncItem(SyncQueueItem item);
  Future<SyncQueueItem?> getPendingSyncItemForContact(int contactId);
  Future<void> deleteSyncItemsForContact(int contactId);
}

class ContactsLocalDataSourceImpl implements ContactsLocalDataSource {
  final DatabaseHelper dbHelper;

  ContactsLocalDataSourceImpl({required this.dbHelper});

  @override
  Future<List<ContactModel>> getContacts({int limit = 20, int skip = 0}) async {
    final db = await dbHelper.database;
    final result = await db.query(
      'contacts',
      orderBy: 'firstName ASC, lastName ASC',
      limit: limit,
      offset: skip,
    );
    return result.map((map) => ContactModel.fromMap(map)).toList();
  }

  @override
  Future<List<ContactModel>> searchContacts(String query) async {
    final db = await dbHelper.database;
    final sanitizedQuery = '%${query.trim()}%';
    final result = await db.query(
      'contacts',
      where: 'firstName LIKE ? OR lastName LIKE ? OR email LIKE ? OR phone LIKE ?',
      whereArgs: [sanitizedQuery, sanitizedQuery, sanitizedQuery, sanitizedQuery],
      orderBy: 'firstName ASC, lastName ASC',
    );
    return result.map((map) => ContactModel.fromMap(map)).toList();
  }

  @override
  Future<ContactModel?> getContactById(int id) async {
    final db = await dbHelper.database;
    final result = await db.query(
      'contacts',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return ContactModel.fromMap(result.first);
    }
    return null;
  }

  @override
  Future<void> saveContact(ContactModel contact) async {
    final db = await dbHelper.database;
    await db.insert(
      'contacts',
      contact.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> saveContacts(List<ContactModel> contacts) async {
    final db = await dbHelper.database;
    final batch = db.batch();
    for (final contact in contacts) {
      batch.insert(
        'contacts',
        contact.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<void> deleteContact(int id) async {
    final db = await dbHelper.database;
    await db.delete(
      'contacts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<int> enqueueSyncItem(SyncQueueItem item) async {
    final db = await dbHelper.database;
    return await db.insert(
      'sync_queue',
      {
        'contactId': item.contactId,
        'operation': item.operation.name,
        'payloadJson': item.payloadJson,
        'createdAt': item.createdAt.toIso8601String(),
        'retryCount': item.retryCount,
        'lastError': item.lastError,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<SyncQueueItem>> getPendingSyncItems() async {
    final db = await dbHelper.database;
    final result = await db.query(
      'sync_queue',
      orderBy: 'createdAt ASC',
    );
    return result.map((map) {
      return SyncQueueItem(
        id: map['id'] as int?,
        contactId: map['contactId'] as int,
        operation: SyncOperation.values.firstWhere((e) => e.name == map['operation']),
        payloadJson: map['payloadJson'] as String,
        createdAt: DateTime.parse(map['createdAt'] as String),
        retryCount: map['retryCount'] as int? ?? 0,
        lastError: map['lastError'] as String?,
      );
    }).toList();
  }

  @override
  Future<SyncQueueItem?> getPendingSyncItemForContact(int contactId) async {
    final db = await dbHelper.database;
    final result = await db.query(
      'sync_queue',
      where: 'contactId = ?',
      whereArgs: [contactId],
      orderBy: 'createdAt DESC',
      limit: 1,
    );
    if (result.isNotEmpty) {
      final map = result.first;
      return SyncQueueItem(
        id: map['id'] as int?,
        contactId: map['contactId'] as int,
        operation: SyncOperation.values.firstWhere((e) => e.name == map['operation']),
        payloadJson: map['payloadJson'] as String,
        createdAt: DateTime.parse(map['createdAt'] as String),
        retryCount: map['retryCount'] as int? ?? 0,
        lastError: map['lastError'] as String?,
      );
    }
    return null;
  }

  @override
  Future<void> removeSyncItem(int id) async {
    final db = await dbHelper.database;
    await db.delete(
      'sync_queue',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> updateSyncItem(SyncQueueItem item) async {
    final db = await dbHelper.database;
    await db.update(
      'sync_queue',
      {
        'retryCount': item.retryCount,
        'lastError': item.lastError,
      },
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  @override
  Future<void> deleteSyncItemsForContact(int contactId) async {
    final db = await dbHelper.database;
    await db.delete(
      'sync_queue',
      where: 'contactId = ?',
      whereArgs: [contactId],
    );
  }
}
