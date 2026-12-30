import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:msar1/features/department_head/department_head_service.dart';
import 'package:msar1/features/department_head/department_head_details_provider.dart';

void main() {
  test('uncertain save locks new commands and retries exact payload', () async {
    final posts = <http.Request>[];
    final api = DepartmentHeadService(
      client: MockClient((request) async {
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'data': {
                'id': 1,
                'lock_version': 5,
                'available_actions': ['receive_stage'],
              },
            }),
            200,
          );
        }
        posts.add(request);
        if (posts.length == 1) throw http.ClientException('connection lost');
        return http.Response('{"data":{"lock_version":6}}', 200);
      }),
    );
    final provider = DepartmentHeadDetailsProvider(api, 1);
    await provider.load();
    expect(await provider.command('receive-stage', {}), false);
    expect(provider.hasPending, true);
    expect(await provider.command('cancel', {'reason': 'changed'}), false);
    expect(posts.length, 1);
    expect(await provider.retry(), true);
    expect(provider.hasPending, false);
    expect(posts[0].body, posts[1].body);
    expect(
      posts[0].headers['Idempotency-Key'],
      posts[1].headers['Idempotency-Key'],
    );
    provider.dispose();
    api.dispose();
  });
  test('409 refreshes version without retrying decision', () async {
    var gets = 0, posts = 0;
    final api = DepartmentHeadService(
      client: MockClient((request) async {
        if (request.method == 'GET') {
          gets++;
          return http.Response(
            jsonEncode({
              'data': {'lock_version': gets == 1 ? 5 : 6},
            }),
            200,
          );
        }
        posts++;
        return http.Response('{"message":"conflict"}', 409);
      }),
    );
    final provider = DepartmentHeadDetailsProvider(api, 1);
    await provider.load();
    expect(await provider.command('cancel', {'reason': 'reason'}), false);
    expect(provider.hasPending, false);
    expect(provider.transaction['lock_version'], 6);
    expect(posts, 1);
    expect(gets, 2);
    provider.dispose();
    api.dispose();
  });
}
