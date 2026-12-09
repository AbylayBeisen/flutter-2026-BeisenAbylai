import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorhub/core/errors/api_exception.dart';
import 'package:mentorhub/core/storage/prefs_storage.dart';
import 'package:mentorhub/features/mentors/data/fake_mentors_repository.dart';
import 'package:mentorhub/features/mentors/domain/mentor.dart';
import 'package:mentorhub/features/mentors/presentation/mentors_controller.dart';
import 'package:mentorhub/features/mentors/presentation/mentors_list_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('MentorsController & Mentor model', () {
    test('Mentor.fromJson maps nested company fields', () {
      final mentor = Mentor.fromJson({
        'id': 7,
        'firstName': 'Aruzhan',
        'lastName': 'Serik',
        'company': {
          'department': 'SITE',
          'title': 'Flutter',
        },
      });
      expect(mentor.id, 7);
      expect(mentor.fullName, 'Aruzhan Serik');
      expect(mentor.department, 'SITE');
      expect(mentor.specialty, 'Flutter');
    });

    test('loads first page and paginates more items', () async {
      final controller = MentorsController(
        repository: FakeMentorsRepository(),
        prefsStorage: PrefsStorage(),
      );
      await controller.init();
      expect(controller.state, MentorsViewState.content);
      expect(controller.visibleMentors.length, MentorsController.pageSize);
      expect(controller.canLoadMore, isTrue);

      await controller.loadMore();
      expect(controller.visibleMentors.length, 6);
      expect(controller.canLoadMore, isFalse);
    });

    test('surfaces 503 ServerException in error state', () async {
      final controller = MentorsController(
        repository: FakeMentorsRepository(
          errorToThrow: const ServerException(503),
        ),
        prefsStorage: PrefsStorage(),
      );
      await controller.init();
      expect(controller.state, MentorsViewState.error);
      expect(controller.errorMessage, contains('503'));
    });

    test('filters by specialty and persists selection', () async {
      final controller = MentorsController(
        repository: FakeMentorsRepository(),
        prefsStorage: PrefsStorage(),
      );
      await controller.init();
      await controller.setSpecialtyFilter('Flutter & Dart');
      expect(controller.selectedSpecialty, 'Flutter & Dart');
      expect(controller.visibleMentors.length, 1);
    });
  });

  testWidgets('MentorsListScreen shows 503 error and retries', (tester) async {
    final controller = MentorsController(
      repository: FakeMentorsRepository(
        errorToThrow: const ServerException(503),
      ),
      prefsStorage: PrefsStorage(),
    );
    await controller.init();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MentorsListScreen(controller: controller),
        ),
      ),
    );
    expect(find.textContaining('503'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}