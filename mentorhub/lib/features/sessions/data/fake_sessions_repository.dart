import '../../../core/errors/api_exception.dart';
import '../domain/session.dart';
import '../domain/sessions_repository.dart';

class FakeSessionsRepository implements SessionsRepository {
  final ApiException? errorToThrow;
  final List<MentorshipSession> _items;
  int _nextId = 100;

  FakeSessionsRepository({
    this.errorToThrow,
    List<MentorshipSession>? initialItems,
  }) : _items = List<MentorshipSession>.from(
    initialItems ??
        const [
          MentorshipSession(
            id: '1',
            mentorId: 1,
            topic: 'Flutter state management structure',
            scheduledDate: '2026-12-10 15:00',
            status: 'planned',
            notes: 'Bring ChangeNotifier example and questions on tests.',
          ),
          MentorshipSession(
            id: '2',
            mentorId: 2,
            topic: 'Binary search edge cases',
            scheduledDate: '2026-12-02 17:30',
            status: 'completed',
            notes: 'Reviewed off-by-one boundary checks.',
          ),
        ],
  );

  @override
  Future<List<MentorshipSession>> fetchSessions() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return List<MentorshipSession>.from(_items);
  }

  @override
  Future<MentorshipSession> createSession(MentorshipSession session) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final created = session.copyWith(id: '${_nextId++}');
    _items.insert(0, created);
    return created;
  }

  @override
  Future<MentorshipSession> updateSession(MentorshipSession session) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final index = _items.indexWhere((item) => item.id == session.id);
    if (index == -1) {
      throw const NotFoundException('Session not found.');
    }
    _items[index] = session;
    return session;
  }

  @override
  Future<void> deleteSession(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) {
      throw const NotFoundException('Session not found.');
    }
    _items.removeAt(index);
  }
}