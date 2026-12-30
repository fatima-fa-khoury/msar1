import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:msar1/screens/department_head_screens/department_head_decision_screen.dart';
import 'package:msar1/screens/widgets/department_head_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:msar1/features/department_head/department_head_service.dart';
import 'package:msar1/features/department_head/department_head_details_provider.dart';

void main() {
  for (final denied in [403, 404]) {
    test(
      'successful transfer followed by $denied clears old details without save error',
      () async {
        var reads = 0, posts = 0;
        final api = DepartmentHeadService(
          client: MockClient((r) async {
            if (r.method == 'POST') {
              posts++;
              return http.Response('{"data":{"lock_version":6}}', 200);
            }
            if (++reads > 1) {
              return http.Response('{"message":"Forbidden"}', denied);
            }
            return http.Response(
              jsonEncode({
                'data': {
                  'id': 1,
                  'lock_version': 5,
                  'available_actions': ['approve_stage'],
                },
              }),
              200,
            );
          }),
        );
        final provider = DepartmentHeadDetailsProvider(api, 1);
        await provider.load();
        expect(await provider.command('approve', {'department_id': 2}), isTrue);
        expect(provider.accessLostAfterSave, isTrue);
        expect(provider.error, isNull);
        expect(provider.response, isNull);
        expect(provider.hasPending, isFalse);
        expect(provider.isLocked, isTrue);
        expect(posts, 1);
        provider.dispose();
        api.dispose();
      },
    );
  }
  test('403 from approval itself remains a failure', () async {
    final api = DepartmentHeadService(
      client: MockClient(
        (r) async => r.method == 'POST'
            ? http.Response('{"message":"Approval denied"}', 403)
            : http.Response('{"data":{"id":1,"lock_version":5}}', 200),
      ),
    );
    final provider = DepartmentHeadDetailsProvider(api, 1);
    await provider.load();
    expect(await provider.command('approve', {'department_id': 2}), isFalse);
    expect(provider.accessLostAfterSave, isFalse);
    expect(provider.error, 'Approval denied');
    provider.dispose();
    api.dispose();
  });
  testWidgets(
    'empty rejection catalog explains configuration and disables sending',
    (tester) async {
      final api = DepartmentHeadService(
        client: MockClient((_) async => http.Response('{"data":[]}', 200)),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: DepartmentHeadDecisionScreen(
            service: api,
            transaction: const {'transaction_type_id': 2},
            action: 'reject',
            title: 'رفض المعاملة',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('لا توجد أسباب رفض فعّالة لهذا النوع'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'مراجعة وإرسال القرار'),
            )
            .onPressed,
        isNull,
      );
      await tester.pumpWidget(const SizedBox());
      api.dispose();
    },
  );

  testWidgets(
    'queue labels follow server eligibility without assuming turn from position',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                DepartmentHeadQueueIndicator({'position': 1, 'is_turn': true}),
                DepartmentHeadQueueIndicator({
                  'position': 40,
                  'is_turn': false,
                }),
                DepartmentHeadQueueIndicator(null),
              ],
            ),
          ),
        ),
      );
      expect(find.text('الدور الحالي'), findsOneWidget);
      expect(find.text('ترتيب الطابور: 40'), findsOneWidget);
    },
  );
}
