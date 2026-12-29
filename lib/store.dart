import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';

class AppStore {
  AppStore(this.prefs, [this.client]);
  final SharedPreferences prefs;
  final SupabaseClient? client;
  bool get online => client != null;
  String get uid => client?.auth.currentUser?.id ?? 'me';
  String get cacheKey => 'love_friend_v1_${online ? uid : "demo"}';
  List<Person> profiles = [];
  Person? me;
  Set<String> saved = {}, matched = {};
  Map<String, String> decisions = {};
  Map<String, List<ChatLine>> threads = {};
  bool friendship = false;
  int minAge = 18, maxAge = 65;
  bool sameCity = false;

  Future<void> load() async {
    final raw = prefs.getString(cacheKey);
    final data = raw == null
        ? <String, dynamic>{}
        : jsonDecode(raw) as Map<String, dynamic>;
    saved = Set<String>.from(data['saved'] ?? []);
    friendship = data['friendship'] ?? false;
    minAge = data['minAge'] ?? 18;
    maxAge = data['maxAge'] ?? 65;
    sameCity = data['sameCity'] ?? false;
    if (online) {
      await refresh();
      return;
    }
    profiles = people;
    me = data['me'] == null ? demoMe : Person.fromMap(data['me']);
    decisions = Map<String, String>.from(data['decisions'] ?? {});
    matched = Set<String>.from(data['matched'] ?? []);
    final history = data['threads'] as Map<String, dynamic>? ?? {};
    threads = history.map(
      (id, lines) => MapEntry(
        id,
        (lines as List).map((l) => ChatLine.fromMap(l)).toList(),
      ),
    );
  }

  Future<void> persist() => prefs.setString(
    cacheKey,
    jsonEncode({
      'saved': saved.toList(),
      'friendship': friendship,
      'minAge': minAge,
      'maxAge': maxAge,
      'sameCity': sameCity,
      if (!online) ...{
        'me': me?.toMap(),
        'decisions': decisions,
        'matched': matched.toList(),
        'threads': threads.map(
          (id, lines) => MapEntry(id, lines.map((l) => l.toMap()).toList()),
        ),
      },
    }),
  );

  Future<void> refresh() async {
    final db = client!;
    final data = await db.rpc('lf_snapshot') as Map<String, dynamic>;
    me = data['me'] == null ? null : Person.fromMap(data['me']);
    profiles = (data['profiles'] as List)
        .map((p) => Person.fromMap(p))
        .toList();
    decisions = Map<String, String>.from(data['decisions']);
    matched = Set<String>.from(data['matched']);
  }

  List<Person> get candidates => profiles
      .where(
        (p) =>
            !decisions.containsKey(p.id) &&
            !matched.contains(p.id) &&
            p.age >= minAge &&
            p.age <= maxAge &&
            (!sameCity ||
                p.city.toLowerCase().trim() == me?.city.toLowerCase().trim()) &&
            (p.mode == 'both' || p.mode == (friendship ? 'friend' : 'date')),
      )
      .toList();

  Future<bool> choose(Person p, bool like) async {
    final mutual = online
        ? await client!.rpc(
            'lf_choose',
            params: {'other_id': p.id, 'positive': like},
          ) as bool
        : like && demoLikesMe.contains(p.id);
    decisions[p.id] = like ? 'like' : 'pass';
    if (mutual) matched.add(p.id);
    await persist();
    return mutual;
  }

  Future<void> resetSkipped() async {
    if (online) {
      await client!
          .from('lf_decisions')
          .delete()
          .eq('actor', uid)
          .eq('choice', 'pass');
    }
    decisions.removeWhere((id, d) => d == 'pass');
    await persist();
  }

  Future<void> bookmark(Person p) async {
    if (!saved.remove(p.id)) saved.add(p.id);
    await persist();
  }

  Future<void> updateProfile(Person p, Uint8List? image) async {
    final data = p.toMap();
    if (image != null) {
      final extension = image.length > 3 && image[0] == 0x89
          ? 'png'
          : image.length > 12 &&
                ascii.decode(image.sublist(8, 12), allowInvalid: true) == 'WEBP'
          ? 'webp'
          : 'jpg';
      final mime = extension == 'jpg' ? 'image/jpeg' : 'image/$extension';
      if (online) {
        final bucket = client!.storage.from('lf-portraits');
        final path =
            '$uid/avatar-${DateTime.now().microsecondsSinceEpoch}.$extension';
        await bucket.uploadBinary(
          path,
          image,
          fileOptions: FileOptions(contentType: mime),
        );
        data['photo'] = bucket.getPublicUrl(path);
      } else {
        data['photo'] = 'data:$mime;base64,${base64Encode(image)}';
      }
    }
    if (online) await client!.from('lf_profiles').upsert(data);
    me = Person.fromMap(data);
    await persist();
  }

  Future<List<ChatLine>> messages(String peer) async {
    if (!online) return threads[peer] ?? [];
    final rows = await client!
        .from('lf_messages')
        .select('body,sender,created_at')
        .or(
          'and(sender.eq.$uid,recipient.eq.$peer),and(sender.eq.$peer,recipient.eq.$uid)',
        )
        .order('created_at');
    return rows
        .map(
          (r) => ChatLine(
            r['body'],
            r['sender'] == uid,
            DateTime.parse(r['created_at']).toLocal(),
          ),
        )
        .toList();
  }

  Future<void> send(String peer, String body) async {
    if (!matched.contains(peer)) throw StateError('Chưa có kết nối.');
    if (online) {
      await client!.from('lf_messages').insert({
        'sender': uid,
        'recipient': peer,
        'body': body,
      });
    } else {
      threads
          .putIfAbsent(peer, () => [])
          .add(ChatLine(body, true, DateTime.now()));
      await persist();
    }
  }
}
