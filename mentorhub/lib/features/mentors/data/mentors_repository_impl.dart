import 'dart:convert';

import '../../../core/api/api_client.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/errors/app_logger.dart';
import '../../../core/storage/file_cache_storage.dart';
import '../domain/mentor.dart';
import '../domain/mentors_repository.dart';

class MentorsRepositoryImpl implements MentorsRepository {
  static const _cacheKey = 'mentors_catalogue';

  final ApiClient _apiClient;
  final FileCacheStorage _cacheStorage;
  final Uri _baseUri;

  MentorsRepositoryImpl({
    required ApiClient apiClient,
    required FileCacheStorage cacheStorage,
    required Uri baseUri,
  })  : _apiClient = apiClient,
        _cacheStorage = cacheStorage,
        _baseUri = baseUri;

  @override
  Future<MentorsPage> fetchMentors({
    required int limit,
    required int skip,
    String query = '',
  }) async {
    final trimmedQuery = query.trim();
    final pathSegments = [
      ..._baseUri.pathSegments.where((s) => s.isNotEmpty),
      'users',
      if (trimmedQuery.isNotEmpty) 'search',
    ];
    final queryParams = <String, String>{
      'limit': limit.toString(),
      'skip': skip.toString(),
      if (trimmedQuery.isNotEmpty) 'q': trimmedQuery,
    };
    final uri = _baseUri.replace(
      pathSegments: pathSegments,
      queryParameters: queryParams,
    );

    try {
      final map = await _apiClient.getJsonMap(uri);
      final rawUsers = map['users'];
      if (rawUsers is! List<dynamic>) {
        throw const BadResponseException('Missing users list in response.');
      }
      final mentors = rawUsers
          .whereType<Map<String, dynamic>>()
          .map(Mentor.fromJson)
          .toList();
      final total = map['total'] is int ? map['total'] as int : mentors.length;

      if (trimmedQuery.isEmpty && skip == 0) {
        await _cacheStorage.write(
          _cacheKey,
          jsonEncode({
            'users': mentors.map((m) => m.toJson()).toList(),
            'total': total,
          }),
        );
      }

      return MentorsPage(
        items: mentors,
        total: total,
        fromCache: false,
      );
    } on ApiException catch (e) {
      if (e is UnauthorizedException) {
        rethrow;
      }
      if (trimmedQuery.isEmpty && skip == 0) {
        final cached = await _tryReadCache();
        if (cached != null) {
          return cached;
        }
      }
      rethrow;
    } catch (e, st) {
      logError('MentorsRepositoryImpl', e, st);
      if (trimmedQuery.isEmpty && skip == 0) {
        final cached = await _tryReadCache();
        if (cached != null) {
          return cached;
        }
      }
      throw const BadResponseException();
    }
  }

  Future<MentorsPage?> _tryReadCache() async {
    try {
      final cached = await _cacheStorage.read(_cacheKey);
      if (cached == null) {
        return null;
      }
      final decoded = jsonDecode(cached.rawJson) as Map<String, dynamic>;
      final rawUsers = decoded['users'] as List<dynamic>? ?? const [];
      final mentors = rawUsers
          .whereType<Map<String, dynamic>>()
          .map(Mentor.fromJson)
          .toList();
      final total =
      decoded['total'] is int ? decoded['total'] as int : mentors.length;
      return MentorsPage(
        items: mentors,
        total: total,
        fromCache: true,
        cachedAt: cached.cachedAt,
      );
    } catch (e, st) {
      logError('MentorsRepositoryImpl', e, st);
      return null;
    }
  }
}