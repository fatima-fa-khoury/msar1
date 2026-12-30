import 'package:flutter/material.dart';
import '../../core/theme/geometric_background.dart';
import '../../core/theme/department_head_theme.dart';
import 'department_head_shell.dart';

EdgeInsets departmentHeadPagePadding(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  final horizontal = width < 600
      ? 16.0
      : width < 1200
      ? 24.0
      : 40.0;
  return EdgeInsets.fromLTRB(horizontal, width < 600 ? 24 : 36, horizontal, 40);
}

/// Keeps the same Diab shell available on pushed department-head pages.
class DepartmentHeadShellScope extends InheritedWidget {
  const DepartmentHeadShellScope({
    super.key,
    required super.child,
    required this.items,
    required this.userName,
    required this.department,
    required this.onNotifications,
    required this.unreadCount,
  });
  final List<DepartmentHeadNavItem> items;
  final String userName, department;
  final VoidCallback onNotifications;
  final int unreadCount;

  static DepartmentHeadShellScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DepartmentHeadShellScope>();

  Widget wrap(Widget child) => DepartmentHeadShellScope(
    items: items,
    userName: userName,
    department: department,
    onNotifications: onNotifications,
    unreadCount: unreadCount,
    child: child,
  );

  @override
  bool updateShouldNotify(DepartmentHeadShellScope oldWidget) =>
      items != oldWidget.items ||
      userName != oldWidget.userName ||
      department != oldWidget.department ||
      unreadCount != oldWidget.unreadCount;
}

class DepartmentHeadPage extends StatelessWidget {
  const DepartmentHeadPage({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.navigationLocked = false,
    this.selectedItem = 'معاملات القسم',
    this.bottomBar,
  });
  final String title;
  final Widget child;
  final List<Widget> actions;
  final bool navigationLocked;
  final String selectedItem;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final scope = DepartmentHeadShellScope.maybeOf(context);
    if (scope == null) {
      return Scaffold(
        appBar: AppBar(title: Text(title), actions: actions),
        body: GeometricBackground(child: child),
        bottomNavigationBar: bottomBar,
      );
    }
    return DepartmentHeadShell(
      roleName: 'رئيس القسم',
      roleSubtitle: scope.department,
      userName: scope.userName,
      selectedItem: selectedItem,
      navigationItems: navigationLocked
          ? [
              for (final item in scope.items)
                DepartmentHeadNavItem(label: item.label, icon: item.icon),
            ]
          : scope.items,
      onNotifications: navigationLocked ? null : scope.onNotifications,
      unreadCount: scope.unreadCount,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_forward, size: 18),
                    label: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                ...actions,
              ],
            ),
          ),
          Expanded(child: child),
          ?bottomBar,
        ],
      ),
    );
  }
}

class DepartmentHeadPageHeading extends StatelessWidget {
  const DepartmentHeadPageHeading({
    super.key,
    required this.title,
    required this.subtitle,
  });
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Wrap(
      alignment: WrapAlignment.spaceBetween,
      runAlignment: WrapAlignment.center,
      spacing: 24,
      runSpacing: 16,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('الرئيسية', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_left, size: 17),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 14)),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: DepartmentHeadColors.forestDeep,
                    fontSize: 31,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: DepartmentHeadColors.forestTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.circle,
                        size: 7,
                        color: DepartmentHeadColors.forest,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'بوابة رئيس القسم',
                        style: TextStyle(
                          fontSize: 12,
                          color: DepartmentHeadColors.forest,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth),
              child: Text(subtitle, style: const TextStyle(fontSize: 16)),
            ),
          ],
        ),
        Container(
          constraints: BoxConstraints(maxWidth: constraints.maxWidth),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: DepartmentHeadColors.wheatPale,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.badge_outlined,
                color: DepartmentHeadColors.forest,
                size: 21,
              ),
              SizedBox(width: 10),
              Flexible(
                child: Text(
                  'رئيس القسم – مراجعة المعاملات واعتماد القرارات',
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
