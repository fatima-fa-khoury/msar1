import 'package:flutter/material.dart';
import '../../core/theme/department_head_theme.dart';
import 'department_head_card.dart';
import 'department_head_ui.dart';

class DepartmentHeadStageProgress extends StatelessWidget {
  const DepartmentHeadStageProgress({super.key, required this.transaction});
  final Map transaction;

  int? get active => switch (transaction['current_stage_status']) {
    'awaiting_head' => 0,
    'with_head' || 'assigned' || 'working' => 1,
    'under_review' => 2,
    'completed' => 3,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final parallel = transaction['execution_mode'] == 'parallel';
    final current = parallel ? null : active;
    final queue = transaction['queue'] as Map? ?? {};
    const labels = ['استلام القسم', 'دراسة الموظف', 'مراجعة رئيس القسم'];
    return DepartmentHeadCard(
      title: 'المسار الحالي',
      icon: Icons.route_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (parallel)
            const Text(
              'تنفيذ متوازٍ: تُراجع حالة كل فرع وإجراءاته بشكل مستقل.',
            ),
          if (!parallel)
            LayoutBuilder(
              builder: (context, c) => Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (var index = 0; index < labels.length; index++)
                    SizedBox(
                      width: c.maxWidth < 650
                          ? c.maxWidth
                          : (c.maxWidth - 24) / 3,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: current == index
                              ? DepartmentHeadColors.forestTint
                              : DepartmentHeadColors.wheatPale,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: current == index
                                ? DepartmentHeadColors.forest
                                : DepartmentHeadColors.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              current != null && current > index
                                  ? Icons.check_circle
                                  : current == index
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color:
                                  current == index ||
                                      current != null && current > index
                                  ? DepartmentHeadColors.forest
                                  : DepartmentHeadColors.muted,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                labels[index],
                                style: TextStyle(
                                  color: DepartmentHeadColors.forestDeep,
                                  fontWeight: current == index
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (current == null && !parallel) ...[
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: DepartmentHeadStatus(
                transaction['current_stage_status'] ?? transaction['status'],
              ),
            ),
          ],
          if (queue.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              queue['is_turn'] == true
                  ? 'حان دور هذه المعاملة للاستلام'
                  : 'ترتيب المعاملة في الطابور: ${queue['position'] ?? '—'}',
            ),
          ],
        ],
      ),
    );
  }
}
