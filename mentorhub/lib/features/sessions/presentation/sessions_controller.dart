import 'package:flutter/foundation.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/errors/app_logger.dart';
import '../../mentors/domain/mentor.dart';
import '../domain/session.dart';
import '../domain/session_details.dart';
import '../domain/sessions_repository.dart';

enum SessionsViewState {
  loading,
  content,
  empty,
  error,
}

class SessionsController extends ChangeNotifier {
  final SessionsRepository _repository;
  final VoidCallback? onUnauthorized;

  SessionsViewState _state = SessionsViewState.loading;
  List<MentorshipSession> _sessions = const [];
  List<Mentor> _mentors = const [];
  String? _errorMessage;
  bool _isBusy = false;

  SessionsController({
    required SessionsRepository repository,
    this.onUnauthorized,
  }) : _repository = repository;

  SessionsViewState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get isBusy => _isBusy;

  List<SessionDetails> get details =>
      SessionDetails.composeList(_sessions, _mentors);

  int get plannedCount =>
      _sessions.where((s) => s.status == 'planned').length;

  void updateAvailableMentors(List<Mentor> mentors) {
    _mentors = mentors;
    notifyListeners();
  }

  Future<void> loadSessions() async {
    _state = SessionsViewState.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _sessions = await _repository.fetchSessions();
      _state = _sessions.isEmpty
          ? SessionsViewState.empty
          : SessionsViewState.content;
    } on UnauthorizedException {
      onUnauthorized?.call();
      return;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _state = SessionsViewState.error;
    } catch (e, st) {
      logError('SessionsController', e, st);
      _errorMessage = 'Failed to load sessions.';
      _state = SessionsViewState.error;
    }
    notifyListeners();
  }

  Future<bool> saveSession(MentorshipSession session, {required bool isEdit}) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      if (isEdit) {
        final updated = await _repository.updateSession(session);
        _sessions = _sessions
            .map((item) => item.id == updated.id ? updated : item)
            .toList();
      } else {
        final created = await _repository.createSession(session);
        _sessions = [created, ..._sessions];
      }
      _state = _sessions.isEmpty
          ? SessionsViewState.empty
          : SessionsViewState.content;
      return true;
    } on UnauthorizedException {
      onUnauthorized?.call();
      return false;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e, st) {
      logError('SessionsController', e, st);
      _errorMessage = 'Failed to save session.';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> deleteSession(String id) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.deleteSession(id);
      _sessions = _sessions.where((item) => item.id != id).toList();
      _state = _sessions.isEmpty
          ? SessionsViewState.empty
          : SessionsViewState.content;
      return true;
    } on UnauthorizedException {
      onUnauthorized?.call();
      return false;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e, st) {
      logError('SessionsController', e, st);
      _errorMessage = 'Failed to delete session.';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}