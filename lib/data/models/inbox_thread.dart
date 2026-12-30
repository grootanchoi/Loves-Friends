import 'package:flutter/foundation.dart';

import 'person.dart';

@immutable
class InboxThread {
  const InboxThread({
    required this.peer,
    required this.matchedAt,
    this.lastMessage,
    this.lastMessageAt,
    this.lastMessageMine = false,
    this.unreadCount = 0,
  });

  final Person peer;
  final DateTime matchedAt;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final bool lastMessageMine;
  final int unreadCount;

  DateTime get sortTime => lastMessageAt ?? matchedAt;

  factory InboxThread.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(Object? raw, DateTime fallback) {
      if (raw is String) return DateTime.tryParse(raw)?.toLocal() ?? fallback;
      if (raw is DateTime) return raw.toLocal();
      return fallback;
    }

    DateTime? parseNullableDate(Object? raw) {
      if (raw is String) return DateTime.tryParse(raw)?.toLocal();
      if (raw is DateTime) return raw.toLocal();
      return null;
    }

    int parseInt(Object? raw) {
      if (raw is int) return raw;
      if (raw is num) return raw.toInt();
      if (raw is String) return int.tryParse(raw) ?? 0;
      return 0;
    }

    final peerMap = map['peer'];
    return InboxThread(
      peer: peerMap is Map<String, dynamic>
          ? Person.fromMap(peerMap)
          : const Person('', '', 18, '', '', []),
      matchedAt: parseDate(map['matched_at'], DateTime.now()),
      lastMessage: map['last_message'] is String
          ? map['last_message'] as String
          : null,
      lastMessageAt: parseNullableDate(map['last_message_at']),
      lastMessageMine: map['last_message_mine'] == true,
      unreadCount: parseInt(map['unread_count']),
    );
  }

  InboxThread copyWith({
    Person? peer,
    DateTime? matchedAt,
    String? lastMessage,
    DateTime? lastMessageAt,
    bool? lastMessageMine,
    int? unreadCount,
  }) => InboxThread(
    peer: peer ?? this.peer,
    matchedAt: matchedAt ?? this.matchedAt,
    lastMessage: lastMessage ?? this.lastMessage,
    lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    lastMessageMine: lastMessageMine ?? this.lastMessageMine,
    unreadCount: unreadCount ?? this.unreadCount,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InboxThread &&
          runtimeType == other.runtimeType &&
          peer == other.peer &&
          matchedAt == other.matchedAt &&
          lastMessage == other.lastMessage &&
          lastMessageAt == other.lastMessageAt &&
          lastMessageMine == other.lastMessageMine &&
          unreadCount == other.unreadCount;

  @override
  int get hashCode => Object.hash(
    peer,
    matchedAt,
    lastMessage,
    lastMessageAt,
    lastMessageMine,
    unreadCount,
  );
}
