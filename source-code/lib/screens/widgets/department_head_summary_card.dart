import 'package:flutter/material.dart';
import '../../core/theme/department_head_theme.dart';

class DepartmentHeadSummaryCard extends StatelessWidget {
  const DepartmentHeadSummaryCard({
    super.key,
    required this.title,
    required this.icon,
    required this.accent,
    required this.description,
    required this.compact,
    required this.count,
  });
  final String title;
  final IconData icon;
  final Color accent;
  final String description;
  final bool compact;
  final String count;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: compact ? 0 : 205),
    padding: EdgeInsets.all(compact ? 20 : 30),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: DepartmentHeadColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: DepartmentHeadColors.forestDeep,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: DepartmentHeadColors.wheatPale,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: accent, size: 29),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Text(
              count.toString(),
              style: TextStyle(
                color: accent,
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'معاملة',
              style: TextStyle(color: DepartmentHeadColors.muted, fontSize: 14),
            ),
          ],
        ),
        SizedBox(height: compact ? 22 : 28),
        Text(description, style: const TextStyle(fontSize: 14)),
      ],
    ),
  );
}
