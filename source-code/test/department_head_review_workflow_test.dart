import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:msar1/core/theme/department_head_theme.dart';
import 'package:msar1/features/department_head/department_head_service.dart';
import 'package:msar1/screens/department_head_screens/department_head_transaction_details_screen.dart';
import 'package:msar1/screens/widgets/department_head_page.dart';
import 'package:msar1/screens/widgets/department_head_shell.dart';

void main() {
  setUpAll(() async {
    final font = FontLoader('NotoSansArabic')
      ..addFont(rootBundle.load('assets/font/NotoSansArabic-Variable.ttf'));
    await font.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });
  Future<void> tapText(WidgetTester tester, String text) async {
    final base = find.text(text);
    if (base.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        base,
        400,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
        maxScrolls: 30,
      );
    }
    final finder = base.last;
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> screenshot(
    WidgetTester tester,
    GlobalKey key,
    String name,
  ) async {
    if (!const bool.fromEnvironment('SAVE_UI_PREVIEW')) return;
    await tester.runAsync(() async {
      await precacheImage(
        ResizeImage(
          const AssetImage('assets/branding/logo-dark.png'),
          width: 114,
        ),
        key.currentContext!,
      );
      await precacheImage(
        const ExactAssetImage(
          'assets/branding/geometric-pattern.png',
          scale: 4,
        ),
        key.currentContext!,
      );
    });
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final image =
          await (key.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('ui_previews/$name.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(data!.buffer.asUint8List());
      image.dispose();
    });
  }

  Future<List<http.Request>> flow(
    WidgetTester tester, {
    bool parallel = false,
    bool stale = false,
    bool mobile = false,
  }) async {
    tester.view.physicalSize = mobile
        ? const Size(390, 844)
        : const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final posts = <http.Request>[];
    var gets = 0;
    const first = '01AAAAAAAAAAAAAAAAAAAAAAAA',
        second = '01BBBBBBBBBBBBBBBBBBBBBBBB';
    final service = DepartmentHeadService(
      client: MockClient((request) async {
        if (request.method == 'POST') {
          posts.add(request);
          return http.Response('{"data":{"lock_version":6}}', 200);
        }
        gets++;
        final actions = posts.isNotEmpty || stale && gets > 1
            ? <String>[]
            : ['approve_stage', 'return_for_correction'];
        final result = {
          'data': {
            'id': 1,
            'tracking_number': 'MSR-2026-00142',
            'subject': 'طلب ترخيص منشأة تجارية',
            'transaction_type_name': 'ترخيص إداري',
            'citizen_name': 'مواطن تجريبي',
            'current_department_name': 'قسم الشؤون الإدارية',
            'current_owner_name': 'رئيس قسم تجريبي',
            'current_assignee_name': 'موظف تجريبي',
            'status': 'in_progress',
            'current_stage_status': 'under_review',
            'current_owner_id': 7,
            'routing_mode': parallel ? 'manual' : 'automatic',
            'execution_mode': parallel ? 'parallel' : 'sequential',
            'lock_version': posts.isEmpty ? 5 : 6,
            'available_actions': parallel ? [] : actions,
            'processing_deadline': {
              'deadline_at': '2026-12-29T10:00:00Z',
              'active_elapsed_seconds': 3600,
              'remaining_seconds': 7200,
              'waiting_seconds': 0,
              'overdue_seconds': 0,
              'is_overdue': false,
              'is_paused': false,
            },
            if (parallel)
              'execution_tokens': [
                {
                  'id': first,
                  'department_name': 'الفرع الأول',
                  'available_actions': ['return_for_correction'],
                },
                {
                  'id': second,
                  'department_name': 'الفرع الثاني',
                  'available_actions': actions,
                },
              ],
          },
          'reviews': [
            {
              'kind': 'result',
              'employee_name': 'موظف قسم تجريبي',
              'submission':
                  'تمت دراسة الملف والتحقق من الوثائق، والمعاملة جاهزة للمراجعة والاعتماد.',
              'submitted_at': '2026-12-28T08:00:00Z',
            },
          ],
          'requirements': [
            {
              'id': 9,
              'name': 'وثيقة الترخيص',
              'is_required': true,
              'is_received': true,
            },
          ],
          'events': {
            'data': [
              {
                'actor_name': 'موظف قسم تجريبي',
                'event_type': 'approved',
                'reason': 'إحالة نتيجة الدراسة إلى رئيس القسم',
                'occurred_at': '2026-12-28T08:00:00Z',
              },
            ],
            'last_page': 1,
          },
        };
        return http.Response(
          jsonEncode(result),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    service.token = 'test-token';
    service.currentUserId = 7;
    final boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: DepartmentHeadTheme.light,
          home: DepartmentHeadShellScope(
            items: [
              DepartmentHeadNavItem(
                label: 'الرئيسية',
                icon: Icons.dashboard_outlined,
                onTap: () {},
              ),
              DepartmentHeadNavItem(
                label: 'معاملات القسم',
                icon: Icons.folder_outlined,
                onTap: () {},
              ),
            ],
            userName: 'حساب رئيس قسم تجريبي',
            department: 'قسم الشؤون الإدارية',
            onNotifications: () {},
            unreadCount: 0,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: DepartmentHeadTransactionDetailsScreen(
                api: service,
                id: 1,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    if (!parallel && !stale) {
      await screenshot(
        tester,
        boundary,
        mobile
            ? 'department-head-details-mobile'
            : 'department-head-details-desktop',
      );
    }
    await tapText(tester, 'مراجعة نتيجة الموظف');
    if (parallel) {
      await tapText(tester, 'اختر الفرع الذي تريد مراجعة إجراءاته');
      await tapText(tester, 'الفرع الثاني');
    }
    if (!parallel && !stale) {
      await screenshot(
        tester,
        boundary,
        mobile
            ? 'department-head-review-mobile'
            : 'department-head-review-desktop',
      );
    }
    await tapText(tester, 'اعتماد النتيجة');
    if (stale) {
      expect(posts, isEmpty);
      expect(
        find.text('تغيّرت حالة المعاملة. راجع الإجراءات المتاحة بعد التحديث.'),
        findsOneWidget,
      );
    } else {
      if (!parallel) {
        await screenshot(
          tester,
          boundary,
          mobile
              ? 'department-head-decision-mobile'
              : 'department-head-decision-desktop',
        );
      }
      expect(find.text('القسم التالي *'), findsNothing);
      await tapText(tester, 'مراجعة وإرسال القرار');
      await tapText(tester, 'تأكيد الإرسال');
      expect(posts.length, 1);
      final body = jsonDecode(posts.single.body) as Map;
      expect(body['expected_version'], 5);
      expect(body.containsKey('finish'), false);
      expect(body.containsKey('department_id'), false);
      expect(body['token_id'], parallel ? second : null);
      expect(posts.single.headers['Idempotency-Key'], isNotEmpty);
      expect(posts.single.url.path, endsWith('/transactions/1/approve'));
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    service.dispose();
    return posts;
  }

  testWidgets(
    'review opens automatic approval and submits current version',
    (tester) => flow(tester),
  );
  testWidgets(
    'review approval remains usable on mobile',
    (tester) => flow(tester, mobile: true),
  );
  testWidgets(
    'parallel review selects branch and omits manual routing fields',
    (tester) => flow(tester, parallel: true),
  );
  testWidgets(
    'review refresh removes stale permission before opening decision',
    (tester) => flow(tester, stale: true),
  );
}
