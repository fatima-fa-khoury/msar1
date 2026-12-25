
import 'package:flutter/material.dart';
import 'package:msar1/core/theme/app_theme.dart';

class ShellNavItem {
  const ShellNavItem({
    required this.label,
    required this.icon,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
}

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.roleName,
    required this.navigationItems,
    required this.selectedItem,
    required this.child,
    this.userName,
    this.officeName,
    this.topBarContent,
  });

  final String roleName;
  final String? userName;
  final String? officeName;
  final Widget? topBarContent;
  final List<ShellNavItem> navigationItems;
  final String selectedItem;
  final Widget child;

  static const double breakpoint = 1024;
  static const double sidebarWidth = 285;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= breakpoint;

          return Scaffold(
            drawer: isDesktop
                ? null
                : Drawer(
                    width: constraints.maxWidth < 400
                        ? constraints.maxWidth * .86
                        : 320,
                    child: _Sidebar(
                      items: navigationItems,
                      selectedItem: selectedItem,
                      officeName: officeName,
                      inDrawer: true,
                    ),
                  ),
            body: Column(
              children: [
                _TopBar(
                  roleName: roleName,
                  userName: userName,
                  showMenu: !isDesktop,
                  content: topBarContent,
                ),
                Expanded(
                  child: Row(
                    children: [
                      if (isDesktop)
                        SizedBox(
                          width: sidebarWidth,
                          child: _Sidebar(
                            items: navigationItems,
                            selectedItem: selectedItem,
                            officeName: officeName,
                            inDrawer: false,
                          ),
                        ),
                      Expanded(child: child),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.roleName,
    required this.showMenu,
    this.userName,
    this.content,
  });

  final String roleName;
  final String? userName;
  final Widget? content;
  final bool showMenu;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: const Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showDetails = constraints.maxWidth >= 650;

          return Row(
            children: [
              if (showMenu)
                Builder(
                  builder: (context) => IconButton(
                    tooltip: 'فتح القائمة',
                    icon: const Icon(
                      Icons.menu,
                      color: AppColors.navy,
                    ),
                    onPressed: () =>
                        Scaffold.of(context).openDrawer(),
                  ),
                ),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.account_balance_outlined,
                  color: Theme.of(context).colorScheme.surface,
                ),
              ),
              const SizedBox(width: 10),
              if (content != null)
                Flexible(child: content!)
              else
                Flexible(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'مسار | MASAR',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy,
                        ),
                      ),
                      if (showDetails)
                        const Text(
                          'منظومة تتبع المعاملات الحكومية',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
              const Spacer(),
              if (showDetails &&
                  userName != null &&
                  userName!.isNotEmpty) ...[
                Flexible(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        userName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      Text(
                        roleName,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.teal,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
              ],
              CircleAvatar(
                radius: 19,
                backgroundColor: AppColors.navy,
                child: Icon(
                  Icons.person_outline,
                  color: Theme.of(context).colorScheme.surface,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.items,
    required this.selectedItem,
    required this.inDrawer,
    this.officeName,
  });

  final List<ShellNavItem> items;
  final String selectedItem;
  final bool inDrawer;
  final String? officeName;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;

    return ColoredBox(
      color: AppColors.navy,
      child: SafeArea(
        child: Column(
          children: [
            if (inDrawer)
              ListTile(
                title:  Text(
                  'مسار | MASAR',
                  style: TextStyle(
                  //  color: AppColors.navy,
                   color: surface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                trailing: IconButton(
                  tooltip: 'إغلاق القائمة',
                  icon:  Icon(Icons.close, color: surface),
                  onPressed: () =>
                      Navigator.of(context).pop(),
                ),
              ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final selected =
                      item.label == selectedItem;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 5),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.mint
                          : Colors.transparent,

                      borderRadius: BorderRadius.circular(10),
                      border: Border(
                        right: BorderSide(
                          color: selected
                              ? AppColors.teal
                              :Colors.transparent,
                          width: 4,
                        ),
                      ),
                    ),
                    child: ListTile(
                      dense: true,
                      leading: Icon(
                        item.icon,
                       // color: AppColors.navy,
                       color: selected ? AppColors.navy : surface,
                      ),
                      title: Text(
                        item.label,
                        style: TextStyle(
                         // color: AppColors.navy,
                         color: selected ? AppColors.navy : surface,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                      onTap: item.onTap == null
                          ? null
                          : () {
                              if (inDrawer) {
                                Navigator.of(context).pop();
                              }
                              item.onTap!();
                            },
                    ),
                  );
                },
              ),
            ),
            if (officeName != null &&
                officeName!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.paleBlue,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.storefront_outlined,
                        color: AppColors.teal,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          officeName!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}





/*import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// قالب مشترك لواجهات مسار. يوضع في lib/core/widgets/app_shell.dart.
/// على الشاشات الواسعة تظهر القائمة بشكل ثابت، وعلى الشاشات الصغيرة كـ Drawer.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.roleName,
    required this.navigationItems,
    required this.selectedItem,
    required this.child,
    this.topBarContent,
    this.userName,
    this.officeName,
  });

  static const double desktopBreakpoint = 1024;
  static const double sidebarWidth = 286;

  final String roleName;
  final List<ShellNavItem> navigationItems;
  final String selectedItem;
  final Widget child;
  final Widget? topBarContent;
  final String? userName;
  final String? officeName;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= desktopBreakpoint;

          return Scaffold(
            drawer: wide
                ? null
                : Drawer(
                    width: constraints.maxWidth < 400
                        ? constraints.maxWidth * .86
                        : 320,
                    child: _Sidebar(
                      roleName: roleName,
                      items: navigationItems,
                      selectedItem: selectedItem,
                      officeName: officeName,
                      inDrawer: true,
                    ),
                  ),
            body: Column(
              children: [
                _TopBar(
                  roleName: roleName,
                  userName: userName,
                  content: topBarContent,
                  showMenu: !wide,
                ),
                Expanded(
                  child: Row(
                    children: [
                      if (wide)
                        SizedBox(
                          width: sidebarWidth,
                          child: _Sidebar(
                            roleName: roleName,
                            items: navigationItems,
                            selectedItem: selectedItem,
                            officeName: officeName,
                            inDrawer: false,
                          ),
                        ),
                      Expanded(child: child),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ShellNavItem {
  const ShellNavItem({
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
    required this.inDrawer,
    this.officeName,
  });

  final String roleName;
  final List<ShellNavItem> items;
  final String selectedItem;
  final bool inDrawer;
  final String? officeName;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 22),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.account_balance_outlined,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'مسار | MASAR',
                          style: TextStyle(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                        Text(
                          roleName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (inDrawer)
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.navy),
                      tooltip: 'إغلاق القائمة',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final selected = item.label == selectedItem;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Material(
                      color: selected ? AppColors.mint : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      child: ListTile(
                        selected: selected,
                        leading: Icon(item.icon, color: AppColors.navy),
                        title: Text(
                          item.label,
                          style: TextStyle(
                            color: AppColors.navy,
                            fontSize: 14,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        onTap: item.onTap == null
                            ? null
                            : () {
                                if (inDrawer) Navigator.of(context).pop();
                                item.onTap!.call();
                              },
                      ),
                    ),
                  );
                },
              ),
            ),
            if (officeName != null && officeName!.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.paleBlue,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    officeName!,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.roleName,
    required this.showMenu,
    this.userName,
    this.content,
  });

  final String roleName;
  final bool showMenu;
  final String? userName;
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (showMenu)
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu, color: AppColors.navy),
                tooltip: 'فتح القائمة',
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          if (content != null)
            Flexible(child: content!)
          else
            const Text(
              'مسار | MASAR',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
          const Spacer(),
          if (userName != null && userName!.trim().isNotEmpty)
            Flexible(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    userName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    roleName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.teal,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.navy,
            child: Icon(
              Icons.person_outline,
              color: Theme.of(context).colorScheme.surface,
            ),
          ),
        ],
      ),
    );
  }
}*/
