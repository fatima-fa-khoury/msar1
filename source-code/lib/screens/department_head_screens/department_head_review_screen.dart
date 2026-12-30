import '../../core/models/department_head/department_head_queue.dart';
import 'package:flutter/material.dart';
import '../../core/models/department_head/review_choice_model.dart';
import '../../core/theme/department_head_theme.dart';
import '../widgets/department_head_page.dart';
import '../widgets/department_head_section_header.dart';
import '../widgets/department_head_card.dart';
import '../widgets/department_head_ui.dart';

class DepartmentHeadReviewScreen extends StatefulWidget {
  const DepartmentHeadReviewScreen({
    super.key,
    required this.reviews,
    required this.requirements,
    this.transaction = const {},
  });
  final List reviews, requirements;
  final Map<String, dynamic> transaction;
  @override
  State<DepartmentHeadReviewScreen> createState() =>
      _DepartmentHeadReviewScreenState();
}

class _DepartmentHeadReviewScreenState
    extends State<DepartmentHeadReviewScreen> {
  String? tokenId;
  bool returning = false;
  List get branches => widget.transaction['execution_tokens'] as List? ?? [];
  @override
  void initState() {
    super.initState();
    if (branches.length == 1) tokenId = '${branches.first['id']}';
  }

  List get available {
    if (branches.isEmpty) {
      return widget.transaction['available_actions'] as List? ?? [];
    }
    for (final branch in branches) {
      if ('${branch['id']}' == tokenId) {
        return branch['available_actions'] as List? ?? [];
      }
    }
    return [];
  }

  List get visibleReviews {
    if (branches.isEmpty) return widget.reviews;
    if (tokenId == null) return [];
    Map? selected;
    for (final branch in branches) {
      if ('${branch['id']}' == tokenId) {
        selected = branch as Map;
        break;
      }
    }
    return [
      for (final review in widget.reviews)
        if (review['token_id'] != null
            ? '${review['token_id']}' == tokenId
            : selected?['transaction_stage_id'] != null &&
                  '${review['transaction_stage_id']}' ==
                      '${selected!['transaction_stage_id']}')
          review,
    ];
  }

  Map get selectedOwner {
    if (branches.isEmpty) return widget.transaction;
    for (final branch in branches) {
      if ('${branch['id']}' == tokenId) return branch as Map;
    }
    return const {};
  }

  String get unavailableReason {
    if (branches.isNotEmpty && tokenId == null) {
      return 'اختر فرع التنفيذ لإظهار إجراءاته المتاحة.';
    }
    final owner = selectedOwner;
    final stage = owner['current_stage_status'] ?? owner['stage_status'];
    if (stage != null && stage != 'under_review') {
      return 'مرحلة المعاملة الحالية: ${headStatus(stage)}. الإفادات المعروضة سجل سابق؛ يتاح قرار المراجعة بعد إرسال الموظف نتيجة جديدة.';
    }
    final queue = DepartmentHeadQueue.info(owner);
    if (queue is Map && queue['is_turn'] == false) {
      return 'المعاملة بانتظار دورها في طابور المراجعة، ترتيبها ${queue['position']}. عالج المعاملات الأسبق أولاً. النتائج والنواقص تشتركان في طابور مراجعة واحد؛ قد يكون صاحب الدور في التبويب الآخر.';
    }
    return 'لا توجد إجراءات مراجعة متاحة في الحالة الحالية.';
  }

  void choose(String action) {
    if (returning || !available.contains(action)) return;
    setState(() => returning = true);
    Navigator.pop(
      context,
      DepartmentHeadReviewChoice(action, tokenId: tokenId),
    );
  }

  static const actions = {
    'approve_stage': ('اعتماد النتيجة', Icons.verified_outlined),
    'return_for_correction': ('إعادة للتصحيح', Icons.undo),
    'approve_wait': ('اعتماد انتظار المواطن', Icons.hourglass_empty),
  };
  bool get manualTransfer =>
      branches.isEmpty &&
      widget.transaction['execution_mode'] != 'parallel' &&
      widget.transaction['routing_mode'] == 'manual';
  String get approvalHint => manualTransfer
      ? 'اختر القسم في الخطوة التالية'
      : branches.isNotEmpty
      ? 'ومتابعة مسار الفرع'
      : 'ومتابعة المسار تلقائياً';
  @override
  Widget build(BuildContext context) => DepartmentHeadPage(
    title: 'مراجعة نتيجة موظف القسم',
    child: ListView(
      padding: departmentHeadPagePadding(context),
      children: [
        DepartmentHeadSectionHeader(
          title: 'مراجعة نتيجة موظف القسم',
          subtitle:
              'المعاملة ${widget.transaction['tracking_number'] ?? '—'} • مراجعة إفادة الموظف والوثائق قبل إصدار القرار.',
        ),
        if (branches.isNotEmpty)
          DepartmentHeadCard(
            title: 'فرع التنفيذ',
            icon: Icons.account_tree_outlined,
            child: DropdownButtonFormField<String>(
              initialValue: tokenId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'اختر الفرع الذي تريد مراجعة إجراءاته',
              ),
              items: [
                for (final branch in branches)
                  DropdownMenuItem(
                    value: '${branch['id']}',
                    child: Text(
                      '${branch['department_name'] ?? branch['id']}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: returning
                  ? null
                  : (value) => setState(() => tokenId = value),
            ),
          ),
        DepartmentHeadCard(
          title: 'إجراء رئيس القسم',
          icon: Icons.gavel_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                branches.isNotEmpty && tokenId == null
                    ? 'اختر فرع التنفيذ لإظهار إجراءاته المتاحة.'
                    : available.contains('approve_stage')
                    ? manualTransfer
                          ? 'راجع إفادة الموظف، ثم اضغط «اعتماد وتحويل للقسم التالي». اختر وجهة المعاملة وأكّد التحويل. الإنجاز النهائي خيار مستقل في الخطوة التالية.'
                          : 'بعد مراجعة إفادة الموظف، اضغط «اعتماد النتيجة». يتابع النظام المسار المحفوظ دون اختيار قسم يدوياً.'
                    : 'راجع إفادة الموظف والمتطلبات ثم اختر الإجراء المتاح أدناه.',
                style: const TextStyle(color: DepartmentHeadColors.muted),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final action in actions.keys)
                    if (available.contains(action))
                      action == 'return_for_correction'
                          ? OutlinedButton.icon(
                              onPressed: returning
                                  ? null
                                  : () => choose(action),
                              icon: Icon(actions[action]!.$2),
                              label: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    action == 'approve_stage'
                                        ? headApprovalLabel(
                                            widget.transaction,
                                            parallelBranch: branches.isNotEmpty,
                                          )
                                        : actions[action]!.$1,
                                  ),
                                  if (action == 'approve_stage')
                                    Text(
                                      approvalHint,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                ],
                              ),
                            )
                          : FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                    DepartmentHeadColors.forestDeep,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: returning
                                  ? null
                                  : () => choose(action),
                              icon: Icon(actions[action]!.$2),
                              label: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    action == 'approve_stage'
                                        ? headApprovalLabel(
                                            widget.transaction,
                                            parallelBranch: branches.isNotEmpty,
                                          )
                                        : actions[action]!.$1,
                                  ),
                                  if (action == 'approve_stage')
                                    Text(
                                      approvalHint,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                ],
                              ),
                            ),
                ],
              ),
              DepartmentHeadQueueIndicator(
                DepartmentHeadQueue.info(selectedOwner),
              ),
              if (!actions.keys.any(available.contains))
                Text(unavailableReason),
            ],
          ),
        ),
        if (visibleReviews.isEmpty)
          DepartmentHeadCard(
            child: DepartmentHeadEmpty(
              title: branches.isNotEmpty && tokenId == null
                  ? 'اختر فرع التنفيذ لعرض نتيجته'
                  : 'لا توجد نتائج للمراجعة',
              icon: Icons.fact_check_outlined,
            ),
          ),
        for (final review in visibleReviews)
          DepartmentHeadCard(
            title: 'نتيجة الموظف',
            icon: Icons.fact_check_outlined,
            trailing: DepartmentHeadStatus(
              review['decision'] ??
                  review['status'] ??
                  ((selectedOwner['current_stage_status'] ??
                                  selectedOwner['stage_status']) !=
                              null &&
                          (selectedOwner['current_stage_status'] ??
                                  selectedOwner['stage_status']) !=
                              'under_review'
                      ? 'إفادة سابقة'
                      : 'pending'),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DepartmentHeadFields({
                  'الموظف':
                      review['employee_name'] ??
                      review['reviewer_name'] ??
                      review['actor_name'],
                  'نوع المراجعة': headStatus(
                    review['kind'] ?? review['review_type'] ?? review['type'],
                  ),
                  'تاريخ الإرسال': headDate(
                    review['submitted_at'] ?? review['created_at'],
                  ),
                  if (review['token_id'] != null)
                    'فرع التنفيذ':
                        review['department_name'] ?? review['token_id'],
                }),
                if ((review['requirement_names'] as List? ?? [])
                    .isNotEmpty) ...[
                  const SizedBox(height: 18),
                  DepartmentHeadNotice(
                    title: 'الوثائق المرتبطة بطلب النواقص',
                    message: (review['requirement_names'] as List).join('، '),
                  ),
                ],
                const SizedBox(height: 18),
                const Text(
                  'الإفادة والملاحظات',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: DepartmentHeadColors.wheatPale,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SelectableText(
                    '${review['submission'] ?? review['result'] ?? review['notes'] ?? review['reason'] ?? review['content'] ?? 'لا توجد إفادة نصية مرفقة.'}',
                    style: const TextStyle(height: 1.7),
                  ),
                ),
              ],
            ),
          ),
        DepartmentHeadCard(
          title: 'متطلبات المعاملة',
          icon: Icons.checklist,
          child: Column(
            children: [
              if (widget.requirements.isEmpty)
                const DepartmentHeadEmpty(title: 'لا توجد متطلبات مسجّلة'),
              for (final requirement in widget.requirements)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  leading: Icon(
                    requirement['is_received'] == true ||
                            requirement['received_at'] != null
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color:
                        requirement['is_received'] == true ||
                            requirement['received_at'] != null
                        ? DepartmentHeadColors.forest
                        : DepartmentHeadColors.muted,
                  ),
                  title: Text(
                    '${requirement['name'] ?? requirement['requirement_name'] ?? 'وثيقة'}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    requirement['is_required'] == true
                        ? 'وثيقة إلزامية'
                        : 'وثيقة إضافية',
                  ),
                  trailing: Text(
                    requirement['is_received'] == true ||
                            requirement['received_at'] != null
                        ? 'مستلمة'
                        : 'غير مستلمة',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
