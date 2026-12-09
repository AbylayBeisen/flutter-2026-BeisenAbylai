import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorhub/features/mentors/domain/mentor.dart';
import 'package:mentorhub/features/sessions/data/fake_sessions_repository.dart';
import 'package:mentorhub/features/sessions/domain/session.dart';
import 'package:mentorhub/features/sessions/domain/session_details.dart';
import 'package:mentorhub/features/sessions/presentation/sessions_controller.dart';
import 'package:mentorhub/features/sessions/presentation/sessions_list_screen.dart';

void main() {
  const sampleMentors = [
    Mentor(
      id: 1,
      fullName: 'Aruzhan Serik',
      specialty: 'Flutter & Dart',
      department: 'SITE',
      rating: 4.9,
      bio: 'Bio',
    ),
  ];

  group('SessionDetails & SessionsController', () {
    test('SessionDetails joins session with matching mentor', () {
      const session = MentorshipSession(
        id: '10',
        mentorId: 1,
        topic: 'Routing',
        scheduledDate: '2026-12-12 14:00',
        status: 'planned',
      );
      final joined = SessionDetails.composeList([session], sampleMentors);
      expect(joined.length, 1);
      expect(joined.first.mentorName, 'Aruzhan Serik');
      expect(joined.first.mentorSpecialty, 'Flutter & Dart');
    });

    test('create, update, and delete session update state and count', () async {
      final controller = SessionsController(
        repository: FakeSessionsRepository(initialItems: const []),
      );
      await controller.loadSessions();
      expect(controller.state, SessionsViewState.empty);

      const createdInput = MentorshipSession(
        id: '',
        mentorId: 1,
        topic: 'Async state',
        scheduledDate: '2026-12-14 16:00',
        status: 'planned',
      );
      final createdOk = await controller.saveSession(createdInput, isEdit: false);
      expect(createdOk, isTrue);
      expect(controller.state, SessionsViewState.content);
      expect(controller.plannedCount, 1);

      final first = controller.details.first.session;
      final updatedOk = await controller.saveSession(
        first.copyWith(status: 'completed'),
        isEdit: true,
      );
      expect(updatedOk, isTrue);
      expect(controller.plannedCount, 0);

      final deletedOk = await controller.deleteSession(first.id);
      expect(deletedOk, isTrue);
      expect(controller.state, SessionsViewState.empty);
    });

    test('empty repository shows empty state', () async {
      final controller = SessionsController(
        repository: FakeSessionsRepository(initialItems: const []),
      );
      await controller.loadSessions();
      expect(controller.state, SessionsViewState.empty);
    });
  });

  testWidgets('SessionsListScreen renders joined mentor info', (tester) async {
    final controller = SessionsController(
      repository: FakeSessionsRepository(),
    );
    controller.updateAvailableMentors(sampleMentors);
    await controller.loadSessions();
    await tester.pumpWidget(
      MaterialApp(
        home: SessionsListScreen(
          controller: controller,
          mentors: sampleMentors,
        ),
      ),
    );
    expect(find.textContaining('Aruzhan Serik'), findsOneWidget);
    expect(find.textContaining('Planned: 1'), findsOneWidget);
  });
}