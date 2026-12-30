import 'package:flutter/material.dart';
import '../../features/department_head/department_head_push_provider.dart';
import 'department_head_card.dart';
import 'department_head_ui.dart';

class DepartmentHeadPushSettings extends StatelessWidget {
  const DepartmentHeadPushSettings({super.key, required this.provider});
  final DepartmentHeadPushProvider provider;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: provider,
    builder: (context, _) => DepartmentHeadCard(
      title: 'إشعارات الجهاز',
      icon: Icons.notifications_active_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            !provider.available
                ? 'إشعارات الجهاز لم تُفعّل لهذا الإصدار بعد. يمكنك متابعة جميع إشعاراتك من هذه الصفحة.'
                : provider.enabled
                ? 'إشعارات الجهاز مفعّلة لهذا الحساب.'
                : 'فعّل إشعارات الجهاز لتصلك مستجدات معاملاتك.',
          ),
          if (provider.error != null)
            DepartmentHeadNotice(
              title: 'إشعارات الجهاز',
              message: provider.error!,
              isError: true,
            ),
          if (provider.available) ...[
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: provider.busy
                    ? null
                    : provider.enabled
                    ? provider.disable
                    : provider.enable,
                icon: Icon(
                  provider.enabled
                      ? Icons.notifications_off_outlined
                      : Icons.notifications_active_outlined,
                ),
                label: Text(
                  provider.busy
                      ? 'جارٍ التحديث...'
                      : provider.enabled
                      ? 'إيقاف إشعارات الجهاز'
                      : 'تفعيل إشعارات الجهاز',
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
