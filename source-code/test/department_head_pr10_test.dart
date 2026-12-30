import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:msar1/features/department_head/department_head_provider.dart';
import 'package:msar1/features/department_head/department_head_service.dart';
import 'package:msar1/screens/widgets/department_head_ui.dart';

void main() {
  test('Excel export preserves bytes and filters without pagination', () async {
    final api = DepartmentHeadService(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/transactions/export');
        expect(request.headers['Authorization'], 'Bearer export-token');
        expect(request.body, isEmpty);
        expect(request.url.queryParameters, {
          'status': 'in_progress',
          'search': 'أحمد & علي',
        });
        return http.Response.bytes(
          [80, 75, 0, 255],
          200,
          headers: {
            'content-type':
                'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          },
        );
      }),
    );
    addTearDown(api.dispose);
    api.token = 'export-token';
    expect(
      await api.exportTransactions({
        'status': 'in_progress',
        'search': 'أحمد & علي',
        'page': '4',
        'per_page': '25',
        'include_filter_options': '1',
      }),
      [80, 75, 0, 255],
    );
  });

  for (final status in [401, 403, 422]) {
    test('Excel export handles JSON error $status', () async {
      final api = DepartmentHeadService(
        client: MockClient(
          (_) async =>
              http.Response(jsonEncode({'message': 'export error'}), status),
        ),
      );
      addTearDown(api.dispose);
      api.token = 'token';
      var expired = false;
      api.onUnauthorized = () => expired = true;
      await expectLater(
        api.exportTransactions({}),
        throwsA(isA<HeadApiError>().having((e) => e.status, 'status', status)),
      );
      expect(expired, status == 401);
    });
  }

  test('export discards response after account changes', () async {
    final pending = Completer<http.Response>();
    final api = DepartmentHeadService(
      client: MockClient((_) => pending.future),
    );
    addTearDown(api.dispose);
    api.token = 'first';
    final result = api.exportTransactions({});
    final expectation = expectLater(result, throwsA(isA<HeadApiError>()));
    api.token = 'second';
    pending.complete(http.Response.bytes([80, 75], 200));
    await expectation;
  });

  test('waiting filters exclude incompatible transaction status', () {
    expect(
      DepartmentHeadProvider.transactionFilters(
        waitingCitizen: true,
        stage: 'working',
        reviewType: 'result',
        filters: {'status': 'in_progress', 'department_id': '3'},
      ),
      {'department_id': '3', 'current_stage_status': 'waiting_citizen'},
    );
  });

  testWidgets(
    'delay badges use server values and hide null or unknown values',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                DepartmentHeadDelayIndicator('green'),
                DepartmentHeadDelayIndicator('yellow'),
                DepartmentHeadDelayIndicator('red'),
                DepartmentHeadDelayIndicator(null),
                DepartmentHeadDelayIndicator('unknown'),
              ],
            ),
          ),
        ),
      );
      expect(find.text('● ضمن المهلة'), findsOneWidget);
      expect(find.text('● اقتربت نهاية المهلة'), findsOneWidget);
      expect(find.text('● متأخرة'), findsOneWidget);
      expect(find.byType(Tooltip), findsNWidgets(3));
    },
  );
}
