import 'session.dart';

abstract class SessionsRepository {
  Future<List<MentorshipSession>> fetchSessions();
  Future<MentorshipSession> createSession(MentorshipSession session);
  Future<MentorshipSession> updateSession(MentorshipSession session);
  Future<void> deleteSession(String id);
}