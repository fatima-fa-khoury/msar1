import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:msar1/core/theme/department_head_theme.dart';
import 'package:msar1/features/department_head/department_head_service.dart';
import 'package:msar1/screens/department_head_screens/department_head_home_screen.dart';
import 'package:msar1/screens/widgets/department_head_shell.dart';
import 'package:msar1/screens/widgets/department_head_search_filter_panel.dart';

void main() {
  Future<({DepartmentHeadService api, List<http.Request> requests})> start(
    WidgetTester tester,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final requests = <http.Request>[];
    final api = DepartmentHeadService(
      client: MockClient((request) async {
        requests.add(request);
        final path = request.url.path;
        final Object result = path.endsWith('/summary')
            ? {
                'data': {
                  'open_count': 1,
                  'overdue_count': 0,
                  'waiting_citizen_count': 0,
                  'completed_undelivered_count': 0,
                },
              }
            : path.endsWith('/unread-count')
            ? {
                'data': {'unread_count': 0},
              }
            : path.endsWith('/transactions/1')
            ? {
                'data': {
                  'id': 1,
                  'tracking_number': 'MSR-1',
                  'subject': 'معاملة تجريبية',
                  'lock_version': 5,
                  'available_actions': ['receive_stage'],
                },
                'events': {'data': [], 'last_page': 1},
              }
            : {
                'data': [
                  {
                    'id': 1,
                    'tracking_number': 'MSR-1',
                    'transaction_type_name': 'طلب تجريبي',
                    'citizen_name': 'حساب تجريبي',
                    'current_stage_status': 'awaiting_head',
                  },
                ],
                'last_page': 1,
                'total': 1,
              };
        return http.Response(
          jsonEncode(result),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: DepartmentHeadTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: DepartmentHeadHomeScreen(
            service: api,
            user: {
              'id': 7,
              'name': 'حساب تجريبي',
              'email': 'head@example.test',
              'is_active': true,
              'department': {'id': 2, 'name': 'قسم تجريبي'},
            },
            onLogout: () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (api: api, requests: requests);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('department work tabs and inline search reach the API', (
    tester,
  ) async {
    final h = await start(tester, const Size(1600, 1200));
    await tap(tester, find.text('معاملات القسم').first);
    await tap(tester, find.text('مراجعة النواقص'));
    Uri latest() =>
        h.requests.lastWhere((r) => r.url.path.endsWith('/transactions')).url;
    expect(latest().queryParameters['current_stage_status'], 'under_review');
    expect(
      latest().queryParameters['current_review_type'],
      'missing_requirements',
    );
    final field = find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.labelText == 'ابحث عن معاملة',
    );
    await tester.enterText(field, 'MSR-42');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(latest().queryParameters['search'], 'MSR-42');
    expect(
      latest().queryParameters['current_review_type'],
      'missing_requirements',
    );
    await tap(tester, find.text('كل المعاملات'));
    expect(
      latest().queryParameters.containsKey('current_stage_status'),
      isFalse,
    );
    expect(
      latest().queryParameters.containsKey('current_review_type'),
      isFalse,
    );
    expect(latest().queryParameters['search'], 'MSR-42');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    h.api.dispose();
  });

  testWidgets('Diab shell persists through details and returns to profile', (
    tester,
  ) async {
    final h = await start(tester, const Size(1600, 1200));
    await tap(tester, find.text('عرض للاستلام').first);
    expect(find.byType(DepartmentHeadShell), findsOneWidget);
    expect(find.text('استلام المعاملة'), findsOneWidget);
    await tap(tester, find.text('الحساب الشخصي').first);
    expect(find.text('بيانات الحساب الوظيفي الأساسية'), findsOneWidget);
    expect(find.text('صلاحيات رئيس القسم'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    h.api.dispose();
  });
  testWidgets('copied filter panel retains transaction search binding', (
    tester,
  ) async {
    final h = await start(tester, const Size(1600, 1200));
    await tap(tester, find.text('معاملات القسم').first);
    await tap(tester, find.text('تصفية متقدمة'));
    expect(find.byType(DepartmentHeadSearchFilterPanel), findsOneWidget);
    final field = find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.labelText == 'البحث عن معاملة',
    );
    await tester.enterText(field, 'بحث تجريبي');
    await tap(tester, find.text('تطبيق'));
    expect(
      h.requests.any(
        (r) =>
            r.url.path.endsWith('/transactions') &&
            r.url.queryParameters['search'] == 'بحث تجريبي',
      ),
      true,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    h.api.dispose();
  });
  testWidgets('waiting page keeps branch filter when search is applied', (
    tester,
  ) async {
    final h = await start(tester, const Size(1600, 1200));
    await tap(tester, find.text('بانتظار المواطن').first);
    var query = h.requests
        .lastWhere((r) => r.url.path.endsWith('/transactions'))
        .url
        .queryParameters;
    expect(query['current_stage_status'], 'waiting_citizen');
    expect(query.containsKey('status'), isFalse);
    await tap(tester, find.text('البحث والتصفية'));
    expect(find.text('حالة المرحلة'), findsNothing);
    expect(find.text('نوع المراجعة'), findsNothing);
    final field = find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.labelText == 'البحث عن معاملة',
    );
    await tester.enterText(field, 'معاملة متوازية');
    await tap(tester, find.text('تطبيق'));
    query = h.requests
        .lastWhere((r) => r.url.path.endsWith('/transactions'))
        .url
        .queryParameters;
    expect(query['current_stage_status'], 'waiting_citizen');
    expect(query['search'], 'معاملة متوازية');
    expect(query.containsKey('current_review_type'), isFalse);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    h.api.dispose();
  });
  testWidgets(
    'Diab mobile drawer closes and navigates to section transactions',
    (tester) async {
      final h = await start(tester, const Size(390, 844));
      await tester.tap(find.byTooltip('القائمة'));
      await tester.pumpAndSettle();
      expect(find.byType(Drawer), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text('معاملات القسم'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Drawer), findsNothing);
      expect(find.text('قائمة المعاملات'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      h.api.dispose();
    },
  );
}
