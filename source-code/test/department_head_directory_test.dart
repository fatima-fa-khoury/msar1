import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:msar1/features/department_head/department_head_directory_provider.dart';
import 'package:msar1/features/department_head/department_head_details_provider.dart';
import 'package:msar1/features/department_head/department_head_service.dart';

void main() {
  test(
    'national ID search uses POST body and reports the server result cap',
    () async {
      final requests = <http.Request>[];
      final api = DepartmentHeadService(
        client: MockClient((r) async {
          requests.add(r);
          return http.Response(
            jsonEncode({
              'data': [
                {'id': 9, 'full_name': 'مواطن تجريبي'},
              ],
              'total': 14,
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      final provider = DepartmentHeadDirectoryProvider(api);
      await provider.citizens(term: '12345678901', field: 'national_id');
      expect(provider.error, isNull);
      expect(requests.single.method, 'POST');
      expect(requests.single.url.path, endsWith('/citizens/search'));
      expect(requests.single.url.toString(), isNot(contains('12345678901')));
      expect(jsonDecode(requests.single.body), {'national_id': '12345678901'});
      expect(provider.rows.single['id'], 9);
      expect(provider.limitedSearch, isTrue);
      expect(provider.lastPage, 1);
      provider.dispose();
      api.dispose();
    },
  );
  test('invalid national ID does not send a request', () async {
    var calls = 0;
    final api = DepartmentHeadService(
      client: MockClient((r) async {
        calls++;
        return http.Response('{}', 200);
      }),
    );
    final provider = DepartmentHeadDirectoryProvider(api);
    await provider.citizens(term: '123', field: 'national_id');
    expect(calls, 0);
    expect(provider.error, isNotNull);
    provider.dispose();
    api.dispose();
  });
  test(
    'employee list reads nested pagination and scopes role and department',
    () async {
      late http.Request request;
      final api = DepartmentHeadService(
        client: MockClient((r) async {
          request = r;
          return http.Response(
            jsonEncode({
              'data': {
                'data': [
                  {'id': 8, 'name': 'موظف'},
                ],
                'current_page': 2,
                'last_page': 3,
                'total': 45,
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      final provider = DepartmentHeadDirectoryProvider(api);
      await provider.employees(
        departmentId: 7,
        requestedPage: 2,
        search: 'مهندس',
      );
      expect(request.url.queryParameters, containsPair('department_id', '7'));
      expect(
        request.url.queryParameters,
        containsPair('role', 'department_employee'),
      );
      expect(request.url.queryParameters, containsPair('is_active', '1'));
      expect(provider.page, 2);
      expect(provider.lastPage, 3);
      expect(provider.total, 45);
      expect(provider.rows.single['id'], 8);
      provider.dispose();
      api.dispose();
    },
  );
  test('session expiry clears loaded details and directory records', () async {
    var expired = false, logouts = 0;
    final api = DepartmentHeadService(
      client: MockClient((r) async {
        if (expired) return http.Response('{"message":"expired"}', 401);
        return http.Response(
          jsonEncode(
            r.url.path.endsWith('/citizens')
                ? {
                    'data': [
                      {'id': 9},
                    ],
                    'last_page': 1,
                  }
                : {
                    'data': {'id': 1, 'lock_version': 5},
                  },
          ),
          200,
        );
      }),
    )..token = 'session-A';
    api.onUnauthorized = () => logouts++;
    final details = DepartmentHeadDetailsProvider(api, 1);
    final directory = DepartmentHeadDirectoryProvider(api);
    await details.load();
    await directory.citizens();
    expired = true;
    await details.load();
    expect(logouts, 1);
    expect(api.token, isNull);
    expect(details.response, isNull);
    expect(directory.rows, isEmpty);
    expect(details.isLocked, isTrue);
    directory.dispose();
    details.dispose();
    api.dispose();
  });
  test(
    'late response from old account cannot populate the new session',
    () async {
      final pending = Completer<http.Response>();
      final api = DepartmentHeadService(
        client: MockClient((_) => pending.future),
      )..token = 'account-A';
      final response = api.request('/citizens');
      final expectation = expectLater(response, throwsA(isA<HeadApiError>()));
      api.token = 'account-B';
      pending.complete(http.Response('{"data":[{"id":9}]}', 200));
      await expectation;
      expect(api.token, 'account-B');
      api.dispose();
    },
  );
  test('late 401 from old account cannot log out the new account', () async {
    final pending = Completer<http.Response>();
    var logouts = 0;
    final api = DepartmentHeadService(client: MockClient((_) => pending.future))
      ..token = 'account-A';
    api.onUnauthorized = () => logouts++;
    final response = api.request('/citizens');
    final expectation = expectLater(response, throwsA(isA<HeadApiError>()));
    api.token = 'account-B';
    pending.complete(http.Response('{"message":"expired"}', 401));
    await expectation;
    expect(logouts, 0);
    expect(api.token, 'account-B');
    api.dispose();
  });
}
