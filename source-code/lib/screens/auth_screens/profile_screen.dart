import 'package:flutter/material.dart';

import 'package:msar1/core/network/api_client.dart';
import '../../core/theme/department_head_theme.dart';
import 'account_profile_panel.dart';
import 'account_profile_content.dart';

import 'package:msar1/features/auth/profile_service.dart';
import 'package:msar1/features/auth/profile_provider.dart';

import '../widgets/app_shell_responsive.dart';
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
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileProvider _provider;

  @override
  void initState() {
    super.initState();

    _provider = ProfileProvider(ProfileService(widget.apiClient));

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
          child: Theme(
            data: DepartmentHeadTheme.light,
            child: AppShell(
              roleName: 'موظف النافذة الواحدة',
              userName: _provider.user?['name']?.toString() ?? widget.userName,
              officeName: widget.officeName,
              selectedItem: 'الحساب الشخصي',
              navigationItems: receptionNavigationItems((page) {
                if (!_provider.isLoading) {
                  _navigate(page);
                }
              }),
              child: _buildBody(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody() => SingleChildScrollView(
    padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 600 ? 16 : 30),
    child: AccountProfilePanel(
      provider: _provider,
      role: AccountProfileRole.receptionist,
    ),
  );
}
