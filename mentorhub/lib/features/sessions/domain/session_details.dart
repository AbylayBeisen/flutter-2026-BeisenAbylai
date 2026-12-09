import '../../mentors/domain/mentor.dart';
import 'session.dart';

class SessionDetails {
  final MentorshipSession session;
  final Mentor? mentor;

  const SessionDetails({
    required this.session,
    this.mentor,
  });

  String get mentorName => mentor?.fullName ?? 'Mentor #${session.mentorId}';
  String get mentorSpecialty => mentor?.specialty ?? 'General Mentorship';
  String get mentorDepartment => mentor?.department ?? 'Campus';

  static List<SessionDetails> composeList(
      List<MentorshipSession> sessions,
      List<Mentor> mentors,
      ) {
    final byId = <int, Mentor>{
      for (final m in mentors) m.id: m,
    };
    return sessions
        .map((s) => SessionDetails(session: s, mentor: byId[s.mentorId]))
        .toList();
  }
}