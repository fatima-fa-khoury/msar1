import 'package:flutter/material.dart';
import 'package:msar1/core/theme/app_theme.dart';

class AppFormPanel extends StatelessWidget {
  const AppFormPanel({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }
}

InputDecoration appFormDecoration({
  required String label,
  String? hint,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: AppColors.paleBlue,
    hintStyle: const TextStyle(color: AppColors.muted),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: AppColors.teal),
    ),
    contentPadding: const EdgeInsets.all(16),
  );
}/* رح نستخدم AppFormPanel للحاويات البيضاء، وappFormDecoration لتنسيق حقول الإدخال والقوائم بكل الواجهات القادمة، بدل تكرار الألوان والحدود.  */