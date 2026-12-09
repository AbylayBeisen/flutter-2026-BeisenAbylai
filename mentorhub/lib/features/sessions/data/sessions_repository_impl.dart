import '../../../core/api/api_client.dart';
import '../../../core/errors/api_exception.dart';
import '../domain/session.dart';
import '../domain/sessions_repository.dart';

class SessionsRepositoryImpl implements SessionsRepository {
  final ApiClient _apiClient;
  final Uri _baseUri;

  SessionsRepositoryImpl({
    required ApiClient apiClient,
    required Uri baseUri,
  })  : _apiClient = apiClient,
        _baseUri = baseUri;

  Uri _collectionUri() {
    return _baseUri.replace(
      pathSegments: [
        ..._baseUri.pathSegments.where((s) => s.isNotEmpty),
        'sessions',
      ],
    );
  }

  Uri _itemUri(String id) {
    return _baseUri.replace(
      pathSegments: [
        ..._baseUri.pathSegments.where((s) => s.isNotEmpty),
        'sessions',
        id,
      ],
    );
  }

  @override
  Future<List<MentorshipSession>> fetchSessions() async {
    final list = await _apiClient.getJsonList(_collectionUri());
    return list
        .whereType<Map<String, dynamic>>()
        .map(MentorshipSession.fromJson)
        .toList();
  }

  @override
  Future<MentorshipSession> createSession(MentorshipSession session) async {
    final map = await _apiClient.postJson(_collectionUri(), session.toJson());
    return MentorshipSession.fromJson(map);
  }

  @override
  Future<MentorshipSession> updateSession(MentorshipSession session) async {
    if (session.id.isEmpty) {
      throw const BadResponseException('Missing session id.');
    }
    final map =
    await _apiClient.putJson(_itemUri(session.id), session.toJson());
    return MentorshipSession.fromJson(map);
  }

  @override
  Future<void> deleteSession(String id) async {
    await _apiClient.delete(_itemUri(id));
  }
}