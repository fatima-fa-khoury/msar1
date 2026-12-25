//Widget الجدول المتجاوب


import 'package:flutter/material.dart';
import 'package:msar1/core/theme/app_theme.dart';

class ResponsiveResultsTable extends StatelessWidget {
  const ResponsiveResultsTable({
    super.key,
    required this.headers,
    required this.rows,
    required this.emptyTitle,
    required this.emptyMessage,
    this.emptyIcon = Icons.inventory_2_outlined,
  });

  final List<String> headers;
  final List<List<Widget>> rows;

  final String emptyTitle;
  final String emptyMessage;
  final IconData emptyIcon;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth >= 850;

        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (desktop) _buildTable(),

              if (rows.isEmpty)
                _buildEmpty(context)
              else if (!desktop)
                for (final row in rows)
                  _buildMobileRow(row),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTable() {
    return Table(
      defaultVerticalAlignment:
          TableCellVerticalAlignment.middle,
      border: const TableBorder(
        horizontalInside: BorderSide(
          color: AppColors.border,
        ),
      ),
      children: [
        TableRow(
          decoration: const BoxDecoration(
            color: AppColors.paleBlue,
          ),
          children: headers.map((header) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                header,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            );
          }).toList(),
        ),

        for (final row in rows)
          TableRow(
            children: row.map((cell) {
              return Padding(
                padding: const EdgeInsets.all(12),
                child: Center(child: cell),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildMobileRow(List<Widget> row) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < headers.length; i++) ...[
            Text(
              headers[i],
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 5),
            row[i],
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 65,
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.paleBlue,
            child: Icon(
              emptyIcon,
              size: 36,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            emptyTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          Text(
            emptyMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.muted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
