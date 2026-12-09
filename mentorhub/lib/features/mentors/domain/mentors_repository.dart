import 'mentor.dart';

abstract class MentorsRepository {
  Future<MentorsPage> fetchMentors({
    required int limit,
    required int skip,
    String query = '',
  });
}