import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msar1/core/theme/department_head_theme.dart';
import 'package:msar1/screens/widgets/department_head_pagination.dart';

void main() {
  setUpAll(() async {
    final font = FontLoader('NotoSansArabic');
    font.addFont(rootBundle.load('assets/font/NotoSansArabic-Variable.ttf'));
    await font.load();
    final icons = FontLoader('MaterialIcons');
    icons.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });

  Future<GlobalKey> show(
    WidgetTester tester, {
    Size size = const Size(1100, 180),
    int page = 1,
    int last = 2,
    int total = 40,
    int? count,
    bool busy = false,
    double scale = 1,
    ValueChanged<int>? onPage,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: DepartmentHeadTheme.light,
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(scale),
          ),
          child: RepaintBoundary(
            key: key,
            child: Scaffold(
              backgroundColor: Colors.white,
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: DepartmentHeadPagination(
                  page: page,
                  lastPage: last,
                  total: total,
                  itemCount: count,
                  busy: busy,
                  onPage: onPage ?? (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return key;
  }

  Future<void> preview(WidgetTester tester, GlobalKey key, String name) async {
    if (!const bool.fromEnvironment('SAVE_UI_PREVIEW')) return;
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('ui_previews/$name.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  testWidgets('desktop footer has clear RTL steps and direct page navigation', (
    tester,
  ) async {
    final changes = <int>[];
    final key = await show(
      tester,
      size: const Size(1100, 120),
      onPage: changes.add,
    );
    expect(find.text('الإجمالي: 40 معاملة'), findsOneWidget);
    expect(find.text('عرض 1 إلى 25 • الصفحة 1 من 2'), findsOneWidget);
    expect(find.text('1 / 2'), findsNothing);
    final previous = find.descendant(
      of: find.byTooltip('الصفحة السابقة'),
      matching: find.byType(OutlinedButton),
    );
    final next = find.descendant(
      of: find.byTooltip('الصفحة التالية'),
      matching: find.byType(OutlinedButton),
    );
    expect(tester.widget<OutlinedButton>(previous).onPressed, isNull);
    expect(
      tester.getCenter(previous).dx,
      greaterThan(tester.getCenter(next).dx),
    );
    expect(
      tester.getCenter(find.byKey(const ValueKey('pagination-page-1'))).dx,
      greaterThan(
        tester.getCenter(find.byKey(const ValueKey('pagination-page-2'))).dx,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('pagination-page-2')));
    expect(changes, [2]);
    await preview(tester, key, 'department-head-pagination-desktop');
  });

  testWidgets(
    'mobile footer shows final range and disables next on final page',
    (tester) async {
      final changes = <int>[];
      final key = await show(
        tester,
        size: const Size(360, 190),
        page: 2,
        count: 15,
        onPage: changes.add,
      );
      expect(find.text('عرض 26 إلى 40 • الصفحة 2 من 2'), findsOneWidget);
      final next = find.descendant(
        of: find.byTooltip('الصفحة التالية'),
        matching: find.byType(OutlinedButton),
      );
      expect(tester.widget<OutlinedButton>(next).onPressed, isNull);
      await tester.tap(
        find.descendant(
          of: find.byTooltip('الصفحة السابقة'),
          matching: find.byType(OutlinedButton),
        ),
      );
      expect(changes, [1]);
      expect(tester.takeException(), isNull);
      await preview(tester, key, 'department-head-pagination-mobile');
    },
  );

  testWidgets('loading prevents all page actions and announces progress', (
    tester,
  ) async {
    await show(tester, busy: true, page: 2, last: 10, total: 250);
    expect(find.text('جارٍ تحديث القائمة…'), findsOneWidget);
    for (final button in tester.widgetList<OutlinedButton>(
      find.byType(OutlinedButton),
    )) {
      expect(button.onPressed, isNull);
    }
  });

  testWidgets(
    'long pagination keeps first last and selected page within a short window',
    (tester) async {
      await show(tester, page: 500, last: 1000, total: 25000);
      expect(find.byKey(const ValueKey('pagination-page-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('pagination-page-500')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('pagination-page-1000')),
        findsOneWidget,
      );
      expect(
        find.byType(OutlinedButton).evaluate().length,
        lessThanOrEqualTo(9),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('empty result with zero last page has no invalid navigation', (
    tester,
  ) async {
    await show(tester, page: 1, last: 0, total: 0, count: 0);
    expect(find.text('الصفحة 1 من 1'), findsOneWidget);
    for (final button in tester.widgetList<OutlinedButton>(
      find.byType(OutlinedButton),
    )) {
      expect(button.onPressed, isNull);
    }
  });

  for (final width in [
    240.0,
    320.0,
    390.0,
    600.0,
    849.0,
    850.0,
    900.0,
    1100.0,
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('footer fits width $width with text scale $scale', (
        tester,
      ) async {
        await show(
          tester,
          size: Size(width, 420),
          page: 9999,
          last: 10000,
          total: 250000,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
        for (final element in find.byType(OutlinedButton).evaluate()) {
          final box = element.renderObject! as RenderBox;
          expect(box.size.width, greaterThanOrEqualTo(44));
          expect(box.size.height, greaterThanOrEqualTo(44));
        }
      });
    }
  }
}
