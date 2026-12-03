import 'package:flutter/foundation.dart';
import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {String? initialToken}) : _token = initialToken;

  final SecureStore _store;

  String? _token;
  String? _error;
  bool _loading = false;

  String? get token => _token;
  bool get signedIn => _token != null;
  String? get error => _error;
  bool get loading => _loading;

  Future<bool> login(String email, String password) async {
    _error = null;
    if (password.length < 8) {
      _error = 'Password must be at least 8 characters';
      notifyListeners();
      return false;
    }

    _loading = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(seconds: 1));
    final generated = 'tok_${email.trim().hashCode}';
    await _store.saveToken(generated);
    _token = generated;
    _loading = false;
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    _error = null;
    notifyListeners();
  }
}