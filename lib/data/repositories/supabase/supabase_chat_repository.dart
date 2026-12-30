import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../../core/logger/app_logger.dart';
import '../../models/chat_line.dart';
import '../chat_repository.dart';

class SupabaseChatRepository implements ChatRepository {
  SupabaseChatRepository(this._client);

  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser?.id ?? '';

  @override
  Future<ChatPageResult> loadMessages(
    String peerId, {
    DateTime? before,
    int limit = 30,
  }) async {
    var query = _client
        .from('lf_messages')
        .select('id,body,sender,created_at,read_at')
        .or(
          'and(sender.eq.$_uid,recipient.eq.$peerId),and(sender.eq.$peerId,recipient.eq.$_uid)',
        );

    if (before != null) {
      query = query.lt('created_at', before.toUtc().toIso8601String());
    }

    final rows = await query
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .limit(limit + 1);

    final hasMore = rows.length > limit;
    final trimmed = hasMore ? rows.sublist(0, limit) : rows;
    final items = trimmed.reversed
        .map(
          (r) => ChatLine.fromMap({
            'id': r['id'],
            'body': r['body'],
            'mine': r['sender'] == _uid,
            'created_at': r['created_at'],
            'read_at': r['read_at'],
          }),
        )
        .toList(growable: false);

    return ChatPageResult(
      items: items,
      hasMore: hasMore,
      nextCursor: hasMore && items.isNotEmpty ? items.first.time : null,
    );
  }

  @override
  Future<ChatLine> sendMessage(String peerId, String body) async {
    try {
      final row = await _client
          .from('lf_messages')
          .insert({'sender': _uid, 'recipient': peerId, 'body': body})
          .select('id,body,sender,created_at,read_at')
          .single();

      return ChatLine.fromMap({
        'id': row['id'],
        'body': row['body'],
        'mine': true,
        'created_at': row['created_at'],
        'read_at': row['read_at'],
      });
    } on PostgrestException catch (e) {
      if (e.message.contains('RATE_LIMIT_MESSAGES')) {
        throw const RateLimitException(RateLimitKind.messages);
      }
      rethrow;
    }
  }

  @override
  Future<void> markAsRead(String peerId) async {
    await _client.rpc('lf_mark_read', params: {'p_peer': peerId});
  }

  @override
  Stream<IncomingMessageEvent> watchIncomingMessages() {
    final uid = _uid;
    if (uid.isEmpty) return const Stream<IncomingMessageEvent>.empty();

    late final StreamController<IncomingMessageEvent> controller;
    RealtimeChannel? channel;

    controller = StreamController<IncomingMessageEvent>(
      onListen: () {
        channel = _client
            .channel(
              'lf-messages-$uid-${DateTime.now().microsecondsSinceEpoch}',
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.insert,
              schema: 'public',
              table: 'lf_messages',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'recipient',
                value: uid,
              ),
              callback: (payload) {
                final r = payload.newRecord;
                final sender = r['sender'];
                if (sender is! String || sender.isEmpty) return;
                final line = ChatLine.fromMap({
                  'id': r['id'],
                  'body': r['body'],
                  'mine': sender == uid,
                  'created_at': r['created_at'],
                  'read_at': r['read_at'],
                });
                controller.add(
                  IncomingMessageEvent(senderId: sender, message: line),
                );
              },
            )
            .subscribe();
      },
      onCancel: () async {
        final active = channel;
        channel = null;
        if (active != null) {
          try {
            await _client.removeChannel(active);
          } catch (e, st) {
            AppLogger.warning('Failed to remove messages channel', e, st);
          }
        }
      },
    );

    return controller.stream;
  }
}
