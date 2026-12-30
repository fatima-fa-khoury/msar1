import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:msar1/features/department_head/department_head_service.dart';
import 'package:msar1/features/department_head/department_head_details_provider.dart';

void main() {
  test(
    'upload sends authenticated multipart with branch and fresh version',
    () async {
      http.Request? sent;
      final service = DepartmentHeadService(
        client: MockClient((request) async {
          if (request.method == 'GET') {
            return http.Response('{"data":{"lock_version":5}}', 200);
          }
          sent = request;
          return http.Response(
            jsonEncode({
              'data': {
                'lock_version': 6,
                'attachment': {'id': 7},
              },
            }),
            201,
          );
        }),
      );
      service.token = 'test-token';
      final provider = DepartmentHeadDetailsProvider(service, 1);
      await provider.load();
      expect(
        await provider.upload(
          [37, 80, 68, 70],
          'test.pdf',
          'document',
          'notes',
          tokenId: '01234567890123456789012345',
        ),
        true,
      );
      expect(
        sent!.headers['content-type'],
        startsWith('multipart/form-data; boundary='),
      );
      expect(sent!.headers['Authorization'], 'Bearer test-token');
      expect(sent!.headers['Idempotency-Key'], isNotEmpty);
      expect(sent!.body, contains('name="expected_version"\r\n\r\n5'));
      expect(
        sent!.body,
        contains('name="token_id"\r\n\r\n01234567890123456789012345'),
      );
      expect(sent!.body, contains('filename="test.pdf"'));
      provider.dispose();
      service.dispose();
    },
  );
  test('unsupported attachment is rejected before upload', () async {
    var posts = 0;
    final service = DepartmentHeadService(
      client: MockClient((request) async {
        if (request.method == 'POST') posts++;
        return http.Response('{"data":{"lock_version":5}}', 200);
      }),
    );
    final provider = DepartmentHeadDetailsProvider(service, 1);
    await provider.load();
    expect(await provider.upload([1, 2, 3], 'test.exe', 'document', ''), false);
    expect(posts, 0);
    expect(provider.hasPending, false);
    provider.dispose();
    service.dispose();
  });
}
