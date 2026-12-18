import '../../core/network/dio_client.dart';
import '../models/contact_model.dart';

abstract class ContactsRemoteDataSource {
  Future<List<ContactModel>> fetchUsers({int limit = 20, int skip = 0});
  Future<List<ContactModel>> searchUsers(String query);
  Future<ContactModel> fetchUserById(int id);
  Future<ContactModel> createUser(ContactModel contact);
  Future<ContactModel> updateUser(ContactModel contact);
  Future<void> deleteUser(int id);
}

class ContactsRemoteDataSourceImpl implements ContactsRemoteDataSource {
  final DioClient dioClient;

  ContactsRemoteDataSourceImpl({required this.dioClient});

  @override
  Future<List<ContactModel>> fetchUsers({int limit = 20, int skip = 0}) async {
    final response = await dioClient.get(
      '/users',
      queryParameters: {
        'limit': limit,
        'skip': skip,
      },
    );

    if (response.data != null && response.data['users'] != null) {
      final List usersList = response.data['users'];
      return usersList.map((json) => ContactModel.fromJson(json)).toList();
    }
    return [];
  }

  @override
  Future<List<ContactModel>> searchUsers(String query) async {
    final response = await dioClient.get(
      '/users/search',
      queryParameters: {'q': query},
    );

    if (response.data != null && response.data['users'] != null) {
      final List usersList = response.data['users'];
      return usersList.map((json) => ContactModel.fromJson(json)).toList();
    }
    return [];
  }

  @override
  Future<ContactModel> fetchUserById(int id) async {
    final response = await dioClient.get('/users/$id');
    return ContactModel.fromJson(response.data);
  }

  @override
  Future<ContactModel> createUser(ContactModel contact) async {
    final response = await dioClient.post(
      '/users/add',
      data: contact.toJson(),
    );
    return ContactModel.fromJson(response.data);
  }

  @override
  Future<ContactModel> updateUser(ContactModel contact) async {
    final response = await dioClient.put(
      '/users/${contact.id}',
      data: contact.toJson(),
    );
    return ContactModel.fromJson(response.data);
  }

  @override
  Future<void> deleteUser(int id) async {
    await dioClient.delete('/users/$id');
  }
}
