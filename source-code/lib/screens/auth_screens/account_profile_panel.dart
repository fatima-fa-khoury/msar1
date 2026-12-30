import 'package:flutter/material.dart';
import '../../core/theme/department_head_theme.dart';
import '../../features/auth/profile_provider.dart';
import 'account_profile_content.dart';

/// Both roles use the same loading, retry, refresh and profile presentation.
class AccountProfilePanel extends StatelessWidget {
  const AccountProfilePanel({
    super.key,
    required this.provider,
    required this.role,
    this.showHeading = true,
  });

  final ProfileProvider provider;
  final AccountProfileRole role;
  final bool showHeading;

  @override
  Widget build(BuildContext context) => Theme(
    data: DepartmentHeadTheme.light,
    child: ListenableBuilder(
      listenable: provider,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OutlinedButton.icon(
              onPressed: provider.isLoading ? null : provider.loadProfile,
              icon: const Icon(Icons.refresh),
              label: Text(
                provider.isLoading
                    ? 'جارٍ تحديث الحساب...'
                    : 'تحديث بيانات الحساب',
              ),
            ),
          ),
          if (provider.isLoading) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(minHeight: 3),
          ],
          if (provider.error != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: DepartmentHeadColors.umberTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.error!,
                    style: const TextStyle(color: DepartmentHeadColors.umber),
                  ),
                  TextButton.icon(
                    onPressed: provider.isLoading ? null : provider.loadProfile,
                    icon: const Icon(Icons.refresh),
                    label: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            ),
          ],
          if (provider.user case final user?) ...[
            const SizedBox(height: 20),
            AccountProfileContent(
              user: user,
              role: role,
              showHeading: showHeading,
            ),
          ],
        ],
      ),
    ),
  );
}
