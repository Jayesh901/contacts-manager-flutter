import '../entities/contact.dart';

abstract class ContactsRepository {
  Future<List<Contact>> getContacts({
    int limit = 20,
    int skip = 0,
    bool forceRefresh = false,
  });

  Future<List<Contact>> searchContacts(String query);

  Future<Contact?> getContactById(int id);

  Future<Contact> createContact(Contact contact);

  Future<Contact> updateContact(Contact contact);

  Future<void> deleteContact(int id);

  Future<void> syncPendingMutations();

  Stream<bool> get isSyncingStream;
}
