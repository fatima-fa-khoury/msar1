//Widget البحث العام
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:msar1/core/theme/app_theme.dart';

import 'app_form_widgets.dart';

class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    super.key,
    required this.controller,
    required this.hint,
    required this.onSearch,
    this.label = 'البحث',
    this.isBusy = false,
    this.onChanged,
    this.keyboardType,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final String hint;
  final String label;
  final VoidCallback onSearch;
  final bool isBusy;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      enabled: !isBusy,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: (_) {
        if (!isBusy) onSearch();
      },
      decoration: appFormDecoration(
        label: label,
        hint: hint,
      ).copyWith(
        prefixIcon: const Icon(
          Icons.search,
          color: AppColors.muted,
        ),
      ),
    );

    final button = FilledButton.icon(
      onPressed: isBusy ? null : onSearch,
      icon: const Icon(Icons.search),
      label: const Text('بحث'),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.navy,
        minimumSize: const Size(135, 52),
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
            const SizedBox(width: 16),
            button,
          ],
        );
      },
    );
  }
}
