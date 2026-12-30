import '../models/person.dart';

abstract class BookmarkRepository {
  Future<Set<String>> loadSavedIds();
  Future<List<Person>> loadSavedProfiles();
  Future<Set<String>> toggleBookmark(String personId);
}
