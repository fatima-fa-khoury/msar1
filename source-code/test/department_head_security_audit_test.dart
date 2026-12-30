import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/features/department_head/department_head_details_provider.dart';
import 'package:msar1/features/department_head/department_head_file_service.dart';
import 'package:msar1/features/department_head/department_head_service.dart';

void main() {
  test('401 is preserved and bearer is sent only in the header', () async {
    final requests = <http.Request>[];
    final service = DepartmentHeadService(
      client: MockClient((request) async {
        requests.add(request);
        return http.Response('{"message":"expired"}', 401);
      }),
    )..token = 'audit-test-token';
    addTearDown(service.dispose);
    await expectLater(
      service.request('/transactions/1'),
      throwsA(isA<HeadApiError>().having((e) => e.status, 'status', 401)),
    );
    expect(requests.single.url.scheme, 'https');
    expect(requests.single.url.toString(), isNot(contains('audit-test-token')));
    expect(requests.single.headers['Authorization'], 'Bearer audit-test-token');
  });

  test(
    'clearing head session removes auth header and actor identity',
    () async {
      final requests = <http.Request>[];
      final service = DepartmentHeadService(
        client: MockClient((request) async {
          requests.add(request);
          return http.Response('{}', 200);
        }),
      )..token = 'old-test-token';
      addTearDown(service.dispose);
      service.currentUserId = 7;
      await service.request('/auth/me');
      service.token = null;
      await service.request('/auth/me');
      expect(service.currentUserId, isNull);
      expect(requests.last.headers.containsKey('Authorization'), isFalse);
    },
  );

  test(
    'denied command refreshes permissions and does not retry the POST',
    () async {
      var gets = 0;
      var posts = 0;
      final service = DepartmentHeadService(
        client: MockClient((request) async {
          if (request.method == 'GET') {
            gets++;
            return http.Response(
              jsonEncode({
                'data': {
                  'id': 1,
                  'lock_version': gets == 1 ? 5 : 6,
                  'available_actions': gets == 1 ? ['receive_stage'] : [],
                },
              }),
              200,
            );
          }
          posts++;
          return http.Response('{"message":"forbidden"}', 403);
        }),
      );
      final provider = DepartmentHeadDetailsProvider(service, 1);
      addTearDown(provider.dispose);
      addTearDown(service.dispose);
      await provider.load();
      expect(await provider.command('receive-stage', {}), isFalse);
      expect(provider.hasPending, isFalse);
      expect(provider.transaction['available_actions'], isEmpty);
      expect(provider.transaction['lock_version'], 6);
      expect(gets, 2);
      expect(posts, 1);
    },
  );

  test('failed permission refresh locks subsequent commands', () async {
    var gets = 0;
    var posts = 0;
    final service = DepartmentHeadService(
      client: MockClient((request) async {
        if (request.method == 'GET') {
          gets++;
          if (gets > 1) return http.Response('{"message":"expired"}', 401);
          return http.Response('{"data":{"id":1,"lock_version":5}}', 200);
        }
        posts++;
        return http.Response('{"message":"forbidden"}', 403);
      }),
    );
    final provider = DepartmentHeadDetailsProvider(service, 1);
    addTearDown(provider.dispose);
    addTearDown(service.dispose);
    await provider.load();
    await provider.command('receive-stage', {});
    expect(provider.isLocked, isTrue);
    expect(await provider.command('cancel', {'reason': 'audit'}), isFalse);
    expect(posts, 1);
  });

  test('download keeps authorization and propagates access denial', () async {
    final requests = <http.Request>[];
    final service = DepartmentHeadService(
      client: MockClient((request) async {
        requests.add(request);
        return http.Response('{"message":"forbidden"}', 403);
      }),
    )..token = 'audit-test-token';
    addTearDown(service.dispose);
    await expectLater(
      service.download('/transactions/1/attachments/2/download'),
      throwsA(isA<HeadApiError>().having((e) => e.status, 'status', 403)),
    );
    expect(requests.single.headers['Authorization'], 'Bearer audit-test-token');
  });

  test('attachment names remove traversal and Windows reserved names', () {
    expect(
      DepartmentHeadFileService.safeName('../../report.pdf'),
      'report.pdf',
    );
    expect(
      DepartmentHeadFileService.safeName(r'C:\private\report.pdf'),
      'report.pdf',
    );
    expect(DepartmentHeadFileService.safeName('CON.pdf'), '_CON.pdf');
    expect(
      DepartmentHeadFileService.safeName('report\u0000.pdf'),
      'report_.pdf',
    );
    expect(
      DepartmentHeadFileService.safeName('${'x' * 400}.pdf').length,
      lessThanOrEqualTo(240),
    );
  });

  test('network timeout returns a controlled error', () async {
    final api = ApiClient(
      timeout: const Duration(milliseconds: 5),
      client: MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 25));
        return http.Response('{}', 200);
      }),
    );
    final service = DepartmentHeadService(apiClient: api);
    addTearDown(api.dispose);
    await expectLater(
      service.request('/transactions/1'),
      throwsA(isA<HeadApiError>().having((e) => e.status, 'status', 0)),
    );
  });
}
