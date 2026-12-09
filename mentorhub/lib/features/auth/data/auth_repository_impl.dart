import '../../../core/api/api_client.dart';
import '../../../core/storage/secure_token_storage.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';

class AuthRepositoryImpl implements AuthRepository {
  final ApiClient _apiClient;
  final SecureTokenStorage _tokenStorage;
  final Uri _loginUri;

  AuthRepositoryImpl({
    required ApiClient apiClient,
    required SecureTokenStorage tokenStorage,
    required Uri loginUri,
  })  : _apiClient = apiClient,
        _tokenStorage = tokenStorage,
        _loginUri = loginUri;

  @override
  Future<AuthSession?> restoreSession() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      return null;
    }
    return AuthSession(
      token: token,
      userName: 'KBTU Student',
      role: 'student',
    );
  }

  @override
  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    final data = await _apiClient.postJson(
      _loginUri,
      {
        'username': username,
        'password': password,
      },
    );
    final session = AuthSession.fromJson(data);
    await _tokenStorage.saveToken(session.token);
    return session;
  }

  @override
  Future<void> logout() async {
    await _tokenStorage.clearToken();
  }
}