
import 'package:flutter/material.dart';

import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/theme/app_theme.dart';

import 'package:msar1/features/auth/profile_service.dart';
import 'package:msar1/features/auth/profile_provider.dart';

import '../widgets/app_shell_responsive.dart';
import '../widgets/app_info_banner.dart';
import '../widgets/reception_navigation.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.apiClient,
    this.userName,
    this.officeName,
  });

  final ApiClient apiClient;
  final String? userName;
  final String? officeName;

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileProvider _provider;

  @override
  void initState() {
    super.initState();

    _provider = ProfileProvider(
      ProfileService(widget.apiClient),
    );

    _provider.loadProfile();
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  void _navigate(ReceptionPage page) {
    if (page == ReceptionPage.profile) return;

    Navigator.of(context).pop(page);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _provider,
      builder: (context, _) {
        return PopScope(
          canPop: !_provider.isLoading,
          child: AppShell(
            roleName: 'موظف النافذة الواحدة',
            userName:
                _provider.user?['name']?.toString() ??
                widget.userName,
            officeName: widget.officeName,
            selectedItem: 'الحساب الشخصي',
            navigationItems:
                receptionNavigationItems((page) {
              if (!_provider.isLoading) {
                _navigate(page);
              }
            }),
            child: _buildBody(),
          ),
        );
      },
    );
  }

  // محتوى الصفحة
  Widget _buildBody() {
    if (_provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.teal,
        ),
      );
    }

    if (_provider.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _provider.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _provider.loadProfile,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }

    final user = _provider.user;

    if (user == null) {
      return const Center(
        child: Text('لا توجد بيانات للحساب.'),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final padding =
            constraints.maxWidth < 600 ? 16.0 : 32.0;

        return SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1300,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(),

                  const SizedBox(height: 32),

                  LayoutBuilder(
                    builder: (context, contentConstraints) {
                      final isWide =
                          contentConstraints.maxWidth >= 850;

                      final accountSection = Column(
                        children: [
                          _buildAccountCard(user),

                          const SizedBox(height: 20),

                          const AppInfoBanner(
                            title: 'سياسة الصلاحيات والأمان',
                            message:
                                'يتم تحديد الدور والصلاحيات '
                                'من قبل مدير النظام.',
                            icon: Icons.security_outlined,
                          ),
                        ],
                      );

                      if (!isWide) {
                        return Column(
                          children: [
                            accountSection,
                            const SizedBox(height: 20),
                            _buildPermissionsCard(),
                          ],
                        );
                      }

                      return Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: accountSection,
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 4,
                            child: _buildPermissionsCard(),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // عنوان الصفحة
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'الرئيسية / الحساب الشخصي',
          style: TextStyle(color: AppColors.teal),
        ),

        const SizedBox(height: 10),

        Text(
          'الحساب الشخصي',
          style: Theme.of(context).textTheme.displaySmall,
        ),

        const SizedBox(height: 8),

        const Text(
          'بيانات حسابك ونطاق الصلاحيات الممنوحة '
          'لك في منظومة مسار.',
          style: TextStyle(color: AppColors.muted),
        ),
      ],
    );
  }

  // بطاقة البيانات الأساسية
  Widget _buildAccountCard(Map<String, dynamic> user) {
    final department = user['department'];

    final departmentName = department is Map
        ? department['name']?.toString() ?? '—'
        : '—';

    final isActive = user['is_active'] == true;

    final roles = user['roles'];

    final roleName =
        roles is List && roles.contains('receptionist')
            ? 'موظف النافذة الواحدة'
            : '—';

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeader(
            title: 'البيانات الأساسية للحساب',
            subtitle:
                'الملف التعريفي والارتباط الوظيفي الحالي',
            icon: Icons.badge_outlined,
          ),

          const SizedBox(height: 24),

          LayoutBuilder(
            builder: (context, constraints) {
              final columns =
                  constraints.maxWidth >= 450 ? 2 : 1;

              final itemWidth = columns == 2
                  ? (constraints.maxWidth - 16) / 2
                  : constraints.maxWidth;

              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: _infoTile(
                      'الاسم الكامل',
                      user['name']?.toString() ?? '—',
                    ),
                  ),

                  SizedBox(
                    width: itemWidth,
                    child: _infoTile(
                      'البريد الإلكتروني',
                      user['email']?.toString() ?? '—',
                    ),
                  ),

                  SizedBox(
                    width: itemWidth,
                    child: _infoTile(
                      'معرّف الحساب',
                      user['id']?.toString() ?? '—',
                    ),
                  ),

                  SizedBox(
                    width: itemWidth,
                    child: _infoTile(
                      'الدور الوظيفي',
                      roleName,
                    ),
                  ),

                  SizedBox(
                    width: itemWidth,
                    child: _infoTile(
                      'القسم',
                      departmentName,
                    ),
                  ),

                  SizedBox(
                    width: itemWidth,
                    child: _infoTile(
                      'نطاق العمل',
                      'النافذة الواحدة',
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          _buildAccountStatus(isActive),
        ],
      ),
    );
  }

  // عنصر بيانات الحساب
  Widget _infoTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 8),

          SelectableText(
            value,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // حالة الحساب
  Widget _buildAccountStatus(bool isActive) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'حالة الحساب',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  isActive
                      ? 'الحساب مخوّل لاستقبال طلبات '
                        'المواطنين وتسجيل المعاملات.'
                      : 'الحساب غير فعال.',
                  style: const TextStyle(
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.mint
                  : AppColors.border,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.circle,
                  size: 9,
                  color: isActive
                      ? AppColors.teal
                      : AppColors.muted,
                ),
                const SizedBox(width: 6),
                Text(
                  isActive ? 'نشط' : 'غير نشط',
                  style: TextStyle(
                    color: isActive
                        ? AppColors.teal
                        : AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // بطاقة نطاق الصلاحيات
  Widget _buildPermissionsCard() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeader(
            title: 'نطاق الصلاحيات',
            subtitle:
                'المهام المعتمدة المتاحة لموظف النافذة الواحدة',
            icon: Icons.fact_check_outlined,
            highlighted: true,
          ),

          const SizedBox(height: 20),

          const Text(
            'تغطي صلاحياتك العمليات الإجرائية الخاصة '
            'باستقبال المراجعين وتسجيل المعاملات '
            'واستكمال النواقص وتسليم المعاملات المنجزة.',
            style: TextStyle(
              color: AppColors.muted,
              height: 1.7,
            ),
          ),

          const SizedBox(height: 20),

          _permissionTile(
            icon: Icons.person_search_outlined,
            title: 'البحث عن المواطن وتسجيله',
            description:
                'الاستعلام عن الرقم الوطني وإضافة '
                'السجلات غير المسجلة مسبقاً.',
          ),

          _permissionTile(
            icon: Icons.post_add_outlined,
            title: 'إنشاء معاملة وتحديد القسم الأول',
            description:
                'فتح ملف معاملة جديدة وتحديد القسم '
                'المختص عند استخدام المسار اليدوي.',
          ),

          _permissionTile(
            icon: Icons.assignment_return_outlined,
            title: 'متابعة المعاملات بانتظار المواطن',
            description:
                'استلام النواقص من المواطن وإعادة '
                'المعاملة إلى رئيس القسم.',
          ),

          _permissionTile(
            icon: Icons.task_alt_outlined,
            title: 'الاستعلام عن المعاملات المنجزة وتسليمها',
            description:
                'التحقق من إنجاز المعاملة وتأكيد '
                'تسليمها للمواطن.',
          ),

          const SizedBox(height: 8),

          const AppInfoBanner(
            title: 'نطاق الوصول',
            message:
                'الصلاحيات مقيدة بدور النافذة الواحدة.',
            icon: Icons.shield_outlined,
          ),
        ],
      ),
    );
  }

  // عنصر صلاحية
  Widget _permissionTile({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.teal,
            size: 24,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.muted,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // عنوان القسم
  Widget _sectionHeader({
    required String title,
    required String subtitle,
    required IconData icon,
    bool highlighted = false,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: highlighted
                ? AppColors.mint
                : AppColors.paleBlue,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: highlighted
                ? AppColors.teal
                : AppColors.navy,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context)
                    .textTheme.titleLarge,
              ),

              const SizedBox(height: 4),

              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // الشكل المشترك للبطاقات
  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: child,
    );
  }
}
