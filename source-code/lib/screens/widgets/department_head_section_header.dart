import 'package:flutter/material.dart';
import '../../core/theme/department_head_theme.dart';

/// Same bordered header treatment as Diab's transaction-details screen.
class DepartmentHeadSectionHeader extends StatelessWidget {
  const DepartmentHeadSectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });
  final String title, subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 600;
    final padding = mobile ? 20.0 : 28.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.fromLTRB(padding, padding + 3, padding, padding),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: DepartmentHeadColors.border),
          ),
          foregroundDecoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: DepartmentHeadColors.forestDeep, width: 4),
            ),
          ),
          child: LayoutBuilder(
            builder: (context, c) => Wrap(
              spacing: 24,
              runSpacing: 20,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: c.maxWidth > 700 ? c.maxWidth - 244 : c.maxWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'بوابة رئيس القسم — مراجعة المعاملات والقرارات',
                        style: TextStyle(
                          color: DepartmentHeadColors.forest,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        style: const TextStyle(
                          color: DepartmentHeadColors.forestDeep,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(subtitle, style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
                SizedBox(
                  width: c.maxWidth > 700 ? 220 : c.maxWidth,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: DepartmentHeadColors.wheatPale,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child:
                        trailing ??
                        const Row(
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              color: DepartmentHeadColors.forest,
                              size: 32,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'نطاق الصلاحية',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'رئيس القسم',
                                    style: TextStyle(
                                      color: DepartmentHeadColors.forestDeep,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
