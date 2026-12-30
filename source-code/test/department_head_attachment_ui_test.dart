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
import 'package:msar1/features/department_head/department_head_file_service.dart';
import 'package:msar1/features/department_head/department_head_details_provider.dart';
import 'package:msar1/screens/department_head_screens/department_head_resources_screen.dart';
import 'helpers/department_head_file_fakes.dart';

void main() {
  setUpAll(() async {
    final font = FontLoader('NotoSansArabic')
      ..addFont(rootBundle.load('assets/font/NotoSansArabic-Variable.ttf'));
    await font.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });
  Future<
    ({
      DepartmentHeadService service,
      DepartmentHeadDetailsProvider provider,
      TestPicker picker,
      GlobalKey boundary,
      List<http.Request> posts,
      List<http.Request> downloads,
    })
  >
  setup(
    WidgetTester tester, {
    bool failFirst = false,
    bool cancelSave = false,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final posts = <http.Request>[], downloads = <http.Request>[];
    final api = DepartmentHeadService(
      client: MockClient((request) async {
        if (request.method == 'POST') {
          posts.add(request);
          if (failFirst && posts.length == 1) {
            throw http.ClientException('test connection loss');
          }
          return http.Response(
            '{"data":{"lock_version":8,"attachment":{"id":2}}}',
            201,
          );
        }
        if (request.url.path.endsWith('/download')) {
          downloads.add(request);
          return http.Response.bytes([37, 80, 68, 70], 200);
        }
        if (request.url.path.endsWith('/attachments')) {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'id': 1,
                  'original_name': 'وثيقة.pdf',
                  'mime_type': 'application/pdf',
                  'category': 'document',
                  'created_at': '2026-12-28T08:00:00Z',
                },
              ],
              'current_page': 1,
              'last_page': 1,
              'total': 1,
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response(
          jsonEncode({
            'data': {
              'id': 1,
              'tracking_number': 'MSR-2026-0142',
              'lock_version': 7 + posts.length,
            },
          }),
          200,
        );
      }),
    );
    api.token = 'test-token';
    final provider = DepartmentHeadDetailsProvider(api, 1);
    await provider.load();
    final picker = TestPicker()
      ..selected = TestPickedFile('وثيقة.pdf', [
        Uint8List.fromList([37, 80, 68, 70]),
      ]);
    if (cancelSave) picker.saveResult = null;
    final boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: DepartmentHeadTheme.light,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: DepartmentHeadResourcesScreen(
              provider: provider,
              attachments: true,
              files: DepartmentHeadFileService(picker: picker),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (
      service: api,
      provider: provider,
      picker: picker,
      boundary: boundary,
      posts: posts,
      downloads: downloads,
    );
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final finder = find.text(text).last;
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('mobile attachment sheet stays RTL and uploads selected bytes', (
    tester,
  ) async {
    final h = await setup(tester);
    await tap(tester, 'إضافة مرفق');
    expect(
      Directionality.of(tester.element(find.text('إضافة مرفق للمعاملة'))),
      TextDirection.rtl,
    );
    await tap(tester, 'اختيار ملف');
    expect(find.text('وثيقة.pdf'), findsWidgets);
    expect(tester.takeException(), isNull);
    if (const bool.fromEnvironment('SAVE_UI_PREVIEW')) {
      await tester.runAsync(() async {
        final boundary =
            h.boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final out = File('ui_previews/department-head-attachment-mobile.png');
        await out.parent.create(recursive: true);
        await out.writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }
    await tap(tester, 'رفع المرفق');
    expect(h.posts.length, 1);
    expect(h.posts.single.headers['Authorization'], 'Bearer test-token');
    expect(h.posts.single.body, contains('filename="وثيقة.pdf"'));
    expect(h.provider.hasPending, false);
    expect(find.text('إضافة مرفق للمعاملة'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    h.provider.dispose();
    h.service.dispose();
  });
  testWidgets('uncertain upload keeps file immutable and retries same key', (
    tester,
  ) async {
    final h = await setup(tester, failFirst: true);
    await tap(tester, 'إضافة مرفق');
    await tap(tester, 'اختيار ملف');
    await tap(tester, 'رفع المرفق');
    expect(h.provider.hasPending, true);
    final change = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'تغيير الملف'),
    );
    expect(change.onPressed, isNull);
    expect(
      tester
          .widget<IconButton>(
            find
                .byWidgetPredicate(
                  (w) => w is IconButton && w.tooltip == 'إغلاق',
                )
                .last,
          )
          .onPressed,
      isNull,
    );
    await tap(tester, 'إعادة المحاولة بنفس الملف');
    expect(h.posts.length, 2);
    expect(
      h.posts[0].headers['Idempotency-Key'],
      h.posts[1].headers['Idempotency-Key'],
    );
    String normalize(http.Request r) {
      final boundary = r.headers['content-type']!.split('boundary=').last;
      return r.body.replaceAll(boundary, 'BOUNDARY');
    }

    expect(normalize(h.posts[0]), normalize(h.posts[1]));
    expect(h.provider.hasPending, false);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    h.provider.dispose();
    h.service.dispose();
  });
  testWidgets(
    'download saves authenticated bytes and handles save cancellation',
    (tester) async {
      final h = await setup(tester, cancelSave: true);
      expect(find.text('وثيقة.pdf'), findsOneWidget);
      await tester.tap(find.byTooltip('تنزيل المرفق'));
      await tester.pumpAndSettle();
      expect(h.downloads.single.headers['Authorization'], 'Bearer test-token');
      expect(h.picker.savedName, 'وثيقة.pdf');
      expect(h.picker.savedBytes, [37, 80, 68, 70]);
      expect(find.text('تم حفظ الملف'), findsNothing);
      expect(h.posts, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      h.provider.dispose();
      h.service.dispose();
    },
  );
}
