import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msar1/core/theme/department_head_theme.dart';
import 'package:msar1/screens/department_head_screens/department_head_review_screen.dart';

void main() {
  testWidgets('assigned stage explains historical review without approval', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: DepartmentHeadReviewScreen(
          transaction: {
            'current_stage_status': 'assigned',
            'available_actions': ['reject', 'cancel'],
          },
          reviews: [
            {'submission': 'نتيجة قديمة'},
          ],
          requirements: [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('الإفادات المعروضة سجل سابق'), findsOneWidget);
    expect(find.text('إفادة سابقة'), findsOneWidget);
    expect(find.text('اعتماد النتيجة'), findsNothing);
  });
  testWidgets('review queue explains why approval is unavailable', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DepartmentHeadReviewScreen(
          transaction: {
            'current_stage_status': 'under_review',
            'available_actions': [],
            'queue': {'is_turn': false, 'position': 4},
          },
          reviews: [],
          requirements: [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('ترتيبها 4'), findsOneWidget);
    expect(find.text('اعتماد النتيجة'), findsNothing);
  });
  testWidgets(
    'manual approval is visible before long review and document lists',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: DepartmentHeadTheme.light,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: DepartmentHeadReviewScreen(
              transaction: const {
                'routing_mode': 'manual',
                'available_actions': ['approve_stage', 'return_for_correction'],
              },
              reviews: [
                for (var i = 0; i < 10; i++)
                  {'submission': 'إفادة الموظف رقم $i'},
              ],
              requirements: [
                for (var i = 0; i < 20; i++) {'name': 'وثيقة $i'},
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('اعتماد وتحويل للقسم التالي').hitTestable(),
        findsOneWidget,
      );
      expect(find.text('اختر القسم في الخطوة التالية'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('approval is absent when the server does not allow it', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DepartmentHeadReviewScreen(
          transaction: const {
            'routing_mode': 'manual',
            'available_actions': [],
          },
          reviews: const [],
          requirements: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('اعتماد وتحويل للقسم التالي'), findsNothing);
    expect(
      find.text('لا توجد إجراءات مراجعة متاحة في الحالة الحالية.'),
      findsOneWidget,
    );
  });
}
