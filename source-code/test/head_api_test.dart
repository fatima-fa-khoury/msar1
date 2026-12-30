import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:msar1/features/department_head/department_head_service.dart';

void main() {
  test('uncertain command retries preserve key and payload', () async {
    final requests = <http.Request>[];
    final api = DepartmentHeadService(
      client: MockClient((request) async {
        requests.add(request);
        return http.Response(
          jsonEncode(
            requests.length == 1
                ? {'message': 'temporary'}
                : {
                    'data': {'lock_version': 6},
                  },
          ),
          requests.length == 1 ? 503 : 200,
        );
      }),
    );
    api.token = 'test-token';
    final body = {'expected_version': 5};
    await expectLater(
      api.request('/transactions/1/receive-stage', body: body, key: 'first'),
      throwsA(isA<HeadApiError>()),
    );
    await api.request(
      '/transactions/1/receive-stage',
      body: body,
      key: 'second',
    );
    expect(
      requests[0].headers['Idempotency-Key'],
      requests[1].headers['Idempotency-Key'],
    );
    expect(requests[0].body, requests[1].body);
    expect(requests[1].headers['Authorization'], 'Bearer test-token');
    api.dispose();
  });
}
