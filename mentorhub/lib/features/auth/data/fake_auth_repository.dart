import '../../../core/errors/api_exception.dart';
import '../../../core/storage/secure_token_storage.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';

class FakeAuthRepository implements AuthRepository {
  final SecureTokenStorage _tokenStorage;
  final bool shouldFailUnauthorized;

  FakeAuthRepository({
    required SecureTokenStorage tokenStorage,
    this.shouldFailUnauthorized = false,
  }) : _tokenStorage = tokenStorage;

  @override
  Future<AuthSession?> restoreSession() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      return null;
    }
    return AuthSession(
      token: token,
      userName: 'Abylay Beisen',
      role: 'student',
    );
  }

  @override
  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    if (shouldFailUnauthorized) {
      throw const UnauthorizedException();
    }
    final session = AuthSession(
      token: 'fake_token_${username.trim()}',
      userName: username.trim().isEmpty ? 'Abylay Beisen' : username.trim(),
      role: 'student',
    );
    await _tokenStorage.saveToken(session.token);
    return session;
  }

  @override
  Future<void> logout() async {
    await _tokenStorage.clearToken();
  }
}