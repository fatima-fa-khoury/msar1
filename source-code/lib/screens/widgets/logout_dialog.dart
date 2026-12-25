
import 'package:flutter/material.dart';
import 'package:msar1/core/theme/app_theme.dart';

Future<bool> showLogoutDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          icon: const Icon(
            Icons.logout_outlined,
            color: AppColors.navy,
            size: 32,
          ),
          title: const Text(
            'تسجيل الخروج',
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'هل أنت متأكد من رغبتك في تسجيل الخروج؟',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            OutlinedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('تسجيل الخروج'),
            ),
          ],
        ),
      );
    },
  );

  return confirmed ?? false;
}
