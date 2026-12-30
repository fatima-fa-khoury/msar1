import '../../core/models/department_head/department_head_queue.dart';
import 'package:flutter/material.dart';
import '../../core/theme/department_head_theme.dart';
import 'department_head_card.dart';
import 'department_head_ui.dart';
import 'department_head_summary_card.dart';
import 'department_head_tracking_number.dart';

class DepartmentHeadTransactionsTable extends StatelessWidget {
  const DepartmentHeadTransactionsTable({
    super.key,
    required this.rows,
    required this.busy,
    required this.onOpen,
    this.departmentId,
    this.stage = '',
    this.reviewType = '',
  });
  final int? departmentId;
  final String stage, reviewType;
  final List rows;
  final bool busy;
  final void Function(Map<String, dynamic>) onOpen;
  static const labels = [
    'رقم المعاملة',
    'نوع المعاملة',
    'اسم المواطن',
    'تاريخ ووقت الإنشاء',
    'الحالة',
    'الزمن المنقضي',
    'الإجراء',
  ];
  static const flexes = [11, 12, 11, 13, 10, 10, 12];

  String actionLabel(Map row) {
    final stage = row['current_stage_status'] ?? row['status'];
    if (stage == 'awaiting_head') return 'عرض للاستلام';
    if (stage == 'under_review') {
      return row['current_review_type'] == 'missing_requirements'
          ? 'مراجعة النواقص'
          : 'مراجعة المعاملة';
    }
    if (stage == 'assigned' || stage == 'working') return 'متابعة الموظف';
    return 'عرض المعاملة';
  }

  String elapsed(Map row) {
    final seconds =
        (row['processing_deadline'] as Map?)?['active_elapsed_seconds'];
    if (seconds is! num) return '—';
    final duration = Duration(seconds: seconds.toInt());
    if (duration.inDays > 0) return '${duration.inDays} يوم';
    if (duration.inHours > 0) {
      return '${duration.inHours} ساعة و${duration.inMinutes.remainder(60)} دقيقة';
    }
    return '${duration.inMinutes} دقيقة';
  }

  Widget queueSummary(Map row) => DepartmentHeadQueueSummary(
    row,
    departmentId: departmentId,
    stage: stage,
    reviewType: reviewType,
  );
  bool isHeadTurn(Map row) => DepartmentHeadQueue.hasHeadTurn(
    row,
    departmentId: departmentId,
    stage: stage,
    reviewType: reviewType,
  );

  Widget open(Map row) => FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: DepartmentHeadColors.forestDeep,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
    ),
    onPressed: busy ? null : () => onOpen(Map<String, dynamic>.from(row)),
    child: Text(
      actionLabel(row),
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 12),
    ),
  );
  Widget mobile(Map row) => DepartmentHeadCard(
    highlighted: isHeadTurn(row),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DepartmentHeadTrackingNumber(
          number: '${row['tracking_number'] ?? '—'}',
        ),
        const SizedBox(height: 14),
        Text(
          'نوع المعاملة: ${row['transaction_type_name'] ?? row['subject'] ?? '—'}',
        ),
        const SizedBox(height: 8),
        Text('اسم المواطن: ${row['citizen_name'] ?? '—'}'),
        const SizedBox(height: 8),
        Text('تاريخ الإنشاء: ${headDate(row['created_at'])}'),
        const SizedBox(height: 8),
        Text('الزمن المنقضي: ${elapsed(row)}'),
        DepartmentHeadDelayIndicator(row['delay_indicator']),
        queueSummary(row),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: DepartmentHeadStatus(
            row['current_stage_status'] ?? row['status'],
          ),
        ),
        const SizedBox(height: 18),
        open(row),
      ],
    ),
  );
  Widget desktop(Map row) {
    final cells = <Widget>[
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DepartmentHeadTrackingNumber(
            number: '${row['tracking_number'] ?? '—'}',
          ),
          queueSummary(row),
        ],
      ),
      Text('${row['transaction_type_name'] ?? row['subject'] ?? '—'}'),
      Text('${row['citizen_name'] ?? '—'}'),
      Text(headDate(row['created_at'])),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: DepartmentHeadStatus(
          row['current_stage_status'] ?? row['status'],
        ),
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(elapsed(row)),
          DepartmentHeadDelayIndicator(row['delay_indicator']),
        ],
      ),
      open(row),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        color: isHeadTurn(row) ? DepartmentHeadColors.forestTint : null,
        border: const Border(
          bottom: BorderSide(color: DepartmentHeadColors.border),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(
              flex: flexes[i],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: cells[i],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      if (busy && rows.isEmpty) {
        return const SizedBox(
          height: 320,
          child: Center(child: CircularProgressIndicator()),
        );
      }
      final empty = const DepartmentHeadEmpty(
        title: 'لا توجد معاملات مطابقة',
        message:
            'جرّب تغيير البحث أو الفلاتر. ستظهر المعاملات هنا عند وصولها إلى قسمك.',
      );
      if (c.maxWidth < 900) {
        return rows.isEmpty
            ? empty
            : Column(children: [for (final row in rows) mobile(row as Map)]);
      }
      return Column(
        children: [
          Container(
            height: 62,
            color: DepartmentHeadColors.wheatPale,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                for (var i = 0; i < labels.length; i++)
                  Expanded(
                    flex: flexes[i],
                    child: Text(
                      labels[i],
                      style: const TextStyle(
                        color: DepartmentHeadColors.forestDeep,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (rows.isEmpty)
            empty
          else
            for (final row in rows) desktop(row as Map),
        ],
      );
    },
  );
}

class DepartmentHeadSummary extends StatelessWidget {
  const DepartmentHeadSummary({
    super.key,
    required this.summary,
    required this.onSelect,
  });
  final Map<String, dynamic> summary;
  final void Function(int) onSelect;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final compact = c.maxWidth < 900;
      final columns = compact
          ? 1
          : c.maxWidth >= 1180
          ? 4
          : 2;
      final width = (c.maxWidth - 20 * (columns - 1)) / columns;
      const items = [
        (
          'المعاملات المفتوحة',
          'open_count',
          Icons.folder_outlined,
          'متابعة المعاملات المفتوحة ضمن نطاق قسمك.',
        ),
        (
          'المعاملات المتأخرة',
          'overdue_count',
          Icons.schedule_outlined,
          'معاملات تحتاج إلى متابعة مهلة المعالجة.',
        ),
        (
          'بانتظار المواطن',
          'waiting_citizen_count',
          Icons.hourglass_empty,
          'المعاملات المتوقفة لاستكمال المتطلبات.',
        ),
        (
          'منجزة وغير مسلّمة',
          'completed_undelivered_count',
          Icons.task_alt,
          'عداد للمتابعة؛ التسليم من اختصاص النافذة الواحدة.',
        ),
      ];
      return Padding(
        padding: const EdgeInsets.only(bottom: 30),
        child: Wrap(
          spacing: 20,
          runSpacing: 16,
          children: [
            for (var i = 0; i < items.length; i++)
              SizedBox(
                width: width,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(17),
                    onTap: i == 3 ? null : () => onSelect(i),
                    child: DepartmentHeadSummaryCard(
                      title: items[i].$1,
                      count: '${summary[items[i].$2] ?? '—'}',
                      icon: items[i].$3,
                      accent: i == 1
                          ? DepartmentHeadColors.forest
                          : DepartmentHeadColors.forestDeep,
                      description: items[i].$4,
                      compact: compact,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}
