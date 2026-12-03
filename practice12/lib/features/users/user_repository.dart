import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

class UsersResult {
  const UsersResult({
    required this.items,
    required this.fromCache,
  });

  final List<User> items;
  final bool fromCache;
}

class UserRepository {
  const UserRepository(
      this._api, {
        this._cache = const UsersCache(),
      });

  final ApiClient _api;
  final UsersCache _cache;

  Future<UsersResult> getAll() async {
    try {
      final raw = await _api.get('/users') as List<dynamic>;
      final fresh = [
        for (final item in raw)
          User.fromJson(item as Map<String, dynamic>),
      ];
      await _cache.save(fresh);
      return UsersResult(items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return UsersResult(items: saved, fromCache: true);
    }
  }
}