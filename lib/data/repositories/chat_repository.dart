import '../models/chat_line.dart';

class ChatPageResult {
  const ChatPageResult({
    required this.items,
    required this.hasMore,
    this.nextCursor,
  });

  final List<ChatLine> items;
  final DateTime? nextCursor;
  final bool hasMore;
}

class IncomingMessageEvent {
  const IncomingMessageEvent({required this.senderId, required this.message});

  final String senderId;
  final ChatLine message;
}

abstract class ChatRepository {
  Future<ChatPageResult> loadMessages(
    String peerId, {
    DateTime? before,
    int limit = 30,
  });

  Future<ChatLine> sendMessage(String peerId, String body);
  Future<void> markAsRead(String peerId);
  Stream<IncomingMessageEvent> watchIncomingMessages();
}
