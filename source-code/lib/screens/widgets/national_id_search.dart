
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:msar1/core/theme/app_theme.dart';

import 'app_form_widgets.dart';

class NationalIdSearch extends StatelessWidget {
  const NationalIdSearch({
    super.key,
    required this.controller,
    required this.onSearch,
    this.onChanged,
    this.isBusy = false,
  });

  final TextEditingController controller;
  final VoidCallback onSearch;
  final ValueChanged<String>? onChanged;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      enabled: !isBusy,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.search,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(11),
      ],
      onChanged: onChanged,
      onSubmitted: (_) {
        if (!isBusy) onSearch();
      },
      decoration: appFormDecoration(
        label: 'الرقم الوطني *',
        hint: 'أدخل الرقم الوطني للمواطن (11 خانة)',
      ).copyWith(
        prefixIcon: const Icon(
          Icons.badge_outlined,
          color: AppColors.muted,
        ),
      ),
    );

    final button = FilledButton.icon(
      onPressed: isBusy ? null : onSearch,
      icon: const Icon(Icons.search),
      label: Text(isBusy ? 'جارٍ التنفيذ...' : 'بحث'),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.navy,
        minimumSize: const Size(140, 52),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 550) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              field,
              const SizedBox(height: 12),
              button,
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: field),
            const SizedBox(width: 12),
            button,
          ],
        );
      },
    );
  }
}
