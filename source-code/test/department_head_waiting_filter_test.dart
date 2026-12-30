import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:msar1/features/department_head/department_head_service.dart';
import 'package:msar1/features/department_head/department_head_provider.dart';

void main() {
  test(
    'waiting list targets the scoped stage including parallel waits',
    () async {
      Uri? requested;
      final service = DepartmentHeadService(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/summary')) {
            return http.Response('{"data":{}}', 200);
          }
          requested = request.url;
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'id': 1,
                  'status': 'in_progress',
                  'execution_mode': 'parallel',
                },
              ],
              'last_page': 1,
            }),
            200,
          );
        }),
      );
      final provider = DepartmentHeadProvider(service);
      await provider.load(
        page: 1,
        waitingCitizen: true,
        search: 'MSR-1',
        stage: 'under_review',
        reviewType: 'result',
        bucket: 'overdue',
        filters: {
          'current_review_type': 'result',
          'status': 'completed',
          'current_stage_status': 'working',
          'dashboard_bucket': 'overdue',
          'transaction_type_id': '2',
        },
      );
      final query = requested!.queryParameters;
      expect(query['current_stage_status'], 'waiting_citizen');
      expect(query.containsKey('status'), false);
      expect(query.containsKey('current_review_type'), false);
      expect(query.containsKey('dashboard_bucket'), false);
      expect(query['transaction_type_id'], '2');
      expect(query['search'], 'MSR-1');
      expect(
        (provider.listing['data'] as List).single['status'],
        'in_progress',
      );
      provider.dispose();
      service.dispose();
    },
  );
}
