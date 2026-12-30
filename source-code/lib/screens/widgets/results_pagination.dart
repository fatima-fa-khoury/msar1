import 'package:flutter/material.dart';
import 'department_head_pagination.dart';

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
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      children: [
        DepartmentHeadPagination(
          page: page,
          lastPage: lastPage,
          busy: isBusy,
          onPage: onPageChanged,
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: isBusy ? null : () => onPageChanged(page),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('تحديث النتائج'),
          ),
        ),
      ],
    ),
  );
}
