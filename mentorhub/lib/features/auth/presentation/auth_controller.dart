import 'package:flutter/foundation.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/errors/app_logger.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';

enum AuthStatus {
  checking,
  unauthenticated,
  authenticating,
  authenticated,
}

class AuthController extends ChangeNotifier {
  final AuthRepository _repository;

  AuthStatus _status = AuthStatus.checking;
  AuthSession? _session;
  String? _errorMessage;

  AuthController({required AuthRepository repository}) : _repository = repository;

  AuthStatus get status => _status;
  AuthSession? get session => _session;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated && _session != null;

  Future<void> checkSession() async {
    _status = AuthStatus.checking;
    _errorMessage = null;
    notifyListeners();
    try {
      final restored = await _repository.restoreSession();
      if (restored != null) {
        _session = restored;
        _status = AuthStatus.authenticated;
      } else {
        _session = null;
        _status = AuthStatus.unauthenticated;
      }
    } catch (e, st) {
      logError('AuthController', e, st);
      _session = null;
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();
    try {
      final loggedIn = await _repository.login(
        username: username,
        password: password,
      );
      _session = loggedIn;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } catch (e, st) {
      logError('AuthController', e, st);
      _errorMessage = 'Unable to sign in right now.';
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<void> handleUnauthorized() async {
    await _repository.logout();
    _session = null;
    _errorMessage = 'Session expired. Please sign in again.';
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> logout() async {
    await _repository.logout();
    _session = null;
    _errorMessage = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}