import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/user.dart';

class UserService {
  const UserService(this._client);

  final DioClient _client;

  Future<List<User>> getUsers({int? limit}) async {
    final data = await _client.get<List<dynamic>>(
      ApiConstants.users,
      query: {'limit': ?limit},
    );
    return data.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<User> getUser(int id) async =>
      User.fromJson(await _client.get(ApiConstants.user(id)));

  Future<Map<String, dynamic>> addUser(User user) =>
      _client.post(ApiConstants.users, user.toJson()..remove('id'));

  Future<Map<String, dynamic>> updateUser(User user) =>
      _client.put(ApiConstants.user(user.id), user.toJson());

  Future<Map<String, dynamic>> patchUser(int id, Map<String, dynamic> fields) =>
      _client.patch(ApiConstants.user(id), fields);

  Future<Map<String, dynamic>> deleteUser(int id) =>
      _client.delete(ApiConstants.user(id));
}
