import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:msar1/core/theme/department_head_theme.dart';
import 'package:msar1/features/department_head/department_head_service.dart';
import 'package:msar1/screens/department_head_screens/department_head_citizen_screen.dart';
import 'package:msar1/screens/department_head_screens/department_head_home_screen.dart';
import 'package:msar1/screens/widgets/department_head_governance_history.dart';

void main() {
  testWidgets(
    'citizen mobile history reads transactions and pagination envelope',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      dynamic opened;
      final requests = <http.Request>[];
      final api = DepartmentHeadService(
        client: MockClient((r) async {
          requests.add(r);
          return http.Response(
            jsonEncode(
              r.url.path.endsWith('/transactions')
                  ? {
                      'transactions': [
                        {
                          'id': 77,
                          'tracking_number': 'MSR-77',
                          'subject': 'طلب ترخيص',
                          'status': 'in_progress',
                        },
                      ],
                      'pagination': {'last_page': 2, 'current_page': 1},
                      'total_count': 26,
                    }
                  : {
                      'data': {
                        'id': 9,
                        'full_name': 'مواطن تجريبي',
                        'national_id': '1234****901',
                        'phone': '0990000000',
                      },
                    },
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: DepartmentHeadTheme.light,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: DepartmentHeadCitizenScreen(
              service: api,
              id: 9,
              onOpenTransaction: (id) async {
                opened = id;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('مواطن تجريبي'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('عرض المعاملة'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('عرض المعاملة'));
      await tester.pumpAndSettle();
      expect(opened, 77);
      expect(requests.any((r) => r.url.queryParameters['page'] == '1'), isTrue);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      api.dispose();
    },
  );

  testWidgets(
    'historical rejection reason and deadline escalation are visible',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: DepartmentHeadTheme.light,
          home: Scaffold(
            body: SingleChildScrollView(
              child: DepartmentHeadGovernanceHistory(
                response: {
                  'closure_requests': [
                    {
                      'action': 'reject',
                      'status': 'declined',
                      'reason': 'طلب الموظف',
                      'review_reason': 'مراجعة رئيس القسم',
                      'rejection_details': {
                        'label': 'سبب تاريخي محفوظ',
                        'code': 'R1',
                        'rule_reference': 'المادة 7',
                        'requirement_name': 'وثيقة الترخيص',
                      },
                    },
                  ],
                  'closures': [
                    {'status': 'rejected', 'reason': 'قرار الرفض النهائي'},
                  ],
                  'processing_deadline_alerts': [
                    {
                      'level': 2,
                      'active_elapsed_seconds': 7200,
                      'recipient_ids': [7, 8],
                    },
                  ],
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('سبب تاريخي محفوظ'), findsOneWidget);
      expect(find.text('المادة 7'), findsOneWidget);
      expect(find.text('تنبيهات وتصعيدات التأخير'), findsOneWidget);
      expect(find.text('2.0 ساعة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('offline logout still clears the local head session', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var ended = 0;
    final api = DepartmentHeadService(
      client: MockClient((r) async {
        if (r.url.path.endsWith('/logout')) {
          throw http.ClientException('offline audit');
        }
        return http.Response(
          jsonEncode(
            r.url.path.endsWith('/summary')
                ? {'data': {}}
                : r.url.path.endsWith('/unread-count')
                ? {
                    'data': {'unread_count': 0},
                  }
                : {'data': [], 'last_page': 1},
          ),
          200,
        );
      }),
    )..token = 'audit-session';
    await tester.pumpWidget(
      MaterialApp(
        theme: DepartmentHeadTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: DepartmentHeadHomeScreen(
            service: api,
            user: {
              'id': 7,
              'name': 'رئيس القسم',
              'department': {'id': 2},
            },
            onLogout: () async {
              ended++;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('تسجيل الخروج').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تسجيل الخروج').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(ended, 1);
    expect(api.token, isNull);
    expect(api.currentUserId, isNull);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    api.dispose();
  });
}
