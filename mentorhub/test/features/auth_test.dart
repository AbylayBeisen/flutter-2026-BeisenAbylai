import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorhub/core/errors/api_exception.dart';
import 'package:mentorhub/core/storage/secure_token_storage.dart';
import 'package:mentorhub/features/auth/data/fake_auth_repository.dart';
import 'package:mentorhub/features/auth/domain/auth_session.dart';
import 'package:mentorhub/features/auth/presentation/auth_controller.dart';
import 'package:mentorhub/features/auth/presentation/login_screen.dart';

class _MemoryTokenStorage extends SecureTokenStorage {
  String? _token;

  @override
  Future<void> saveToken(String token) async {
    _token = token;
  }

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> clearToken() async {
    _token = null;
  }
}

void main() {
  group('AuthSession & AuthController', () {
    test('parses session from json', () {
      final session = AuthSession.fromJson({
        'accessToken': 'tok_123',
        'firstName': 'Abylay',
        'lastName': 'Beisen',
      });
      expect(session.token, 'tok_123');
      expect(session.userName, 'Abylay Beisen');
    });

    test('login saves token and logout clears it', () async {
      final storage = _MemoryTokenStorage();
      final controller = AuthController(
        repository: FakeAuthRepository(tokenStorage: storage),
      );
      final ok = await controller.login('abylay', 'secret123');
      expect(ok, isTrue);
      expect(controller.isAuthenticated, isTrue);
      expect(await storage.readToken(), isNotNull);

      await controller.logout();
      expect(controller.isAuthenticated, isFalse);
      expect(await storage.readToken(), isNull);
    });

    test('handleUnauthorized clears session and sets message', () async {
      final storage = _MemoryTokenStorage();
      final controller = AuthController(
        repository: FakeAuthRepository(tokenStorage: storage),
      );
      await controller.login('abylay', 'secret123');
      await controller.handleUnauthorized();
      expect(controller.isAuthenticated, isFalse);
      expect(controller.errorMessage, contains('Session expired'));
    });

    test('unauthorized repository error surfaces message', () async {
      final storage = _MemoryTokenStorage();
      final controller = AuthController(
        repository: FakeAuthRepository(
          tokenStorage: storage,
          shouldFailUnauthorized: true,
        ),
      );
      final ok = await controller.login('abylay', 'secret123');
      expect(ok, isFalse);
      expect(controller.errorMessage, const UnauthorizedException().message);
    });
  });

  testWidgets('LoginScreen validates empty fields', (tester) async {
    final controller = AuthController(
      repository: FakeAuthRepository(tokenStorage: _MemoryTokenStorage()),
    );
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(controller: controller)),
    );
    await tester.enterText(find.byType(TextFormField).first, '');
    await tester.enterText(find.byType(TextFormField).last, '');
    await tester.tap(find.text('Sign In'));
    await tester.pump();
    expect(find.text('Username is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });
}