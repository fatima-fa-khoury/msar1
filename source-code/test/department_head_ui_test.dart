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
import 'package:msar1/screens/department_head_screens/department_head_home_screen.dart';
import 'package:msar1/screens/department_head_screens/department_head_decision_screen.dart';

void main() {
  setUpAll(() async {
    final font = FontLoader('NotoSansArabic');
    font.addFont(rootBundle.load('assets/font/NotoSansArabic-Variable.ttf'));
    await font.load();
    final icons = FontLoader('MaterialIcons');
    icons.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });
  Future<void> home(WidgetTester tester, Size size, String preview) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = DepartmentHeadService(
      client: MockClient((request) async {
        final path = request.url.path;
        final Object response = path.endsWith('/summary')
            ? {
                'data': {
                  'open_count': 24,
                  'overdue_count': 3,
                  'waiting_citizen_count': 8,
                  'completed_undelivered_count': 12,
                },
              }
            : path.endsWith('/unread-count')
            ? {
                'data': {'unread_count': 2},
              }
            : {
                'data': [
                  {
                    'id': 1,
                    'tracking_number': 'MSR-2026-00142',
                    'subject': 'طلب ترخيص منشأة تجارية',
                    'citizen_name': 'مواطن تجريبي',
                    'transaction_type_name': 'ترخيص إداري',
                    'current_stage_status': 'awaiting_head',
                  },
                  {
                    'id': 2,
                    'tracking_number': 'MSR-2026-00143',
                    'subject': 'تجديد الترخيص السنوي',
                    'citizen_name': 'حساب تجريبي',
                    'transaction_type_name': 'تجديد ترخيص',
                    'current_stage_status': 'under_review',
                  },
                ],
                'current_page': 1,
                'last_page': 2,
                'total': 32,
              };
        return http.Response(
          jsonEncode(response),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: DepartmentHeadTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: RepaintBoundary(
            key: key,
            child: DepartmentHeadHomeScreen(
              service: service,
              user: {
                'id': 7,
                'name': 'حساب رئيس قسم تجريبي',
                'is_active': true,
                'department': {'id': 2, 'name': 'قسم الشؤون الإدارية'},
              },
              onLogout: () async {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/branding/logo-dark.png'),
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
    expect(tester.takeException(), isNull);
    expect(find.text('الرئيسية'), findsWidgets);
    if (const bool.fromEnvironment('SAVE_UI_PREVIEW')) {
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('ui_previews/$preview.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.pumpWidget(const SizedBox());
    service.dispose();
  }

  testWidgets(
    'dashboard desktop has no layout overflow',
    (tester) => home(tester, const Size(1600, 1200), 'department-head-desktop'),
  );
  testWidgets(
    'dashboard mobile has no layout overflow',
    (tester) => home(tester, const Size(390, 844), 'department-head-mobile'),
  );
  testWidgets('manual approval requires a department or final completion', (
    tester,
  ) async {
    final service = DepartmentHeadService(
      client: MockClient((_) async => http.Response('{"data":[]}', 200)),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: DepartmentHeadTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: DepartmentHeadDecisionScreen(
            service: service,
            transaction: {
              'id': 1,
              'routing_mode': 'manual',
              'execution_mode': 'sequential',
            },
            action: 'approve_stage',
            title: 'اعتماد النتيجة',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'اعتماد وتحويل للقسم التالي'),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(FilledButton, 'اعتماد وتحويل للقسم التالي'),
    );
    await tester.pumpAndSettle();
    expect(find.text('اختر القسم التالي'), findsOneWidget);
    expect(find.text('تأكيد الإرسال'), findsNothing);
    service.dispose();
  });
}
