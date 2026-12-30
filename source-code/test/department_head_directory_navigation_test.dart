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
import 'package:msar1/screens/widgets/department_head_shell.dart';

void main() {
  setUpAll(() async {
    for (final font in {
      'NotoSansArabic': 'assets/font/NotoSansArabic-Variable.ttf',
      'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
    }.entries) {
      final loader = FontLoader(font.key)..addFont(rootBundle.load(font.value));
      await loader.load();
    }
  });
  Future<DepartmentHeadService> start(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = DepartmentHeadService(
      client: MockClient((r) async {
        final path = r.url.path;
        final Object response;
        if (path.endsWith('/summary')) {
          response = {'data': {}};
        } else if (path.endsWith('/unread-count')) {
          response = {
            'data': {'unread_count': 0},
          };
        } else if (path.endsWith('/users')) {
          response = {
            'data': {
              'data': [
                {
                  'id': 8,
                  'name': 'موظف تجريبي',
                  'email': 'employee@example.test',
                  'employee_number': 'EMP-008',
                  'is_active': true,
                  'department': {'id': 2, 'name': 'قسم الشؤون الإدارية'},
                },
              ],
              'last_page': 1,
              'total': 1,
            },
          };
        } else if (path.endsWith('/citizens')) {
          response = {
            'data': [
              {
                'id': 9,
                'full_name': 'مواطن تجريبي',
                'phone': '0990000000',
                'national_id': '1234****901',
              },
            ],
            'last_page': 1,
            'total': 1,
          };
        } else if (path.endsWith('/citizens/9')) {
          response = {
            'data': {
              'id': 9,
              'full_name': 'مواطن تجريبي',
              'phone': '0990000000',
              'national_id': '1234****901',
            },
          };
        } else if (path.endsWith('/citizens/9/transactions')) {
          response = {
            'transactions': [
              {
                'id': 1,
                'tracking_number': 'MSR-TEST-1',
                'subject': 'ترخيص إداري',
                'status': 'in_progress',
              },
            ],
            'pagination': {'last_page': 1},
          };
        } else if (path.endsWith('/transactions/1')) {
          response = {
            'data': {
              'id': 1,
              'tracking_number': 'MSR-TEST-1',
              'lock_version': 5,
              'subject': 'ترخيص إداري',
              'available_actions': ['receive_stage'],
            },
          };
        } else {
          response = {'data': [], 'last_page': 1, 'total': 0};
        }
        return http.Response(
          jsonEncode(response),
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
          child: DepartmentHeadHomeScreen(
            service: api,
            user: {
              'id': 7,
              'name': 'رئيس قسم تجريبي',
              'department': {'id': 2, 'name': 'قسم الشؤون الإدارية'},
            },
            onLogout: () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return api;
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> preview(WidgetTester tester, String name) async {
    if (!const bool.fromEnvironment('SAVE_UI_PREVIEW')) return;
    await tester.runAsync(() async {
      final context = tester.element(find.byType(DepartmentHeadShell));
      await Future.wait([
        precacheImage(
          const AssetImage('assets/branding/logo-dark.png'),
          context,
        ),
        precacheImage(
          const AssetImage('assets/branding/geometric-pattern.png'),
          context,
        ),
      ]);
    });
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byType(RepaintBoundary).first,
      );
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(
        'ui_previews/$name.png',
      ).writeAsBytes(data!.buffer.asUint8List());
      image.dispose();
    });
  }

  testWidgets(
    'citizens sidebar reaches profile and transaction within the same shell',
    (tester) async {
      final api = await start(tester, const Size(1600, 1200));
      await tap(tester, find.text('المواطنون').first);
      expect(
        tester
            .widget<DepartmentHeadShell>(find.byType(DepartmentHeadShell))
            .selectedItem,
        'المواطنون',
      );
      expect(find.text('مواطن تجريبي'), findsOneWidget);
      await preview(tester, 'department-head-citizens-desktop');
      await tap(tester, find.text('ملف المواطن ومعاملاته'));
      expect(find.text('MSR-TEST-1'), findsOneWidget);
      await tap(tester, find.text('عرض المعاملة'));
      expect(find.text('استلام المعاملة'), findsOneWidget);
      expect(find.byType(DepartmentHeadShell), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      api.dispose();
    },
  );
  testWidgets('employees directory opens from the mobile drawer', (
    tester,
  ) async {
    final api = await start(tester, const Size(390, 844));
    await tap(tester, find.byTooltip('القائمة'));
    await tap(tester, find.text('موظفو القسم'));
    expect(find.byType(Drawer), findsNothing);
    await tester.drag(find.byType(ListView).last, const Offset(0, -450));
    await tester.pumpAndSettle();
    expect(find.text('موظف تجريبي'), findsOneWidget);
    expect(find.text('EMP-008'), findsOneWidget);
    await preview(tester, 'department-head-employees-mobile');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    api.dispose();
  });
}
