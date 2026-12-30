import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:msar1/core/theme/department_head_theme.dart';
import 'package:msar1/features/department_head/department_head_service.dart';
import 'package:msar1/screens/department_head_screens/department_head_decision_screen.dart';

void main() {
  testWidgets(
    'rejection uses active catalog reason and current transaction requirement',
    (tester) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = DepartmentHeadService(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'data': [
                {'id': 7, 'label': 'سبب معتمد', 'is_active': 1},
                {'id': 8, 'label': 'سبب غير فعال', 'is_active': 0},
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          ),
        ),
      );
      Map<String, dynamic>? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: DepartmentHeadTheme.light,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () async {
                    result = await Navigator.of(context)
                        .push<Map<String, dynamic>>(
                          MaterialPageRoute(
                            builder: (_) => Directionality(
                              textDirection: TextDirection.rtl,
                              child: DepartmentHeadDecisionScreen(
                                service: service,
                                transaction: {
                                  'id': 1,
                                  'tracking_number': 'MSR-1',
                                  'transaction_type_id': 2,
                                },
                                action: 'reject',
                                title: 'رفض المعاملة',
                                requirements: [
                                  {'id': 9, 'name': 'وثيقة الترخيص'},
                                ],
                              ),
                            ),
                          ),
                        );
                  },
                  child: const Text('فتح القرار'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('فتح القرار'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('سبب الرفض المعتمد *'));
      await tester.pumpAndSettle();
      expect(find.text('سبب غير فعال'), findsNothing);
      await tester.tap(find.text('سبب معتمد').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('بدون ربط بوثيقة').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('وثيقة الترخيص').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField),
        'الوثيقة لا تستوفي المتطلبات المعتمدة',
      );
      await tester.ensureVisible(find.text('مراجعة وإرسال القرار'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('مراجعة وإرسال القرار'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تأكيد الإرسال'));
      await tester.pumpAndSettle();
      expect(result, {
        'reason': 'الوثيقة لا تستوفي المتطلبات المعتمدة',
        'rejection_reason_id': 7,
        'rejection_requirement_id': 9,
      });
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      service.dispose();
    },
  );
}

