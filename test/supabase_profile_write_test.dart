import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:love_and_friend/data/models/person.dart';
import 'package:love_and_friend/data/repositories/supabase/supabase_profile_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  for (final scenario in ['create', 'edit', 'concurrent', 'denied']) {
    test('profile $scenario respects column permissions', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final client = SupabaseClient('http://127.0.0.1:${server.port}', 'test');
      addTearDown(client.dispose);
      final methods = <String>[];
      server.listen((req) async {
        final body = jsonDecode(await utf8.decoder.bind(req).join()) as Map;
        final res = req.response;
        res.headers.contentType = ContentType.json;
        if (req.uri.path == '/auth/v1/token') {
          res.write(
            jsonEncode({
              'access_token': 'test-token',
              'refresh_token': 'test-refresh',
              'expires_in': 3600,
              'token_type': 'bearer',
              'user': {
                'id': 'owner',
                'aud': 'authenticated',
                'created_at': '2025-01-01T00:00:00Z',
                'app_metadata': {},
              },
            }),
          );
        } else {
          expect(req.uri.path, '/rest/v1/lf_profiles');
          methods.add(req.method);
          expect(body['name'], 'QA');
          expect(body['birth_date'], '2000-01-01');
          if (req.method == 'PATCH') {
            expect(req.uri.queryParameters['id'], 'eq.owner');
            expect(body.containsKey('id'), isFalse);
            if (scenario == 'denied') {
              res.statusCode = 403;
              res.write('{"code":"42501","message":"denied"}');
            } else {
              res.write(
                scenario == 'edit' || methods.length > 1
                    ? '[{"id":"owner"}]'
                    : '[]',
              );
            }
          } else {
            expect(req.method, 'POST');
            expect(body['id'], 'owner');
            expect(
              req.headers.value('prefer') ?? '',
              isNot(contains('merge-duplicates')),
            );
            if (scenario == 'concurrent') {
              res.statusCode = 409;
              res.write('{"code":"23505","message":"duplicate"}');
            } else {
              res.statusCode = 201;
            }
          }
        }
        await res.close();
      });
      await client.auth.signInWithPassword(
        email: 'qa@example.invalid',
        password: 'fixture',
      );
      final save = SupabaseProfileRepository(client).upsertProfile(
        Person('other', 'QA', 26, '', '', const [], birthDate: DateTime(2000)),
      );
      if (scenario == 'denied') {
        await expectLater(save, throwsA(isA<PostgrestException>()));
      } else {
        expect((await save).id, 'owner');
      }
      expect(methods, switch (scenario) {
        'create' => ['PATCH', 'POST'],
        'concurrent' => ['PATCH', 'POST', 'PATCH'],
        _ => ['PATCH'],
      });
    });
  }
}
