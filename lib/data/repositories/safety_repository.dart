import '../models/enums.dart';
import '../models/person.dart';

abstract class SafetyRepository {
  Future<void> blockUser(String peerId);
  Future<void> unblockUser(String peerId);
  Future<List<Person>> loadBlockedUsers();
  Future<void> reportUser({
    required String peerId,
    required ReportReason reason,
    String note = '',
  });
  Future<void> unmatchUser(String peerId);
  Future<void> deleteAccount();
}
