import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';

class UserRepository {
  UserRepository(this._api);

  final ApiClient _api;

  Future<List<User>> getAll() async {
    try {
      final data = await _api.get('/users') as List<dynamic>;
      return [
        for (final json in data)
          User.fromJson(json as Map<String, dynamic>)
      ];
    } on ApiException {
      rethrow;
    } catch (e) {
      throw BadResponseException('getAll: $e');
    }
  }

  Future<User> getById(int id) async {
    try {
      final data = await _api.get('/users/$id') as Map<String, dynamic>;
      return User.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw BadResponseException('getById($id): $e');
    }
  }

  Future<User> create(User draft) async {
    try {
      final data = await _api.post('/users', draft.toJson()) as Map<String, dynamic>;
      return User.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw BadResponseException('create: $e');
    }
  }
}
