
import 'package:flutter/material.dart';
import 'package:msar1/core/theme/app_theme.dart';
import 'package:msar1/core/models/reception/citizen_model.dart';

import 'app_form_widgets.dart';

class CitizenSummaryCard extends StatelessWidget {
  const CitizenSummaryCard({
    super.key,
    required this.citizen,
    this.action,
  });

  final CitizenModel citizen;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return AppFormPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              const Text(
                'بيانات المواطن المحدد',
                style: TextStyle(
                  color: AppColors.teal,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (action != null) action!,
            ],
          ),
          const Divider(color: AppColors.border),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth >= 600
                  ? (constraints.maxWidth - 32) / 3
                  : constraints.maxWidth;

              return Wrap(
                spacing: 16,
                runSpacing: 20,
                children: [
                  _value(
                    'الاسم الكامل',
                    citizen.fullName,
                    width,
                  ),
                  _value(
                    'الرقم الوطني',
                    citizen.nationalId ?? 'غير متاح',
                    width,
                  ),
                  _value(
                    'رقم الهاتف',
                    citizen.phone,
                    width,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _value(String label, String value, double width) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 6),
          SelectableText(
            value,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
