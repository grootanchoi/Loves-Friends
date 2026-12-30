import '../models/inbox_thread.dart';
import '../models/person.dart';

abstract class MatchRepository {
  Future<List<InboxThread>> loadInbox();
  Future<Person?> getProfileById(String userId);
  Stream<String> watchNewMatches();
}
