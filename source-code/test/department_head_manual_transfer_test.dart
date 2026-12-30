import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:msar1/core/theme/department_head_theme.dart';
import 'package:msar1/features/department_head/department_head_service.dart';
import 'package:msar1/screens/department_head_screens/department_head_decision_screen.dart';

void main() {
  for (final finish in [false, true]) {
    testWidgets(
      finish
          ? 'explicit completion omits department'
          : 'visible transfer requires department and confirms destination',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final api = DepartmentHeadService(
          client: MockClient(
            (_) async => http.Response(
              jsonEncode({
                'data': [
                  {'id': 12, 'name': 'قسم الاختبار'},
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
                body: FilledButton(
                  onPressed: () async {
                    result = await Navigator.of(context)
                        .push<Map<String, dynamic>>(
                          MaterialPageRoute(
                            builder: (_) => Directionality(
                              textDirection: TextDirection.rtl,
                              child: DepartmentHeadDecisionScreen(
                                service: api,
                                transaction: const {
                                  'routing_mode': 'manual',
                                  'execution_mode': 'sequential',
                                },
                                action: 'approve_stage',
                                title: 'اعتماد وتحويل للقسم التالي',
                              ),
                            ),
                          ),
                        );
                  },
                  child: const Text('فتح'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('فتح'));
        await tester.pumpAndSettle();
        expect(
          find
              .widgetWithText(FilledButton, 'اعتماد وتحويل للقسم التالي')
              .hitTestable(),
          findsOneWidget,
        );
        if (finish) {
          await tester.ensureVisible(find.text('إنجاز نهائي بدون تحويل'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('إنجاز نهائي بدون تحويل'));
          await tester.pumpAndSettle();
        } else {
          await tester.tap(
            find.widgetWithText(FilledButton, 'اعتماد وتحويل للقسم التالي'),
          );
          await tester.pumpAndSettle();
          expect(find.text('اختر القسم التالي'), findsOneWidget);
          expect(find.text('تأكيد الإرسال'), findsNothing);
          await tester.ensureVisible(
            find.byType(DropdownButtonFormField<String>),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byType(DropdownButtonFormField<String>));
          await tester.pumpAndSettle();
          await tester.tap(find.text('قسم الاختبار').last);
          await tester.pumpAndSettle();
        }
        await tester.tap(
          find.widgetWithText(
            FilledButton,
            finish ? 'اعتماد وإنجاز المعاملة' : 'اعتماد وتحويل للقسم التالي',
          ),
        );
        await tester.pumpAndSettle();
        if (!finish) {
          expect(find.textContaining('إلى قسم: قسم الاختبار'), findsOneWidget);
        }
        await tester.tap(find.text('تأكيد الإرسال'));
        await tester.pumpAndSettle();
        expect(result, finish ? {'finish': true} : {'department_id': 12});
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        api.dispose();
      },
    );
  }
}
