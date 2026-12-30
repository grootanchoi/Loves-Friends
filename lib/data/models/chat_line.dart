import 'package:flutter/foundation.dart';

enum MessageStatus { sent, sending, failed }

@immutable
class ChatLine {
  const ChatLine(
    this.text,
    this.mine,
    this.time, {
    this.id = '',
    this.status = MessageStatus.sent,
    this.readAt,
  });

  final String id;
  final String text;
  final bool mine;
  final DateTime time;
  final MessageStatus status;
  final DateTime? readAt;

  Map<String, dynamic> toMap() => {
    if (id.isNotEmpty) 'id': id,
    'body': text,
    'mine': mine,
    'time': time.toIso8601String(),
    if (readAt != null) 'read_at': readAt!.toIso8601String(),
  };

  factory ChatLine.fromMap(Map<String, dynamic> map) {
    final rawId = map['id'];
    final rawText = map['body'];
    final rawMine = map['mine'];
    final rawTime = map['time'] ?? map['created_at'];
    final rawReadAt = map['read_at'];

    DateTime parsedTime;
    if (rawTime is String) {
      parsedTime = DateTime.tryParse(rawTime)?.toLocal() ?? DateTime.now();
    } else if (rawTime is DateTime) {
      parsedTime = rawTime.toLocal();
    } else {
      parsedTime = DateTime.now();
    }

    DateTime? parsedReadAt;
    if (rawReadAt is String) {
      parsedReadAt = DateTime.tryParse(rawReadAt)?.toLocal();
    } else if (rawReadAt is DateTime) {
      parsedReadAt = rawReadAt.toLocal();
    }

    return ChatLine(
      rawText is String ? rawText : '',
      rawMine is bool ? rawMine : false,
      parsedTime,
      id: rawId?.toString() ?? '',
      readAt: parsedReadAt,
    );
  }

  ChatLine copyWith({
    String? id,
    String? text,
    bool? mine,
    DateTime? time,
    MessageStatus? status,
    DateTime? readAt,
    bool clearReadAt = false,
  }) => ChatLine(
    text ?? this.text,
    mine ?? this.mine,
    time ?? this.time,
    id: id ?? this.id,
    status: status ?? this.status,
    readAt: clearReadAt ? null : (readAt ?? this.readAt),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatLine &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          text == other.text &&
          mine == other.mine &&
          time == other.time &&
          status == other.status &&
          readAt == other.readAt;

  @override
  int get hashCode => Object.hash(id, text, mine, time, status, readAt);
}
