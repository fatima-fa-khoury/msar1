import 'package:flutter/material.dart';
import '../../core/theme/department_head_theme.dart';

class DepartmentHeadCard extends StatelessWidget {
  const DepartmentHeadCard({
    super.key,
    required this.child,
    this.title,
    this.icon,
    this.trailing,
    this.highlighted = false,
  });
  final Widget child;
  final String? title;
  final IconData? icon;
  final Widget? trailing;
  final bool highlighted;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 20),
    decoration: BoxDecoration(
      color: highlighted ? DepartmentHeadColors.forestTint : Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: highlighted
            ? DepartmentHeadColors.forest
            : DepartmentHeadColors.border,
      ),
    ),
    padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 600 ? 18 : 26),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) ...[
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: DepartmentHeadColors.forestDeep),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  title!,
                  style: const TextStyle(
                    color: DepartmentHeadColors.forestDeep,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 24),
        ],
        child,
      ],
    ),
  );
}
