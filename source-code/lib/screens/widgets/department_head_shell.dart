import '../../core/theme/geometric_background.dart';
import 'package:flutter/material.dart';

import '../../core/theme/department_head_theme.dart';

/// القالب البصري المشترك للأدوار. محتوى كل صفحة يمر عبر child.
class DepartmentHeadShell extends StatelessWidget {
  const DepartmentHeadShell({
    super.key,
    required this.roleName,
    required this.navigationItems,
    required this.selectedItem,
    required this.child,
    this.topBarContent,
    this.roleSubtitle,
    this.userName,
    this.onNotifications,
    this.unreadCount = 0,
  });

  final String roleName;
  final List<DepartmentHeadNavItem> navigationItems;
  final String selectedItem;
  final Widget child;
  final Widget? topBarContent;
  final String? roleSubtitle;
  final String? userName;
  final VoidCallback? onNotifications;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final showPermanentSidebar = screenWidth >= 1100;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: showPermanentSidebar
            ? null
            : Drawer(
                width: screenWidth < 500 ? screenWidth * 0.85 : 320,
                backgroundColor: DepartmentHeadColors.forestDeep,
                surfaceTintColor: Colors.transparent,
                clipBehavior: Clip.antiAlias,
                child: _Sidebar(
                  roleName: roleName,
                  items: navigationItems,
                  selectedItem: selectedItem,
                  isDrawer: true,
                ),
              ),
        body: Row(
          children: [
            if (showPermanentSidebar)
              SizedBox(
                width: 320,
                child: _Sidebar(
                  roleName: roleName,
                  items: navigationItems,
                  selectedItem: selectedItem,
                  isDrawer: false,
                ),
              ),

            Expanded(
              child: Column(
                children: [
                  _TopBar(
                    roleName: roleName,
                    content: topBarContent,
                    roleSubtitle: roleSubtitle,
                    userName: userName,
                    showMenuButton: !showPermanentSidebar,
                    onNotifications: onNotifications,
                    unreadCount: unreadCount,
                  ),
                  Expanded(child: GeometricBackground(child: child)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DepartmentHeadNavItem {
  const DepartmentHeadNavItem({
    required this.label,
    required this.icon,
    this.onTap,
  });
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.roleName,
    required this.items,
    required this.selectedItem,
    required this.isDrawer,
  });
  final String roleName;
  final List<DepartmentHeadNavItem> items;
  final String selectedItem;
  final bool isDrawer;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [DepartmentHeadColors.forestDeep, DepartmentHeadColors.forest],
      ),
      border: Border(left: BorderSide(color: Color(0x33B9A779))),
    ),
    child: GeometricBackground(
      dark: true,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 26, 22, 30),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: DepartmentHeadColors.forestDeep,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0x80B9A779)),
                  ),
                  padding: const EdgeInsets.all(7),
                  child: Image.asset(
                    'assets/branding/logo-dark.png',
                    cacheWidth: 114,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'مسار | MASAR',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                        ),
                      ),
                      Text(
                        'إدارة $roleName',
                        style: const TextStyle(
                          color: DepartmentHeadColors.wheatPale,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isDrawer)
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    tooltip: 'إغلاق القائمة',
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 0, 18, 2),
                    child: Material(
                      color: item.label == selectedItem
                          ? DepartmentHeadColors.forest
                          : Colors.transparent,
                      borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(10),
                      ),
                      child: InkWell(
                        hoverColor: const Color(0x12FFFFFF),
                        focusColor: const Color(0x1FFFFFFF),
                        onTap: () {
                          if (isDrawer) {
                            Navigator.of(context).pop();
                          }
                          item.onTap?.call();
                        },
                        borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(10),
                        ),
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            border: Border(
                              left: BorderSide(
                                color: item.label == selectedItem
                                    ? DepartmentHeadColors.wheat
                                    : Colors.transparent,
                                width: 4,
                              ),
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Row(
                            children: [
                              Icon(item.icon, size: 22, color: Colors.white),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  item.label,
                                  maxLines: 2,
                                  style: TextStyle(
                                    fontSize: 17,
                                    color: Colors.white,
                                    fontWeight: item.label == selectedItem
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: DepartmentHeadColors.forestDeep,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 10,
                        color: DepartmentHeadColors.forestTint,
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'منظومة مسار للمعاملات',
                          style: TextStyle(
                            color: DepartmentHeadColors.wheatPale,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 8, right: 8),
                  child: Text(
                    'الإدارة العامة للتحول الرقمي',
                    style: TextStyle(
                      color: DepartmentHeadColors.wheatPale,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.roleName,
    this.content,
    this.roleSubtitle,
    this.userName,
    required this.showMenuButton,
    this.onNotifications,
    this.unreadCount = 0,
  });

  final String roleName;
  final Widget? content;
  final String? roleSubtitle;
  final String? userName;
  final bool showMenuButton;
  final VoidCallback? onNotifications;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final showFullTopbar = screenWidth >= 850;

    return Container(
      height: 90,
      decoration: const BoxDecoration(
        color: DepartmentHeadColors.canvas,
        border: Border(bottom: BorderSide(color: DepartmentHeadColors.border)),
      ),
      padding: EdgeInsets.symmetric(horizontal: screenWidth < 600 ? 12 : 44),
      child: Row(
        children: [
          if (showMenuButton)
            Builder(
              builder: (context) {
                return IconButton(
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                  icon: const Icon(
                    Icons.menu,
                    color: DepartmentHeadColors.forestDeep,
                  ),
                  tooltip: 'القائمة',
                );
              },
            ),

          if (showFullTopbar) ...[
            const SizedBox(width: 8),
            content ??
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.verified_outlined,
                        size: 20,
                        color: DepartmentHeadColors.forest,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'نظام المعاملات الموحد',
                        style: TextStyle(
                          color: DepartmentHeadColors.forestDeep,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
          ] else
            const Text(
              'مسار',
              style: TextStyle(
                color: DepartmentHeadColors.forestDeep,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),

          const Spacer(),

          IconButton(
            tooltip: 'الإشعارات',
            onPressed: onNotifications,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications_none_outlined,
                  size: 26,
                  color: DepartmentHeadColors.forestDeep,
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 2,
                    top: 0,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: DepartmentHeadColors.umber,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          SizedBox(width: screenWidth < 600 ? 16 : 30),

          if (showFullTopbar) ...[
            Container(width: 1, height: 28, color: DepartmentHeadColors.border),
            const SizedBox(width: 24),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 250),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userName?.trim().isNotEmpty == true ? userName! : roleName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: DepartmentHeadColors.forestDeep,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    roleSubtitle?.trim().isNotEmpty == true
                        ? '$roleName — $roleSubtitle'
                        : roleName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: DepartmentHeadColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
          ],

          const CircleAvatar(
            radius: 21,
            backgroundColor: DepartmentHeadColors.forestDeep,
            child: Icon(Icons.person_outline, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
