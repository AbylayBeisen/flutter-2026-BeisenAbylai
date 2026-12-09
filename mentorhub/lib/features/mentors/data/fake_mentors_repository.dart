import '../../../core/errors/api_exception.dart';
import '../domain/mentor.dart';
import '../domain/mentors_repository.dart';

class FakeMentorsRepository implements MentorsRepository {
  final ApiException? errorToThrow;
  final bool simulateStaleCache;

  FakeMentorsRepository({
    this.errorToThrow,
    this.simulateStaleCache = false,
  });

  static const List<Mentor> _seed = [
    Mentor(
      id: 1,
      fullName: 'Aruzhan Serik',
      specialty: 'Flutter & Dart',
      department: 'SITE',
      rating: 4.9,
      bio: 'Helps first-year students with state management, async flows, and clean UI.',
    ),
    Mentor(
      id: 2,
      fullName: 'Dias Nurlan',
      specialty: 'Algorithms & C++',
      department: 'SITE',
      rating: 4.8,
      bio: 'Focuses on graphs, dynamic programming, and debugging tricky edge cases.',
    ),
    Mentor(
      id: 3,
      fullName: 'Madina Tolegen',
      specialty: 'System Design',
      department: 'FIT',
      rating: 4.7,
      bio: 'Guides students through REST APIs, databases, and project architecture.',
    ),
    Mentor(
      id: 4,
      fullName: 'Timur Akhmet',
      specialty: 'Linux & C Systems',
      department: 'SITE',
      rating: 4.9,
      bio: 'Covers pointers, memory management, POSIX processes, and build tools.',
    ),
    Mentor(
      id: 5,
      fullName: 'Dana Kasymova',
      specialty: 'UI/UX & Prototyping',
      department: 'Design',
      rating: 4.6,
      bio: 'Reviews wireframes, typography hierarchy, and accessible mobile layouts.',
    ),
    Mentor(
      id: 6,
      fullName: 'Alikhan Omar',
      specialty: 'Python & Data',
      department: 'Math',
      rating: 4.7,
      bio: 'Assists with pandas pipelines, data cleaning, and statistical plots.',
    ),
  ];

  @override
  Future<MentorsPage> fetchMentors({
    required int limit,
    required int skip,
    String query = '',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final q = query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _seed
        : _seed
        .where(
          (m) =>
      m.fullName.toLowerCase().contains(q) ||
          m.specialty.toLowerCase().contains(q) ||
          m.department.toLowerCase().contains(q),
    )
        .toList();

    final start = skip.clamp(0, filtered.length);
    final end = (start + limit).clamp(0, filtered.length);
    return MentorsPage(
      items: filtered.sublist(start, end),
      total: filtered.length,
      fromCache: simulateStaleCache,
      cachedAt: simulateStaleCache
          ? DateTime.now().subtract(const Duration(hours: 2))
          : null,
    );
  }
}