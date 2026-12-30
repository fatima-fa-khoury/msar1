import 'package:flutter/material.dart';
import '../../core/theme/department_head_theme.dart';
import '../../features/department_head/department_head_directory_provider.dart';
import '../../features/department_head/department_head_service.dart';
import '../widgets/department_head_card.dart';
import '../widgets/department_head_page.dart';
import '../widgets/department_head_pagination.dart';
import '../widgets/department_head_section_header.dart';
import '../widgets/department_head_ui.dart';
import 'department_head_citizen_screen.dart';

class DepartmentHeadDirectoryScreen extends StatefulWidget {
  const DepartmentHeadDirectoryScreen({
    super.key,
    required this.service,
    required this.onOpenTransaction,
    this.departmentId,
  });
  final DepartmentHeadService service;
  final int? departmentId;
  final Future<void> Function(dynamic) onOpenTransaction;
  @override
  State<DepartmentHeadDirectoryScreen> createState() =>
      _DepartmentHeadDirectoryScreenState();
}

class _DepartmentHeadDirectoryScreenState
    extends State<DepartmentHeadDirectoryScreen> {
  late final provider = DepartmentHeadDirectoryProvider(widget.service);
  final search = TextEditingController();
  String field = 'q', appliedTerm = '', appliedField = 'q';
  bool get employees => widget.departmentId != null;
  String get title => employees ? 'موظفو القسم' : 'المواطنون';
  @override
  void initState() {
    super.initState();
    load(1);
  }

  Future<void> load(int page) => employees
      ? provider.employees(
          departmentId: widget.departmentId!,
          requestedPage: page,
          search: appliedTerm,
        )
      : provider.citizens(
          requestedPage: page,
          term: appliedTerm,
          field: appliedField,
        );
  void apply() {
    appliedTerm = search.text;
    appliedField = field;
    load(1);
  }

  Future<void> citizen(Map row) async {
    final scope = DepartmentHeadShellScope.maybeOf(context);
    final screen = DepartmentHeadCitizenScreen(
      service: widget.service,
      id: row['id'],
      onOpenTransaction: widget.onOpenTransaction,
    );
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Theme(
          data: DepartmentHeadTheme.light,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: scope?.wrap(screen) ?? screen,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    search.dispose();
    provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: provider,
    builder: (context, _) => DepartmentHeadPage(
      title: title,
      selectedItem: title,
      child: ListView(
        padding: departmentHeadPagePadding(context),
        children: [
          DepartmentHeadSectionHeader(
            title: title,
            subtitle: employees
                ? 'موظفو قسمك الفعّالون وبيانات التواصل الوظيفي.'
                : 'ابحث عن المواطن وافتح معاملاته المتاحة ضمن صلاحيات قسمك.',
          ),
          DepartmentHeadCard(
            title: 'البحث والتصفية',
            icon: Icons.search,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!employees) ...[
                  DropdownButtonFormField<String>(
                    initialValue: field,
                    decoration: const InputDecoration(
                      labelText: 'البحث بواسطة',
                    ),
                    items: const [
                      DropdownMenuItem(value: 'q', child: Text('اسم المواطن')),
                      DropdownMenuItem(
                        value: 'phone',
                        child: Text('رقم الهاتف'),
                      ),
                      DropdownMenuItem(
                        value: 'national_id',
                        child: Text('الرقم الوطني'),
                      ),
                    ],
                    onChanged: provider.busy
                        ? null
                        : (v) => setState(() {
                            field = v!;
                            search.clear();
                          }),
                  ),
                  const SizedBox(height: 18),
                ],
                TextField(
                  controller: search,
                  enabled: !provider.busy,
                  maxLength: field == 'national_id' ? 11 : 255,
                  keyboardType: field == 'q'
                      ? TextInputType.text
                      : TextInputType.phone,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => apply(),
                  decoration: InputDecoration(
                    labelText: employees
                        ? 'الاسم أو البريد أو الرقم الوظيفي'
                        : 'عبارة البحث',
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton.icon(
                      onPressed: provider.busy ? null : apply,
                      icon: const Icon(Icons.search),
                      label: const Text('بحث'),
                    ),
                    OutlinedButton(
                      onPressed: provider.busy
                          ? null
                          : () {
                              search.clear();
                              appliedTerm = '';
                              load(1);
                            },
                      child: const Text('مسح البحث'),
                    ),
                    TextButton.icon(
                      onPressed: provider.busy
                          ? null
                          : () => load(provider.page),
                      icon: const Icon(Icons.refresh),
                      label: const Text('تحديث'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (provider.busy) const LinearProgressIndicator(),
          if (provider.error != null)
            DepartmentHeadNotice(
              title: 'تعذّر تحميل القائمة',
              message: provider.error!,
              isError: true,
              onRetry: () => load(provider.page),
            ),
          if (provider.limitedSearch)
            const DepartmentHeadNotice(
              title: 'نتائج البحث',
              message:
                  'نعرض أول 10 نتائج. حدّد البحث أكثر للوصول إلى المواطن المطلوب.',
            ),
          if (!provider.busy && provider.error == null && provider.rows.isEmpty)
            DepartmentHeadEmpty(
              title: employees
                  ? 'لا يوجد موظفون مطابقون'
                  : 'لا يوجد مواطنون مطابقون',
              icon: Icons.people_outline,
            ),
          for (final row in provider.rows)
            DepartmentHeadCard(
              title: '${row[employees ? 'name' : 'full_name'] ?? '—'}',
              icon: employees ? Icons.badge_outlined : Icons.person_outline,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DepartmentHeadFields(
                    ltrKeys: const {
                      'رقم الهاتف',
                      'الرقم الوطني المحجوب',
                      'الرقم الوظيفي',
                      'البريد الإلكتروني',
                    },
                    employees
                        ? {
                            'الرقم الوظيفي': row['employee_number'],
                            'البريد الإلكتروني': row['email'],
                            'القسم': (row['department'] as Map?)?['name'],
                            'حالة الحساب':
                                row['is_active'] == true ||
                                    row['is_active'] == 1
                                ? 'فعّال'
                                : 'غير فعّال',
                          }
                        : {
                            'رقم الهاتف': row['phone'],
                            'الرقم الوطني المحجوب': row['national_id'],
                          },
                  ),
                  if (!employees) ...[
                    const SizedBox(height: 18),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: FilledButton(
                        onPressed: provider.busy ? null : () => citizen(row),
                        child: const Text('ملف المواطن ومعاملاته'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          DepartmentHeadPagination(
            page: provider.page,
            lastPage: provider.lastPage,
            total: provider.total,
            itemCount: provider.rows.length,
            itemLabel: employees ? 'موظف' : 'مواطن',
            busy: provider.busy,
            onPage: load,
          ),
        ],
      ),
    ),
  );
}
