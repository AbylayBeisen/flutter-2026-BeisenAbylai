import 'package:flutter/foundation.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repository);

  final UserRepository _repository;

  List<User> _items = const [];
  bool _fromCache = false;
  bool _loading = false;
  String? _error;

  List<User> get allItems => _items;
  bool get fromCache => _fromCache;
  bool get loading => _loading;
  String? get error => _error;

  List<String> get cities {
    final set = <String>{
      for (final user in _items)
        if (user.city.trim().isNotEmpty) user.city.trim(),
    };
    final list = set.toList()..sort();
    return list;
  }

  List<User> filteredItems(String? cityFilter) {
    if (cityFilter == null || cityFilter.isEmpty) {
      return _items;
    }
    return [
      for (final user in _items)
        if (user.city == cityFilter) user,
    ];
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.getAll();
      _items = result.items;
      _fromCache = result.fromCache;
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}