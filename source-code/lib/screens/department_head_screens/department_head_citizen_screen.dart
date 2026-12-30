import 'package:flutter/material.dart';
import '../../features/department_head/department_head_service.dart';
import '../widgets/department_head_card.dart';
import '../widgets/department_head_page.dart';
import '../widgets/department_head_pagination.dart';
import '../widgets/department_head_section_header.dart';
import '../widgets/department_head_transactions_table.dart';
import '../widgets/department_head_ui.dart';

class DepartmentHeadCitizenScreen extends StatefulWidget {
  const DepartmentHeadCitizenScreen({
    super.key,
    required this.service,
    required this.id,
    required this.onOpenTransaction,
  });
  final DepartmentHeadService service;
  final dynamic id;
  final Future<void> Function(dynamic) onOpenTransaction;
  @override
  State<DepartmentHeadCitizenScreen> createState() =>
      _DepartmentHeadCitizenScreenState();
}

class _DepartmentHeadCitizenScreenState
    extends State<DepartmentHeadCitizenScreen> {
  Map<String, dynamic> citizen = {}, transactions = {};
  bool busy = false;
  String? error;
  int page = 1;
  @override
  void initState() {
    super.initState();
    widget.service.addListener(clear);
    load();
  }

  void clear() {
    if (mounted) {
      setState(() {
        citizen = {};
        transactions = {};
      });
    }
  }

  @override
  void dispose() {
    widget.service.removeListener(clear);
    super.dispose();
  }

  Future<void> load() async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final result = await Future.wait([
        widget.service.request('/citizens/${widget.id}'),
        widget.service.request(
          '/citizens/${widget.id}/transactions',
          query: {'page': '$page'},
        ),
      ]);
      if (mounted) {
        setState(() {
          citizen = Map<String, dynamic>.from(result[0]['data'] as Map);
          final history = result[1];
          final pagination = history['pagination'] as Map? ?? {};
          transactions = {
            'data': [
              for (final row in history['transactions'] as List? ?? [])
                {
                  ...Map<String, dynamic>.from(row as Map),
                  'citizen_name': citizen['full_name'],
                },
            ],
            'last_page': pagination['last_page'] ?? 1,
          };
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = '$e';
          citizen = {};
          transactions = {};
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => DepartmentHeadPage(
    title: 'ملف المواطن',
    selectedItem: 'المواطنون',
    child: ListView(
      padding: departmentHeadPagePadding(context),
      children: [
        const DepartmentHeadSectionHeader(
          title: 'ملف المواطن ومعاملاته',
          subtitle: 'البيانات والمعاملات التي يسمح لك الخادم بالاطلاع عليها.',
        ),
        if (busy) const LinearProgressIndicator(),
        if (error != null)
          DepartmentHeadNotice(
            title: 'تعذّر تحميل الملف',
            message: error!,
            isError: true,
            onRetry: load,
          ),
        if (citizen.isNotEmpty)
          DepartmentHeadCard(
            title: '${citizen['full_name'] ?? 'بيانات المواطن'}',
            icon: Icons.person_outline,
            child: DepartmentHeadFields(
              {
                'رقم الهاتف': citizen['phone'],
                'الرقم الوطني المحجوب': citizen['national_id'],
                'تاريخ التسجيل': headDate(citizen['created_at']),
              },
              ltrKeys: const {'رقم الهاتف', 'الرقم الوطني المحجوب'},
            ),
          ),
        if (!busy &&
            error == null &&
            (transactions['data'] as List? ?? []).isEmpty)
          const DepartmentHeadEmpty(
            title: 'لا توجد معاملات متاحة',
            icon: Icons.folder_outlined,
          ),
        if ((transactions['data'] as List? ?? []).isNotEmpty)
          DepartmentHeadTransactionsTable(
            rows: transactions['data'] as List,
            busy: busy,
            onOpen: (row) async {
              await widget.onOpenTransaction(row['id']);
              if (mounted) load();
            },
          ),
        DepartmentHeadPagination(
          page: page,
          lastPage: transactions['last_page'] as int? ?? 1,
          busy: busy,
          onPage: (value) {
            page = value;
            load();
          },
        ),
      ],
    ),
  );
}
