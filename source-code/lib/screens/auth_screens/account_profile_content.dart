import 'package:flutter/material.dart';
import '../../core/theme/department_head_theme.dart';

enum AccountProfileRole {
  departmentHead('رئيس القسم'),
  receptionist('موظف النافذة الواحدة');

  const AccountProfileRole(this.label);
  final String label;

  List<String> get permissions => switch (this) {
    departmentHead => const [
      'استلام معاملات القسم والتكليف التلقائي',
      'مراجعة نتائج موظفي القسم وإعادتها للتصحيح',
      'اعتماد الانتظار والنتائج والقرارات المتاحة',
    ],
    receptionist => const [
      'البحث عن المواطن وتسجيله',
      'إنشاء معاملة وتحديد القسم الأول حسب المسار',
      'استلام النواقص واستئناف المعاملة بانتظار المواطن',
      'الاستعلام عن المعاملات المنجزة وتسليمها للمواطن',
    ],
  };

  List<String> get restrictions => switch (this) {
    departmentHead => const [
      'إنشاء المعاملة وتسليمها للمواطن',
      'استقبال وثائق النواقص واستئناف الانتظار',
      'إدارة المستخدمين ومسارات العمل',
    ],
    receptionist => const [
      'مراجعة نتائج موظفي القسم واعتمادها',
      'اتخاذ قرارات رئيس القسم وإغلاق المعاملة',
      'إدارة المستخدمين ومسارات العمل',
    ],
  };
}

/// Presentation adapted from Diab's employee profile; authorization stays server-side.
class AccountProfileContent extends StatelessWidget {
  const AccountProfileContent({
    super.key,
    required this.user,
    required this.role,
    this.showHeading = true,
  });
  final Map<String, dynamic> user;
  final AccountProfileRole role;
  final bool showHeading;

  static String _value(Object? value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? '—' : text;
  }

  static String _departmentName(Map<String, dynamic> user) {
    final department = user['department'];
    return department is Map ? _value(department['name']) : 'غير مرتبط بالقسم';
  }

  Widget _buildPageHeader(bool isMobile) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      runAlignment: WrapAlignment.center,
      spacing: 20,
      runSpacing: 18,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('الرئيسية'),
                SizedBox(width: 8),
                Icon(Icons.chevron_left, size: 18),
                SizedBox(width: 8),
                Text(
                  'الحساب الشخصي',
                  style: TextStyle(color: DepartmentHeadColors.forest),
                ),
              ],
            ),
            SizedBox(height: 16),
            Text(
              'الحساب الشخصي',
              style: TextStyle(
                color: DepartmentHeadColors.forestDeep,
                fontSize: 32,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'بيانات الحساب الوظيفي ونطاق الصلاحيات التشغيلية المعتمدة.',
              style: TextStyle(fontSize: 15),
            ),
          ],
        ),
        Container(
          width: isMobile ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: DepartmentHeadColors.forestTint,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 8, color: DepartmentHeadColors.forest),
              SizedBox(width: 7),
              Text('بوابة ${role.label}', style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWarningBanner() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: DepartmentHeadColors.wheatPale,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: DepartmentHeadColors.forestDeep,
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(Icons.lock_outline, color: Colors.white),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تنبيه إداري ملزم ومقيد',
                  style: TextStyle(
                    color: DepartmentHeadColors.forestDeep,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'هذا الحساب مخصص للعرض التشغيلي وتأدية المهام الإجرائية فقط. تعديل البيانات الشخصية أو تغيير الصلاحيات أو نقل التكليف يتم حصراً بتكليف رسمي من إدارة النظام.',
                  style: TextStyle(fontSize: 14, height: 1.7),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required String title,
    required String value,
    required String description,
    required IconData icon,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: DepartmentHeadColors.wheatPale,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: DepartmentHeadColors.forestDeep),
              const SizedBox(width: 7),
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor ?? DepartmentHeadColors.forestDeep,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: DepartmentHeadColors.muted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInformation({
    required bool isMobile,
    required double availableWidth,
    required Map<String, dynamic> profile,
  }) {
    int columns = 3;

    if (isMobile) {
      columns = 1;
    } else if (availableWidth < 950) {
      columns = 2;
    }

    return Container(
      padding: EdgeInsets.all(isMobile ? 18 : 26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DepartmentHeadColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(
                Icons.badge_outlined,
                color: DepartmentHeadColors.forestDeep,
                size: 28,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'بيانات الحساب الوظيفي الأساسية',
                      style: TextStyle(
                        color: DepartmentHeadColors.forestDeep,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'المعلومات المعتمدة ضمن قاعدة البيانات المركزية.',
                      style: TextStyle(
                        color: DepartmentHeadColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.verified_user_outlined,
                color: DepartmentHeadColors.forest,
              ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final tileWidth =
                  (constraints.maxWidth - 14 * (columns - 1)) / columns;
              return Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  for (final tile in <Widget>[
                    _buildInfoTile(
                      title: 'الاسم الكامل',
                      value: _value(profile['name']),
                      description: 'مسجل ضمن الهوية الوظيفية المعتمدة',
                      icon: Icons.person_outline,
                    ),
                    _buildInfoTile(
                      title: 'الرقم الوظيفي',
                      value: _value(profile['employee_number']),
                      description: 'المعرف الرسمي الموحد للموظف',
                      icon: Icons.tag,
                    ),
                    _buildInfoTile(
                      title: 'الدور الإداري',
                      value: role.label,
                      description: 'الدور المعتمد لجلسة العمل الحالية',
                      icon: Icons.admin_panel_settings_outlined,
                      valueColor: DepartmentHeadColors.forest,
                    ),
                    _buildInfoTile(
                      title: 'القسم الحالي',
                      value: _departmentName(profile),
                      description: 'مستمد من قرار التكليف الحالي',
                      icon: Icons.business_outlined,
                    ),
                    _buildInfoTile(
                      title: 'البريد الوظيفي',
                      value: _value(profile['email']),
                      description: 'البريد الحكومي الرسمي الداخلي',
                      icon: Icons.alternate_email,
                    ),
                    _buildInfoTile(
                      title: 'حالة الحساب',
                      value: (profile['is_active'] == true)
                          ? 'نشط ومعتمد'
                          : 'غير نشط',
                      description: 'تتم مزامنة الحالة من خادم الأنظمة',
                      icon: Icons.sync_alt,
                      valueColor: (profile['is_active'] == true)
                          ? DepartmentHeadColors.forest
                          : Colors.red,
                    ),
                  ])
                    SizedBox(width: tileWidth, child: tile),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRulesCard({
    required String title,
    required String description,
    required List<String> items,
    required bool allowed,
  }) {
    final background = allowed
        ? DepartmentHeadColors.wheatPale
        : DepartmentHeadColors.umberTint;

    final color = allowed
        ? DepartmentHeadColors.forest
        : DepartmentHeadColors.umber;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DepartmentHeadColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: allowed
                      ? DepartmentHeadColors.forestTint
                      : DepartmentHeadColors.umberTint,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  allowed
                      ? Icons.assignment_turned_in_outlined
                      : Icons.block_outlined,
                  color: color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: DepartmentHeadColors.forestDeep,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: DepartmentHeadColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          for (final item in items)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    allowed
                        ? Icons.check_circle_outline
                        : Icons.remove_circle_outline,
                    color: color,
                    size: 21,
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        color: DepartmentHeadColors.forestDeep,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              allowed
                  ? 'إتاحة الإجراءات حسب حالة المعاملة وصلاحيات الخادم'
                  : 'تنفّذ هذه المهام من الأدوار المختصة',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: DepartmentHeadTheme.light,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final permissionsCard = _buildRulesCard(
          title: role == AccountProfileRole.departmentHead
              ? 'صلاحيات رئيس القسم'
              : 'نطاق الصلاحيات التشغيلية المعتمدة',
          description: 'المهام المرتبطة بدور ${role.label}',
          items: role.permissions,
          allowed: true,
        );
        final restrictionsCard = _buildRulesCard(
          title: 'إجراءات خارج نطاق الحساب',
          description: 'المهام التي تتطلب دوراً آخر',
          items: role.restrictions,
          allowed: false,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showHeading) ...[
              _buildPageHeader(isMobile),
              const SizedBox(height: 28),
            ],
            _buildWarningBanner(),
            const SizedBox(height: 28),
            _buildBasicInformation(
              isMobile: isMobile,
              availableWidth: constraints.maxWidth,
              profile: user,
            ),
            const SizedBox(height: 28),
            if (constraints.maxWidth < 950)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  permissionsCard,
                  const SizedBox(height: 22),
                  restrictionsCard,
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: permissionsCard),
                  const SizedBox(width: 24),
                  Expanded(child: restrictionsCard),
                ],
              ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: DepartmentHeadColors.wheatPale,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'منظومة الحوكمة المؤسسية وتوزيع المسؤوليات — الإدارة العامة للتحول الرقمي',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: DepartmentHeadColors.forestDeep,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
