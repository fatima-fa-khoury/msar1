
import 'package:flutter/material.dart';
import 'package:msar1/core/theme/app_theme.dart';

class ResultsPagination extends StatelessWidget {
  const ResultsPagination({
    super.key,
    required this.page,
    required this.lastPage,
    required this.onPageChanged,
    this.isBusy = false,
  });

  final int page;
  final int lastPage;
  final ValueChanged<int> onPageChanged;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          OutlinedButton(
            onPressed: page > 1 && !isBusy
                ? () => onPageChanged(page - 1)
                : null,
            child: const Text('السابق'),
          ),

          Text('$page / $lastPage'),

          OutlinedButton(
            onPressed: page < lastPage && !isBusy
                ? () => onPageChanged(page + 1)
                : null,
            child: const Text('التالي'),
          ),

          IconButton(
            tooltip: 'تحديث النتائج',
            onPressed: isBusy
                ? null
                : () => onPageChanged(page),
            icon: const Icon(
              Icons.refresh,
              color: AppColors.teal,
            ),
          ),
        ],
      ),
    );
  }
}
//التنقل بين الصفحات