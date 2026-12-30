import '../widgets/department_head_page.dart';
import 'package:flutter/material.dart';
import '../../features/department_head/department_head_service.dart';
import '../widgets/department_head_card.dart';
import '../widgets/department_head_ui.dart';
import '../../core/theme/department_head_theme.dart';

class DepartmentHeadDecisionScreen extends StatefulWidget {
  const DepartmentHeadDecisionScreen({
    super.key,
    required this.service,
    required this.transaction,
    required this.action,
    required this.title,
    this.parallelBranch = false,
    this.requirements = const [],
  });
  final DepartmentHeadService service;
  final Map<String, dynamic> transaction;
  final String action, title;
  final bool parallelBranch;
  final List requirements;
  @override
  State<DepartmentHeadDecisionScreen> createState() =>
      _DepartmentHeadDecisionScreenState();
}

class _DepartmentHeadDecisionScreenState
    extends State<DepartmentHeadDecisionScreen> {
  final form = GlobalKey<FormState>();
  final reason = TextEditingController();
  List departments = [], reasons = [];
  String? department, rejection, rejectionRequirement;
  bool finish = false, loading = true;
  String? error;
  bool get manual =>
      widget.action == 'approve_stage' &&
      widget.transaction['routing_mode'] == 'manual' &&
      widget.transaction['execution_mode'] != 'parallel' &&
      !widget.parallelBranch;
  bool get reasonRequired =>
      widget.action != 'approve_stage' &&
      widget.action != 'receive_stage' &&
      widget.action != 'assign';
  bool get review => [
    'approve_closure_request',
    'decline_closure_request',
    'review_exception',
  ].contains(widget.action);
  int get limit =>
      [
        'reject',
        'cancel',
        'delay_explanation',
        'approve_closure_request',
        'decline_closure_request',
        'review_exception',
      ].contains(widget.action)
      ? 2000
      : 10000;
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      if (manual) {
        final r = await widget.service.request(
          '/departments',
          query: {'is_active': '1'},
        );
        departments = r['data'] as List? ?? [];
      }
      if (widget.action == 'reject') {
        final typeId = int.tryParse(
          '${widget.transaction['transaction_type_id']}',
        );
        if (typeId == null) {
          throw const FormatException(
            'نوع المعاملة غير متاح. حدّث تفاصيل المعاملة قبل اختيار سبب الرفض.',
          );
        }
        final r = await widget.service.request(
          '/transaction-types/$typeId/rejection-reasons',
        );
        reasons = (r['data'] as List? ?? [])
            .where(
              (e) =>
                  e['is_active'] == true ||
                  e['is_active'] == 1 ||
                  e['is_active'] == '1',
            )
            .toList();
      }
    } catch (e) {
      error = '$e';
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> confirm() async {
    if (!form.currentState!.validate()) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(
            manual
                ? finish
                      ? 'تأكيد الإنجاز النهائي'
                      : 'تأكيد التحويل للقسم التالي'
                : widget.title,
          ),
          content: Text(
            manual
                ? finish
                      ? 'سيتم إنجاز المعاملة نهائياً دون تحويلها لقسم آخر. هل تريد المتابعة؟'
                      : 'سيتم اعتماد النتيجة وتحويل المعاملة إلى قسم: ${departments.firstWhere((d) => '${d['id']}' == department)['name']}. هل تريد المتابعة؟'
                : ['reject', 'cancel'].contains(widget.action)
                ? 'سيُسجّل هذا القرار في سجل المعاملة. ${widget.transaction['execution_mode'] == 'parallel' ? 'قد يؤثر الإغلاق على المعاملة وفروعها. ' : ''}هل تريد المتابعة؟'
                : 'هل تريد اعتماد هذا الإجراء وإرساله؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('مراجعة البيانات'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('تأكيد الإرسال'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    Navigator.pop(context, <String, dynamic>{
      if (reason.text.trim().isNotEmpty)
        (review ? 'review_reason' : 'reason'): reason.text.trim(),
      if (widget.action == 'reject')
        'rejection_reason_id': int.parse(rejection!),
      if (widget.action == 'reject' && rejectionRequirement != null)
        'rejection_requirement_id': int.parse(rejectionRequirement!),
      if (manual && finish) 'finish': true,
      if (manual && !finish) 'department_id': int.parse(department!),
    });
  }

  @override
  Widget build(BuildContext context) => DepartmentHeadPage(
    title: 'إصدار قرار رئيس القسم',
    actions: const <Widget>[],
    bottomBar: ColoredBox(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 12,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('تراجع'),
              ),
              FilledButton.icon(
                onPressed:
                    loading ||
                        error != null ||
                        (widget.action == 'reject' && reasons.isEmpty)
                    ? null
                    : confirm,
                icon: const Icon(Icons.check_circle_outline),
                label: Text(
                  manual
                      ? finish
                            ? 'اعتماد وإنجاز المعاملة'
                            : 'اعتماد وتحويل للقسم التالي'
                      : 'مراجعة وإرسال القرار',
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: ListView(
          padding: departmentHeadPagePadding(context),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    manual
                        ? finish
                              ? 'اعتماد وإنجاز المعاملة'
                              : 'اعتماد وتحويل للقسم التالي'
                        : widget.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'المعاملة ${widget.transaction['tracking_number'] ?? '—'} • حدّد القرار ثم أكّد الإرسال.',
                  ),
                ],
              ),
            ),
            if (loading) const LinearProgressIndicator(),
            if (error != null)
              DepartmentHeadNotice(
                title: 'تعذّر تحميل خيارات القرار',
                message: error!,
                isError: true,
                onRetry: load,
              ),
            if (!loading && error == null)
              DepartmentHeadCard(
                title: 'بيانات القرار',
                icon: Icons.gavel_outlined,
                child: Form(
                  key: form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (['receive_stage', 'assign'].contains(widget.action))
                        const DepartmentHeadNotice(
                          title: 'تكليف تلقائي وفق الدور',
                          message:
                              'يختار النظام الموظف الفعال وفق حمل العمل وتسلسل التكليفات. لا يلزم اختيار موظف يدوياً.',
                        ),
                      if (manual) ...[
                        const Text(
                          'وجهة المعاملة بعد الاعتماد',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            ChoiceChip(
                              label: const Text('التحويل للقسم التالي'),
                              selected: !finish,
                              onSelected: (_) => setState(() => finish = false),
                            ),
                            ChoiceChip(
                              label: const Text('إنجاز نهائي بدون تحويل'),
                              selected: finish,
                              onSelected: (_) => setState(() => finish = true),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        if (!finish)
                          DropdownButtonFormField<String>(
                            initialValue: department,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              hintText: 'اختر القسم الذي ستُرسل إليه المعاملة',
                              prefixIcon: Icon(Icons.account_tree_outlined),
                              labelText: 'القسم التالي *',
                            ),
                            items: [
                              for (final d in departments)
                                DropdownMenuItem(
                                  value: '${d['id']}',
                                  child: Text('${d['name']}'),
                                ),
                            ],
                            onChanged: (v) => setState(() => department = v),
                            validator: (v) =>
                                v == null ? 'اختر القسم التالي' : null,
                          ),
                        const SizedBox(height: 20),
                      ],
                      if (widget.action == 'reject') ...[
                        if (reasons.isEmpty)
                          DepartmentHeadNotice(
                            title: 'لا توجد أسباب رفض فعّالة لهذا النوع',
                            message:
                                'يجب أن يضيف مدير النظام أسباب رفض معتمدة لنوع المعاملة قبل إصدار قرار الرفض.',
                            onRetry: load,
                          ),
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'سبب الرفض المعتمد *',
                          ),
                          items: [
                            for (final r in reasons)
                              DropdownMenuItem(
                                value: '${r['id']}',
                                child: Text(
                                  '${r['label'] ?? r['name'] ?? r['reason'] ?? r['title'] ?? r['id']}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (v) => rejection = v,
                          validator: (v) =>
                              v == null ? 'اختر سبباً فعالاً للرفض' : null,
                        ),
                        const SizedBox(height: 20),
                        if (widget.requirements.isNotEmpty) ...[
                          DropdownButtonFormField<String>(
                            initialValue: '',
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'الوثيقة المرتبطة بالرفض (اختياري)',
                            ),
                            items: [
                              const DropdownMenuItem(
                                value: '',
                                child: Text('بدون ربط بوثيقة'),
                              ),
                              for (final requirement in widget.requirements)
                                DropdownMenuItem(
                                  value: '${requirement['id']}',
                                  child: Text(
                                    '${requirement['name'] ?? requirement['requirement_name'] ?? requirement['id']}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: (value) => rejectionRequirement =
                                value == null || value.isEmpty ? null : value,
                          ),
                          const SizedBox(height: 20),
                        ],
                      ],
                      TextFormField(
                        controller: reason,
                        maxLines: 5,
                        maxLength: limit,
                        decoration: InputDecoration(
                          labelText: reasonRequired
                              ? 'سبب القرار *'
                              : 'ملاحظات القرار (اختياري)',
                          hintText:
                              'اكتب سبباً واضحاً يساعد على متابعة المعاملة…',
                          alignLabelWithHint: true,
                        ),
                        validator: (v) =>
                            reasonRequired && (v == null || v.trim().isEmpty)
                            ? 'يرجى كتابة السبب'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'سيُحفظ القرار مع اسم منفّذه ضمن سجل حركة المعاملة.',
                        style: TextStyle(
                          fontSize: 12,
                          color: DepartmentHeadColors.muted,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
