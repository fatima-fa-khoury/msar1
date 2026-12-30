import 'package:flutter/material.dart';
import 'department_head_card.dart';
import 'department_head_ui.dart';

class DepartmentHeadDeadlineCard extends StatelessWidget {
  const DepartmentHeadDeadlineCard({
    super.key,
    required this.owner,
    this.onExplain,
    this.locked = false,
  });
  final Map owner;
  final VoidCallback? onExplain;
  final bool locked;

  String duration(dynamic seconds) {
    if (seconds is! num) return '—';
    final minutes = seconds > 0 ? (seconds / 60).floor() : 0;
    if (minutes >= 1440) {
      return '${minutes ~/ 1440} يوم و${minutes % 1440 ~/ 60} ساعة';
    }
    return '${minutes ~/ 60} ساعة و${minutes % 60} دقيقة';
  }

  @override
  Widget build(BuildContext context) {
    final deadline = owner['processing_deadline'] as Map? ?? {};
    if (deadline.isEmpty) return const SizedBox.shrink();
    return DepartmentHeadCard(
      title: owner['department_name'] == null
          ? 'وقت المعالجة'
          : 'وقت المعالجة — ${owner['department_name']}',
      icon: Icons.timer_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DepartmentHeadFields({
            'الموعد المستهدف': headDate(deadline['deadline_at']),
            'حالة الوقت': deadline['is_paused'] == true
                ? 'متوقف أثناء انتظار المواطن'
                : deadline['is_overdue'] == true
                ? 'متأخرة'
                : 'ضمن المهلة',
            'مدة المعالجة الفعلية': duration(
              deadline['active_elapsed_seconds'],
            ),
            'مدة انتظار المواطن': duration(deadline['waiting_seconds']),
            'الوقت المتبقي': duration(deadline['remaining_seconds']),
            'مدة التأخير': duration(deadline['overdue_seconds']),
          }),
          if (onExplain != null) ...[
            const SizedBox(height: 20),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: locked ? null : onExplain,
                icon: const Icon(Icons.edit_note),
                label: const Text('توضيح سبب التأخير'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
