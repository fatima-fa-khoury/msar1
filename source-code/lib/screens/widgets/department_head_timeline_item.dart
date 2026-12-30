import 'package:flutter/material.dart';
import '../../core/theme/department_head_theme.dart';

class DepartmentHeadTimelineItem extends StatelessWidget {
  const DepartmentHeadTimelineItem({
    super.key,
    required this.title,
    required this.description,
    this.completed = true,
  });
  final String title, description;
  final bool completed;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            completed ? Icons.check_circle : Icons.radio_button_unchecked,
            color: completed
                ? DepartmentHeadColors.forest
                : DepartmentHeadColors.muted,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: DepartmentHeadColors.forestDeep,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: DepartmentHeadColors.muted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
