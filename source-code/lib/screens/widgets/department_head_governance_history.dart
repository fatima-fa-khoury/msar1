import 'package:flutter/material.dart';
import 'department_head_card.dart';
import 'department_head_ui.dart';

class DepartmentHeadGovernanceHistory extends StatelessWidget {
  const DepartmentHeadGovernanceHistory({super.key, required this.response});
  final Map response;
  List<Map> rows(String key) => [
    for (final row in response[key] as List? ?? [])
      if (row is Map) row,
  ];

  Widget rejection(Map row) {
    final details = row['rejection_details'];
    if (details is! Map || details.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: DepartmentHeadFields({
        'سبب الرفض المعتمد وقت القرار': details['label'],
        'رمز السبب': details['code'],
        'السند التنظيمي': details['rule_reference'],
        'الوثيقة المرتبطة بالرفض': details['requirement_name'],
      }),
    );
  }

  Widget history(
    String key,
    String title,
    IconData icon,
    Map Function(Map) fields, {
    bool withRejection = false,
  }) {
    final records = rows(key);
    if (records.isEmpty) return const SizedBox.shrink();
    return DepartmentHeadCard(
      title: title,
      icon: icon,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < records.length; index++) ...[
            if (index > 0) const Divider(height: 32),
            if (records[index]['department_name'] != null) ...[
              Text(
                '${records[index]['department_name']}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
            ],
            DepartmentHeadFields(
              Map<String, dynamic>.from(fields(records[index])),
            ),
            if (withRejection) rejection(records[index]),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      history(
        'closure_requests',
        'سجل طلبات الإغلاق',
        Icons.rule_folder_outlined,
        (row) => {
          'نوع الطلب': headStatus(row['action'] ?? row['type'] ?? row['kind']),
          'حالة الطلب': headStatus(row['status']),
          'سبب الموظف': row['reason'],
          'سبب قرار المراجعة': row['review_reason'],
          'تاريخ الطلب': headDate(row['created_at']),
          'تاريخ المراجعة': headDate(row['reviewed_at']),
          'تاريخ حسم الطلب': headDate(row['resolved_at']),
        },
        withRejection: true,
      ),
      history(
        'closures',
        'سجل إغلاق المعاملة',
        Icons.lock_outline,
        (row) => {
          'الحالة': headStatus(row['status']),
          'سبب الإغلاق': row['reason'],
          'تاريخ الإغلاق': headDate(row['closed_at']),
          if (row['reopened_at'] != null)
            'تاريخ إعادة الفتح': headDate(row['reopened_at']),
        },
        withRejection: true,
      ),
      history(
        'processing_deadline_alerts',
        'تنبيهات وتصعيدات التأخير',
        Icons.notification_important_outlined,
        (row) => {
          'مستوى التنبيه': row['level'],
          'مدة المعالجة عند التنبيه': row['active_elapsed_seconds'] is num
              ? '${((row['active_elapsed_seconds'] as num) / 3600).toStringAsFixed(1)} ساعة'
              : '—',
          'عدد المستلمين': (row['recipient_ids'] as List? ?? []).length,
          'تاريخ التنبيه': headDate(row['created_at']),
        },
      ),
    ],
  );
}
