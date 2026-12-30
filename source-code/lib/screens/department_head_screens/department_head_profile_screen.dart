import 'package:flutter/material.dart';
import '../../features/auth/profile_provider.dart';
import '../../features/department_head/department_head_service.dart';
import '../auth_screens/account_profile_content.dart';
import '../auth_screens/account_profile_panel.dart';

class DepartmentHeadProfileScreen extends StatefulWidget {
  const DepartmentHeadProfileScreen({
    super.key,
    required this.user,
    this.service,
  });
  final Map<String, dynamic> user;
  final DepartmentHeadService? service;

  @override
  State<DepartmentHeadProfileScreen> createState() =>
      _DepartmentHeadProfileScreenState();
}

class _DepartmentHeadProfileScreenState
    extends State<DepartmentHeadProfileScreen> {
  late final ProfileProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = ProfileProvider.fromLoader(() async {
      final response = await widget.service!.request('/auth/me');
      final user = response['user'];
      if (user is! Map<String, dynamic>) {
        throw const FormatException('تعذّرت قراءة بيانات الحساب.');
      }
      return user;
    }, initialUser: widget.user);
    if (widget.service != null) _provider.loadProfile();
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.service == null
      ? AccountProfileContent(
          user: widget.user,
          role: AccountProfileRole.departmentHead,
          showHeading: false,
        )
      : AccountProfilePanel(
          provider: _provider,
          role: AccountProfileRole.departmentHead,
          showHeading: false,
        );
}
