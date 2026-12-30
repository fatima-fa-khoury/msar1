import '../../core/models/department_head/department_head_queue.dart';
import 'package:flutter/material.dart';
import '../../core/theme/department_head_theme.dart';

String headApprovalLabel(Map transaction, {bool parallelBranch = false}) =>
    transaction['routing_mode'] == 'manual' &&
        transaction['execution_mode'] != 'parallel' &&
        !parallelBranch
    ? 'اعتماد وتحويل للقسم التالي'
    : 'اعتماد النتيجة';

String headStatus(dynamic value) =>
    const {
      'department_head': 'رئيس القسم',
      'new': 'جديدة',
      'transferred': 'محوّلة',
      'in_progress': 'قيد المعالجة',
      'awaiting_head': 'بانتظار استلام القسم',
      'with_head': 'لدى رئيس القسم',
      'assigned': 'مكلّفة',
      'working': 'قيد عمل الموظف',
      'under_review': 'بانتظار المراجعة',
      'waiting_citizen': 'بانتظار المواطن',
      'completed': 'منجزة',
      'reject': 'طلب رفض',
      'cancel': 'طلب إلغاء',
      'active': 'قيد التنفيذ',
      'waiting': 'بانتظار المواطن',
      'rejected': 'مرفوضة',
      'cancelled': 'ملغاة',
      'result': 'مراجعة نتيجة',
      'missing_requirements': 'مراجعة نواقص',
      'pending': 'بانتظار المراجعة',
      'approved': 'موافق عليه',
      'declined': 'غير معتمد',
      'consumed': 'مستخدم',
      'superseded': 'أُغلق بإجراء آخر',
      'approve': 'موافقة',
      'decline': 'رفض',
      'manual': 'يدوي',
      'automatic': 'تلقائي',
      'parallel': 'متوازٍ',
      'sequential': 'متسلسل',
      'phone': 'اتصال هاتفي',
      'sms': 'رسالة نصية',
      'in_person': 'حضور شخصي',
      'email': 'بريد إلكتروني',
      'other': 'أخرى',
      'answered': 'تم الرد',
      'no_answer': 'لم يتم الرد',
      'unreachable': 'تعذّر الوصول',
      'identity': 'إثبات هوية',
      'document': 'وثيقة',
      'missing_requirement': 'استكمال نواقص',
      'stage_output': 'نتيجة المرحلة',
    }[value] ??
    (value == null ? '—' : '$value');

String headDate(dynamic value) {
  if (value == null) return '—';
  final date = DateTime.tryParse('$value');
  if (date == null) return '—';
  final damascus = date.toUtc().add(const Duration(hours: 3));
  String two(int n) => '$n'.padLeft(2, '0');
  return '${damascus.year}/${two(damascus.month)}/${two(damascus.day)}  ${two(damascus.hour)}:${two(damascus.minute)}';
}

class DepartmentHeadStatus extends StatelessWidget {
  const DepartmentHeadStatus(this.value, {super.key});
  final dynamic value;
  @override
  Widget build(BuildContext context) {
    final danger = ['rejected', 'cancelled', 'declined'].contains(value);
    final waiting = [
      'waiting_citizen',
      'under_review',
      'pending',
      'awaiting_head',
    ].contains(value);
    final color = danger
        ? DepartmentHeadColors.umber
        : DepartmentHeadColors.forest;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: danger
            ? DepartmentHeadColors.umberTint
            : waiting
            ? DepartmentHeadColors.wheatPale
            : DepartmentHeadColors.forestTint,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 7, color: color),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              headStatus(value),
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DepartmentHeadEmpty extends StatelessWidget {
  const DepartmentHeadEmpty({
    super.key,
    required this.title,
    this.message = 'ستظهر البيانات هنا عند توفرها.',
    this.icon = Icons.folder_open_outlined,
  });
  final String title, message;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 16),
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: DepartmentHeadColors.wheatPale,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 32, color: DepartmentHeadColors.forestSoft),
        ),
        const SizedBox(height: 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: DepartmentHeadColors.muted),
        ),
      ],
    ),
  );
}

class DepartmentHeadNotice extends StatelessWidget {
  const DepartmentHeadNotice({
    super.key,
    required this.title,
    required this.message,
    this.isError = false,
    this.onRetry,
  });
  final String title, message;
  final bool isError;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 20),
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: isError
          ? DepartmentHeadColors.umberTint
          : DepartmentHeadColors.wheatPale,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            isError ? Icons.error_outline : Icons.policy_outlined,
            color: isError
                ? DepartmentHeadColors.umber
                : DepartmentHeadColors.forestDeep,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: DepartmentHeadColors.forestDeep,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(message),
              if (onRetry != null)
                TextButton(
                  onPressed: onRetry,
                  child: const Text('إعادة المحاولة'),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class DepartmentHeadFields extends StatelessWidget {
  const DepartmentHeadFields(this.values, {super.key, this.ltrKeys = const {}});
  final Map<String, dynamic> values;
  final Set<String> ltrKeys;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth > 540
          ? (constraints.maxWidth - 16) / 2
          : constraints.maxWidth;
      return Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          for (final entry in values.entries)
            SizedBox(
              width: width,
              child: Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: DepartmentHeadColors.wheatPale,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 12,
                        color: DepartmentHeadColors.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      '${entry.value ?? '—'}',
                      textDirection: ltrKeys.contains(entry.key)
                          ? TextDirection.ltr
                          : null,
                      style: const TextStyle(
                        color: DepartmentHeadColors.forestDeep,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// Uses the server's elapsed-time indicator, independently of paused stage clocks.
class DepartmentHeadDelayIndicator extends StatelessWidget {
  const DepartmentHeadDelayIndicator(this.value, {super.key});
  final dynamic value;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (value) {
      'green' => ('ضمن المهلة', const Color(0xFF1B5E20)),
      'yellow' => ('اقتربت نهاية المهلة', const Color(0xFF805500)),
      'red' => ('متأخرة', const Color(0xFFB71C1C)),
      _ => ('', Colors.transparent),
    };
    if (label.isEmpty) return const SizedBox.shrink();
    return Tooltip(
      message: 'مؤشر الزمن المنقضي من المهلة، ويشمل انتظار المواطن',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text('● $label', style: TextStyle(color: color, fontSize: 12)),
      ),
    );
  }
}

class DepartmentHeadQueueIndicator extends StatelessWidget {
  const DepartmentHeadQueueIndicator(this.queue, {super.key});
  final dynamic queue;
  @override
  Widget build(BuildContext context) {
    if (queue is! Map) return const SizedBox.shrink();
    final current = queue['is_turn'];
    final employeeQueue = [
      'assigned',
      'working',
      'employee_work',
    ].contains(queue['queue']);
    final position = int.tryParse('${queue['position']}');
    if (current != true && (position == null || position < 1)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        current == true
            ? (employeeQueue ? 'دور الموظف الحالي' : 'الدور الحالي')
            : 'ترتيب الطابور: $position',
        style: TextStyle(
          color: current == true
              ? DepartmentHeadColors.forest
              : DepartmentHeadColors.muted,
          fontWeight: current == true ? FontWeight.w800 : FontWeight.normal,
          fontSize: 12,
        ),
      ),
    );
  }
}

class DepartmentHeadQueueSummary extends StatelessWidget {
  const DepartmentHeadQueueSummary(
    this.transaction, {
    super.key,
    this.departmentId,
    this.stage = '',
    this.reviewType = '',
  });
  final Map transaction;
  final int? departmentId;
  final String stage, reviewType;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final owner in DepartmentHeadQueue.owners(
        transaction,
        departmentId: departmentId,
        stage: stage,
        reviewType: reviewType,
      ))
        if (DepartmentHeadQueue.info(owner) != null) ...[
          if (transaction['execution_mode'] == 'parallel')
            Text(
              'فرع ${owner['department_name'] ?? owner['id']}',
              style: const TextStyle(fontSize: 11),
            ),
          DepartmentHeadQueueIndicator(DepartmentHeadQueue.info(owner)),
        ],
    ],
  );
}
