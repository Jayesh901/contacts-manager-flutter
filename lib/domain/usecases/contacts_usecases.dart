import '../entities/contact.dart';
import '../repositories/contacts_repository.dart';

class GetContactsUseCase {
  final ContactsRepository repository;
  GetContactsUseCase(this.repository);

  Future<List<Contact>> call({
    int limit = 20,
    int skip = 0,
    bool forceRefresh = false,
  }) {
    return repository.getContacts(
      limit: limit,
      skip: skip,
      forceRefresh: forceRefresh,
    );
  }
}

class SearchContactsUseCase {
  final ContactsRepository repository;
  SearchContactsUseCase(this.repository);

  Future<List<Contact>> call(String query) {
    return repository.searchContacts(query);
  }
}

class CreateContactUseCase {
  final ContactsRepository repository;
  CreateContactUseCase(this.repository);

  Future<Contact> call(Contact contact) {
    return repository.createContact(contact);
  }
}

class UpdateContactUseCase {
  final ContactsRepository repository;
  UpdateContactUseCase(this.repository);

  Future<Contact> call(Contact contact) {
    return repository.updateContact(contact);
  }
}

class DeleteContactUseCase {
  final ContactsRepository repository;
  DeleteContactUseCase(this.repository);

  Future<void> call(int id) {
    return repository.deleteContact(id);
  }
}

class SyncContactsUseCase {
  final ContactsRepository repository;
  SyncContactsUseCase(this.repository);

  Future<void> call() {
    return repository.syncPendingMutations();
  }
}
