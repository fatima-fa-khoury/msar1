import 'package:flutter/material.dart';
import 'department_head_ui.dart';
import 'department_head_search_filter_panel.dart';

class DepartmentHeadFilters extends StatefulWidget {
  const DepartmentHeadFilters({
    super.key,
    required this.options,
    required this.initial,
    this.waitingCitizen = false,
  });
  final Map options;
  final Map<String, String> initial;
  final bool waitingCitizen;
  @override
  State<DepartmentHeadFilters> createState() => _DepartmentHeadFiltersState();
}

class _DepartmentHeadFiltersState extends State<DepartmentHeadFilters> {
  late Map<String, String> values = Map.of(widget.initial);
  DateTime? from, to;
  String? error;
  @override
  void initState() {
    super.initState();
    if (widget.waitingCitizen) {
      for (final field in [
        'status',
        'dashboard_bucket',
        'current_stage_status',
        'current_review_type',
      ]) {
        values.remove(field);
      }
    }
    from = DateTime.tryParse(values['from'] ?? '');
    to = DateTime.tryParse(values['to'] ?? '');
  }

  Future<void> date(bool start) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (start ? from : to) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      helpText: start ? 'بداية الفترة' : 'نهاية الفترة',
      cancelText: 'تراجع',
      confirmText: 'اختيار',
    );
    if (picked != null && mounted) {
      setState(() {
        if (start) {
          from = picked;
        } else {
          to = picked;
        }
        error = null;
      });
    }
  }

  String formatted(DateTime? d) => d == null
      ? 'اختيار التاريخ'
      : '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  Widget dropdown(String key, String label, List options) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: DropdownButtonFormField<String>(
      initialValue: values[key] ?? '',
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        const DropdownMenuItem(value: '', child: Text('الكل')),
        for (final o in options)
          DropdownMenuItem(
            value: '${o['id']}',
            child: Text(
              '${o['name'] ?? o['title'] ?? o['id']}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (v) => setState(() {
        if (v == null || v.isEmpty) {
          values.remove(key);
        } else {
          values[key] = v;
        }
      }),
    ),
  );
  void apply() {
    if (from != null && to != null && to!.isBefore(from!)) {
      setState(() => error = 'نهاية الفترة يجب ألّا تسبق بدايتها');
      return;
    }
    if (from != null) values['from'] = formatted(from);
    if (to != null) values['to'] = formatted(to);
    Navigator.pop(context, values);
  }

  @override
  Widget build(BuildContext context) => DepartmentHeadSearchFilterPanel(
    errorMessage: error,
    onReset: () => Navigator.pop(context, <String, String>{}),
    onApply: apply,
    fields: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          initialValue: values['search'] ?? '',
          maxLength: 255,
          textInputAction: TextInputAction.search,
          onFieldSubmitted: (_) => apply(),
          onChanged: (v) {
            if (v.trim().isEmpty) {
              values.remove('search');
            } else {
              values['search'] = v.trim();
            }
          },
          decoration: const InputDecoration(
            labelText: 'البحث عن معاملة',
            hintText: 'رقم المعاملة أو اسم المواطن أو الموضوع',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 18),
        if (!widget.waitingCitizen)
          DropdownButtonFormField<String>(
            initialValue: values['current_stage_status'] ?? '',
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'حالة المرحلة'),
            items: [
              for (final e in {
                '': 'كل الحالات',
                'awaiting_head': 'الوارد للاستلام',
                'with_head': 'لدى رئيس القسم',
                'assigned': 'بانتظار الموظف',
                'working': 'قيد عمل الموظف',
                'under_review': 'بانتظار المراجعة',
                'waiting_citizen': 'بانتظار المواطن',
              }.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) {
              if (v == null || v.isEmpty) {
                values.remove('current_stage_status');
              } else {
                values['current_stage_status'] = v;
              }
            },
          ),
        const SizedBox(height: 18),
        dropdown(
          'transaction_type_id',
          'نوع المعاملة',
          widget.options['transaction_types'] as List? ?? [],
        ),
        dropdown(
          'current_owner_id',
          'صاحب العهدة',
          widget.options['owners'] as List? ?? [],
        ),
        if (!widget.waitingCitizen)
          DropdownButtonFormField<String>(
            initialValue: values['current_review_type'] ?? '',
            decoration: const InputDecoration(labelText: 'نوع المراجعة'),
            items: [
              for (final v in ['', 'result', 'missing_requirements'])
                DropdownMenuItem(
                  value: v,
                  child: Text(v.isEmpty ? 'الكل' : headStatus(v)),
                ),
            ],
            onChanged: (v) => setState(() {
              if (v == null || v.isEmpty) {
                values.remove('current_review_type');
              } else {
                values['current_review_type'] = v;
              }
            }),
          ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            OutlinedButton.icon(
              onPressed: () => date(true),
              icon: const Icon(Icons.date_range_outlined),
              label: Text('من: ${formatted(from)}'),
            ),
            OutlinedButton.icon(
              onPressed: () => date(false),
              icon: const Icon(Icons.date_range_outlined),
              label: Text('إلى: ${formatted(to)}'),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('المعاملات المتأخرة فقط'),
          value: values['overdue'] == '1',
          onChanged: (v) => setState(() {
            if (v) {
              values['overdue'] = '1';
            } else {
              values.remove('overdue');
            }
          }),
        ),
      ],
    ),
  );
}
