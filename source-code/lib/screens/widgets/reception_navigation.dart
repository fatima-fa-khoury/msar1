import 'package:flutter/material.dart';
import 'app_shell_responsive.dart';

enum ReceptionPage {
  home,
  newTransaction,
  search,
  waiting,
  completed,
  profile,
   logout,
}

List<ShellNavItem> receptionNavigationItems(
  ValueChanged<ReceptionPage> onNavigate,
) {
  const items = [
    (ReceptionPage.home, 'الرئيسية', Icons.home_outlined),
    (ReceptionPage.newTransaction, 'معاملة جديدة', Icons.post_add_outlined),
    (ReceptionPage.search, 'البحث عن مواطن أو معاملة', Icons.search),
    (ReceptionPage.waiting, 'بانتظار المواطن', Icons.schedule_outlined),
    (ReceptionPage.completed, 'المنجزة والاستفسار', Icons.task_alt_outlined),
    (ReceptionPage.profile, 'الحساب الشخصي', Icons.account_circle_outlined),
    (ReceptionPage.logout, 'تسجيل الخروج', Icons.logout_outlined),
  ];

  return items.map((item) {
    return ShellNavItem(
      label: item.$2,
      icon: item.$3,
      onTap: () => onNavigate(item.$1),
    );
  }).toList();
}