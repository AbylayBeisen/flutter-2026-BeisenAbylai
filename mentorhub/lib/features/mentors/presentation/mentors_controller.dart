import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/errors/app_logger.dart';
import '../../../core/storage/prefs_storage.dart';
import '../domain/mentor.dart';
import '../domain/mentors_repository.dart';

enum MentorsViewState {
  loading,
  content,
  empty,
  error,
}

class MentorsController extends ChangeNotifier {
  static const int pageSize = 4;

  final MentorsRepository _repository;
  final PrefsStorage _prefsStorage;
  final VoidCallback? onUnauthorized;

  Timer? _debounceTimer;
  MentorsViewState _state = MentorsViewState.loading;
  List<Mentor> _mentors = const [];
  int _total = 0;
  String _query = '';
  String _selectedSpecialty = 'All';
  String? _errorMessage;
  bool _isFromCache = false;
  DateTime? _cachedAt;
  bool _isLoadingMore = false;

  /// Incremented on every first-page load; lets us drop stale responses.
  int _requestId = 0;
  bool _disposed = false;

  MentorsController({
    required MentorsRepository repository,
    required PrefsStorage prefsStorage,
    this.onUnauthorized,
  })  : _repository = repository,
        _prefsStorage = prefsStorage;

  MentorsViewState get state => _state;

  List<Mentor> get visibleMentors {
    if (_selectedSpecialty == 'All') {
      return _mentors;
    }
    return _mentors.where((m) => m.specialty == _selectedSpecialty).toList();
  }

  List<String> get specialties {
    final set = <String>{'All', ..._mentors.map((m) => m.specialty)};
    return set.toList();
  }

  String get query => _query;
  String get selectedSpecialty => _selectedSpecialty;
  String? get errorMessage => _errorMessage;
  bool get isFromCache => _isFromCache;
  DateTime? get cachedAt => _cachedAt;
  bool get isLoadingMore => _isLoadingMore;
  bool get canLoadMore =>
      !_isLoadingMore && _mentors.length < _total && _query.trim().isEmpty;

  Future<void> init() async {
    _selectedSpecialty = await _prefsStorage.getSpecialtyFilter();
    await loadFirstPage();
  }

  void onSearchChanged(String value) {
    _query = value;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      loadFirstPage();
    });
  }

  Future<void> setSpecialtyFilter(String specialty) async {
    _selectedSpecialty = specialty;
    await _prefsStorage.setSpecialtyFilter(specialty);
    _recomputeViewState();
    _notify();
  }

  Future<void> loadFirstPage() async {
    final requestId = ++_requestId;
    _state = MentorsViewState.loading;
    _errorMessage = null;
    _isFromCache = false;
    _cachedAt = null;
    _notify();

    try {
      final page = await _repository.fetchMentors(
        limit: pageSize,
        skip: 0,
        query: _query,
      );
      if (_isStale(requestId)) {
        return;
      }
      _mentors = page.items;
      _total = page.total;
      _isFromCache = page.fromCache;
      _cachedAt = page.cachedAt;
      _recomputeViewState();
    } on UnauthorizedException {
      if (_isStale(requestId)) {
        return;
      }
      onUnauthorized?.call();
      return;
    } on ApiException catch (e) {
      if (_isStale(requestId)) {
        return;
      }
      _errorMessage = e.message;
      _state = MentorsViewState.error;
    } catch (e, st) {
      logError('MentorsController', e, st);
      if (_isStale(requestId)) {
        return;
      }
      _errorMessage = 'Failed to load mentors.';
      _state = MentorsViewState.error;
    }
    _notify();
  }

  Future<void> loadMore() async {
    if (!canLoadMore) {
      return;
    }
    final requestId = _requestId;
    _isLoadingMore = true;
    _notify();
    try {
      final page = await _repository.fetchMentors(
        limit: pageSize,
        skip: _mentors.length,
        query: _query,
      );
      if (_isStale(requestId)) {
        return;
      }
      final existingIds = _mentors.map((m) => m.id).toSet();
      final nextItems = page.items.where((m) => !existingIds.contains(m.id));
      _mentors = [..._mentors, ...nextItems];
      _total = page.total;
      _recomputeViewState();
    } on UnauthorizedException {
      if (_isStale(requestId)) {
        return;
      }
      onUnauthorized?.call();
      return;
    } on ApiException catch (e) {
      if (_isStale(requestId)) {
        return;
      }
      _errorMessage = e.message;
    } catch (e, st) {
      logError('MentorsController', e, st);
      if (_isStale(requestId)) {
        return;
      }
      _errorMessage = 'Failed to load more mentors.';
    } finally {
      _isLoadingMore = false;
      _notify();
    }
  }

  bool _isStale(int requestId) => _disposed || requestId != _requestId;

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void _recomputeViewState() {
    if (visibleMentors.isEmpty) {
      _state = MentorsViewState.empty;
    } else {
      _state = MentorsViewState.content;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    super.dispose();
  }
}