import '../widgets/department_head_pagination.dart';
import '../widgets/department_head_deadline_card.dart';
import '../widgets/department_head_governance_history.dart';
import '../widgets/department_head_timeline_item.dart';
import '../../core/models/department_head/review_choice_model.dart';
import '../widgets/department_head_section_header.dart';
import '../widgets/department_head_stage_progress.dart';
import '../widgets/department_head_page.dart';
import 'package:flutter/material.dart';
import '../../core/theme/department_head_theme.dart';
import '../../features/department_head/department_head_service.dart';
import '../../features/department_head/department_head_details_provider.dart';
import '../widgets/department_head_card.dart';
import '../widgets/department_head_ui.dart';
import 'department_head_decision_screen.dart';
import 'department_head_review_screen.dart';
import 'department_head_resources_screen.dart';
import 'department_head_citizen_screen.dart';

class DepartmentHeadTransactionDetailsScreen extends StatefulWidget {
  const DepartmentHeadTransactionDetailsScreen({
    super.key,
    required this.api,
    required this.id,
  });
  final DepartmentHeadService api;
  final dynamic id;
  @override
  State<DepartmentHeadTransactionDetailsScreen> createState() =>
      _DepartmentHeadTransactionDetailsScreenState();
}

class _DepartmentHeadTransactionDetailsScreenState
    extends State<DepartmentHeadTransactionDetailsScreen> {
  late final provider = DepartmentHeadDetailsProvider(widget.api, widget.id);
  static const actions = {
    'receive_stage': (
      'استلام المعاملة',
      'receive-stage',
      Icons.move_to_inbox_outlined,
    ),
    'assign': (
      'تكليف المرحلة تلقائياً',
      'assign',
      Icons.assignment_ind_outlined,
    ),
    'return_for_correction': (
      'إعادة للتصحيح',
      'return-for-correction',
      Icons.undo,
    ),
    'approve_wait': (
      'اعتماد انتظار المواطن',
      'approve-wait',
      Icons.hourglass_empty,
    ),
    'approve_stage': ('اعتماد النتيجة', 'approve', Icons.verified_outlined),
    'reject': ('رفض المعاملة', 'reject', Icons.block_outlined),
    'cancel': ('إلغاء المعاملة', 'cancel', Icons.cancel_outlined),
  };
  @override
  void initState() {
    super.initState();
    provider.load();
  }

  @override
  void dispose() {
    provider.dispose();
    super.dispose();
  }

  Future<T?> push<T>(Widget screen) => Navigator.push<T>(
    context,
    MaterialPageRoute<T>(
      builder: (_) => Theme(
        data: DepartmentHeadTheme.light,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child:
              DepartmentHeadShellScope.maybeOf(context)?.wrap(screen) ?? screen,
        ),
      ),
    ),
  );
  List records(String key) {
    final value = provider.response?[key];
    return value is List
        ? List.of(value)
        : value is Map
        ? (value['data'] as List? ?? [])
        : [];
  }

  Future<void> decide(
    String action, {
    String? tokenId,
    String? suffix,
    String? title,
    Map<String, dynamic> extra = const {},
  }) async {
    if (provider.isLocked) return;
    final fields = await push<Map<String, dynamic>>(
      DepartmentHeadDecisionScreen(
        service: widget.api,
        transaction: provider.transaction,
        requirements: records('requirements'),
        action: action,
        title:
            title ??
            (action == 'approve_stage'
                ? headApprovalLabel(
                    provider.transaction,
                    parallelBranch: tokenId != null,
                  )
                : actions[action]!.$1),
        parallelBranch: tokenId != null,
      ),
    );
    if (fields == null || !mounted) return;
    final success = await provider.command(suffix ?? actions[action]!.$2, {
      ...fields,
      ...extra,
    }, tokenId: tokenId);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.accessLostAfterSave
                ? 'تم حفظ الإجراء. لم تعد المعاملة ضمن المعاملات المتاحة لقسمك.'
                : 'تم حفظ الإجراء وتحديث المعاملة',
          ),
        ),
      );
      if (provider.accessLostAfterSave) Navigator.of(context).pop();
    }
  }

  Future<void> reviewResult() async {
    final choice = await push<DepartmentHeadReviewChoice>(
      DepartmentHeadReviewScreen(
        reviews: records('reviews'),
        requirements: records('requirements'),
        transaction: provider.transaction,
      ),
    );
    if (choice == null || !mounted) return;
    await provider.load();
    if (!mounted || provider.error != null) return;
    Map owner = provider.transaction;
    if (choice.tokenId != null) {
      owner = {};
      for (final branch
          in provider.transaction['execution_tokens'] as List? ?? []) {
        if ('${branch['id']}' == choice.tokenId) {
          owner = branch as Map;
          break;
        }
      }
    }
    if (!(owner['available_actions'] as List? ?? []).contains(choice.action)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تغيّرت حالة المعاملة. راجع الإجراءات المتاحة بعد التحديث.',
          ),
        ),
      );
      return;
    }
    await decide(choice.action, tokenId: choice.tokenId);
  }

  Widget actionButtons(Map owner, {String? tokenId}) {
    final allowed = owner['available_actions'] as List? ?? [];
    final known = allowed.where(actions.containsKey).toList();
    if (known.isEmpty) {
      return const Text(
        'لا توجد إجراءات متاحة لك في الحالة الحالية.',
        style: TextStyle(color: DepartmentHeadColors.muted),
      );
    }
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final key in known)
          if (['reject', 'cancel'].contains(key))
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: DepartmentHeadColors.umber,
                side: const BorderSide(color: DepartmentHeadColors.umber),
              ),
              onPressed: provider.isLocked
                  ? null
                  : () => decide('$key', tokenId: tokenId),
              icon: Icon(actions[key]!.$3, size: 18),
              label: Text(
                key == 'approve_stage'
                    ? headApprovalLabel(
                        provider.transaction,
                        parallelBranch: tokenId != null,
                      )
                    : actions[key]!.$1,
              ),
            )
          else
            FilledButton.icon(
              onPressed: provider.isLocked
                  ? null
                  : () => decide('$key', tokenId: tokenId),
              icon: Icon(actions[key]!.$3, size: 18),
              label: Text(
                key == 'approve_stage'
                    ? headApprovalLabel(
                        provider.transaction,
                        parallelBranch: tokenId != null,
                      )
                    : actions[key]!.$1,
              ),
            ),
      ],
    );
  }

  Widget recordList(
    String key,
    String title,
    IconData icon,
    Map<String, String> labels,
  ) {
    final rows = records(key);
    return DepartmentHeadCard(
      title: title,
      icon: icon,
      child: rows.isEmpty
          ? DepartmentHeadEmpty(title: 'لا توجد سجلات بعد', icon: icon)
          : Column(
              children: [
                for (final row in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: DepartmentHeadFields({
                      for (final e in labels.entries)
                        e.value: e.key.endsWith('_at')
                            ? headDate(row[e.key])
                            : [
                                'status',
                                'kind',
                                'decision',
                                'type',
                              ].contains(e.key)
                            ? headStatus(row[e.key])
                            : row[e.key],
                    }),
                  ),
              ],
            ),
    );
  }

  Widget governance(Map data) {
    final closure = records('pending_closure_requests');
    if (closure.isEmpty &&
        provider.response?['pending_closure_request'] is Map) {
      closure.add(provider.response!['pending_closure_request']);
    }
    final exceptions = records('missing_requirement_exceptions');
    return Column(
      children: [
        if (closure.isNotEmpty)
          DepartmentHeadCard(
            title: 'طلبات إغلاق بانتظار المراجعة',
            icon: Icons.rule_folder_outlined,
            child: Column(
              children: [
                for (final request in closure) ...[
                  DepartmentHeadFields({
                    'نوع الطلب': headStatus(
                      request['action'] ?? request['type'] ?? request['kind'],
                    ),
                    if (request['department_name'] != null)
                      'القسم': request['department_name'],
                    'سبب الموظف': request['reason'],
                    'تاريخ الطلب': headDate(request['created_at']),
                  }),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    children: [
                      if ((provider.ownerForRecord(request)['available_actions']
                                  as List? ??
                              [])
                          .contains('approve_closure_request'))
                        FilledButton(
                          onPressed: provider.isLocked
                              ? null
                              : () => decide(
                                  'approve_closure_request',
                                  title: 'الموافقة على طلب الإغلاق',
                                  suffix:
                                      'closure-requests/${request['id']}/approve',
                                  tokenId: provider.tokenForRecord(request),
                                ),
                          child: const Text('الموافقة على الطلب'),
                        ),
                      if ((provider.ownerForRecord(request)['available_actions']
                                  as List? ??
                              [])
                          .contains('decline_closure_request'))
                        OutlinedButton(
                          onPressed: provider.isLocked
                              ? null
                              : () => decide(
                                  'decline_closure_request',
                                  title: 'رفض طلب الإغلاق',
                                  suffix:
                                      'closure-requests/${request['id']}/decline',
                                  tokenId: provider.tokenForRecord(request),
                                ),
                          child: const Text('رفض الطلب'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ],
            ),
          ),
        if (exceptions.isNotEmpty)
          DepartmentHeadCard(
            title: 'استثناءات النواقص',
            icon: Icons.policy_outlined,
            child: Column(
              children: [
                for (final request in exceptions) ...[
                  DepartmentHeadFields({
                    'سبب طلب الاستثناء': request['reason'],
                    'الحالة': headStatus(request['status']),
                    'سبب المراجعة': request['review_reason'],
                    'تاريخ الطلب': headDate(request['created_at']),
                  }),
                  const SizedBox(height: 12),
                  if (provider.exceptionDecisions(request).isNotEmpty)
                    Wrap(
                      spacing: 12,
                      children: [
                        for (final decision in provider.exceptionDecisions(
                          request,
                        ))
                          OutlinedButton(
                            onPressed: provider.isLocked
                                ? null
                                : () => decide(
                                    'review_exception',
                                    title: decision == 'approve'
                                        ? 'الموافقة على استثناء النواقص'
                                        : request['status'] == 'approved'
                                        ? 'سحب الموافقة على استثناء النواقص'
                                        : 'رفض استثناء النواقص',
                                    suffix:
                                        'missing-requirement-exceptions/${request['id']}/review',
                                    tokenId: provider.tokenForRecord(request),
                                    extra: {'decision': decision},
                                  ),
                            child: Text(
                              decision == 'approve'
                                  ? 'الموافقة على الاستثناء'
                                  : request['status'] == 'approved'
                                  ? 'سحب الموافقة على الاستثناء'
                                  : 'رفض الاستثناء',
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 20),
                ],
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: provider,
    builder: (context, _) {
      final data = provider.transaction;
      final branches = data['execution_tokens'] as List? ?? [];
      final eventInfo = provider.response?['events'];
      return PopScope(
        canPop: !provider.isSubmitting && !provider.hasPending,
        child: DepartmentHeadPage(
          title: 'تفاصيل المعاملة',
          navigationLocked: provider.hasPending || provider.isSubmitting,
          actions: [
            IconButton(
              tooltip: 'تحديث المعاملة',
              onPressed: provider.isLocked ? null : () => provider.load(),
              icon: const Icon(Icons.refresh),
            ),
          ],
          child: ListView(
            padding: departmentHeadPagePadding(context),
            children: [
              if (provider.isLoading || provider.isSubmitting)
                const LinearProgressIndicator(),
              if (provider.error != null)
                DepartmentHeadNotice(
                  title: provider.hasPending
                      ? 'نتيجة العملية غير مؤكدة'
                      : 'تعذّر إكمال الطلب',
                  message: provider.error!,
                  isError: true,
                  onRetry: provider.isSubmitting
                      ? null
                      : provider.hasPending
                      ? () => provider.retry()
                      : () => provider.load(),
                ),
              if (provider.response == null &&
                  !provider.isLoading &&
                  provider.error == null)
                const DepartmentHeadEmpty(title: 'لم يتم تحميل المعاملة'),
              if (provider.response != null) ...[
                DepartmentHeadSectionHeader(
                  title: 'تفاصيل ومراجعة المعاملة',
                  subtitle:
                      '${data['tracking_number'] ?? '—'} • ${data['subject'] ?? 'متابعة المعاملة ونتيجة الموظف والإجراءات المتاحة.'}',
                  trailing: DepartmentHeadStatus(
                    data['current_stage_status'] ?? data['status'],
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DepartmentHeadDelayIndicator(data['delay_indicator']),
                ),
                const SizedBox(height: 24),
                DepartmentHeadNotice(
                  title: 'مسار المعالجة والمراجعة',
                  message: data['status'] == 'waiting_citizen'
                      ? 'المعاملة بانتظار استكمال متطلبات المواطن. استلام الوثائق واستئناف العمل لدى النافذة الواحدة أو المدير.'
                      : 'يتم استلام المعاملة وتكليف الموظف تلقائياً، ثم يراجع رئيس القسم النتيجة ويتخذ القرار المتاح وفق حالة المعاملة.',
                ),
                if (data['execution_mode'] != 'parallel')
                  DepartmentHeadQueueSummary(data),
                DepartmentHeadStageProgress(transaction: data),
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton.icon(
                      onPressed: provider.isLocked ? null : reviewResult,
                      icon: const Icon(Icons.fact_check_outlined),
                      label: const Text('مراجعة نتيجة الموظف'),
                    ),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, c) {
                    final info = DepartmentHeadCard(
                      title: 'ملخص المعاملة',
                      icon: Icons.description_outlined,
                      child: DepartmentHeadFields({
                        'رقم التتبع': data['tracking_number'],
                        'موضوع المعاملة': data['subject'],
                        'نوع المعاملة': data['transaction_type_name'],
                        'المواطن': data['citizen_name'],
                        'القسم الحالي': data['current_department_name'],
                        'صاحب العهدة': data['current_owner_name'],
                        'الموظف المكلّف': data['current_assignee_name'],
                        'طريقة المسار': headStatus(data['routing_mode']),
                      }),
                    );
                    final decisions = DepartmentHeadCard(
                      title: 'إجراءات رئيس القسم',
                      icon: Icons.gavel_outlined,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (branches.isEmpty)
                            actionButtons(data)
                          else
                            for (final branch in branches) ...[
                              Text(
                                '${branch['department_name'] ?? 'فرع التنفيذ'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              DepartmentHeadStatus(
                                branch['current_stage_status'] ??
                                    branch['stage_status'] ??
                                    branch['status'],
                              ),
                              const SizedBox(height: 12),
                              DepartmentHeadQueueSummary(branch as Map),
                              actionButtons(branch, tokenId: '${branch['id']}'),
                              const Divider(height: 30),
                            ],
                          const SizedBox(height: 20),
                          const Text(
                            'تظهر الإجراءات بحسب صلاحياتك وحالة المعاملة الحالية.',
                            style: TextStyle(
                              fontSize: 12,
                              color: DepartmentHeadColors.muted,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    );
                    return c.maxWidth > 1000
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 3, child: info),
                              const SizedBox(width: 20),
                              Expanded(flex: 2, child: decisions),
                            ],
                          )
                        : Column(children: [info, decisions]);
                  },
                ),
                if (branches.isEmpty)
                  DepartmentHeadDeadlineCard(
                    owner: data,
                    locked: provider.isLocked,
                    onExplain: provider.canExplainDelay(data)
                        ? () => decide(
                            'delay_explanation',
                            title: 'تسجيل توضيح التأخير',
                            suffix: 'delay-explanations',
                          )
                        : null,
                  ),
                for (final branch in branches)
                  DepartmentHeadDeadlineCard(
                    owner: branch as Map,
                    locked: provider.isLocked,
                    onExplain: provider.canExplainDelay(branch)
                        ? () => decide(
                            'delay_explanation',
                            title: 'تسجيل توضيح التأخير',
                            suffix: 'delay-explanations',
                            tokenId: '${branch['id']}',
                          )
                        : null,
                  ),
                DepartmentHeadCard(
                  title: 'المرفقات والتواصل',
                  icon: Icons.attach_file,
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      if (data['citizen_id'] != null)
                        OutlinedButton.icon(
                          onPressed: provider.isLocked
                              ? null
                              : () => push<void>(
                                  DepartmentHeadCitizenScreen(
                                    service: widget.api,
                                    id: data['citizen_id'],
                                    onOpenTransaction: (id) async {
                                      await push<void>(
                                        DepartmentHeadTransactionDetailsScreen(
                                          api: widget.api,
                                          id: id,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                          icon: const Icon(Icons.person_outline),
                          label: const Text('ملف المواطن ومعاملاته'),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => push<void>(
                          DepartmentHeadResourcesScreen(
                            provider: provider,
                            attachments: true,
                          ),
                        ),
                        icon: const Icon(Icons.folder_open_outlined),
                        label: const Text('الوثائق والمرفقات'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => push<void>(
                          DepartmentHeadResourcesScreen(
                            provider: provider,
                            attachments: false,
                          ),
                        ),
                        icon: const Icon(Icons.forum_outlined),
                        label: const Text('سجل التواصل'),
                      ),
                    ],
                  ),
                ),
                governance(data),
                DepartmentHeadGovernanceHistory(
                  response: provider.response ?? {},
                ),
                recordList(
                  'assignments',
                  'سجل التكليفات',
                  Icons.badge_outlined,
                  {
                    'employee_name': 'الموظف',
                    'assigned_at': 'تاريخ التكليف',
                    'received_at': 'تاريخ الاستلام',
                    'ended_at': 'نهاية التكليف',
                  },
                ),
                recordList(
                  'wait_periods',
                  'فترات انتظار المواطن',
                  Icons.hourglass_empty,
                  {
                    'reason': 'سبب الانتظار',
                    'started_at': 'بداية الانتظار',
                    'ended_at': 'نهاية الانتظار',
                  },
                ),
                recordList(
                  'delay_explanations',
                  'توضيحات التأخير',
                  Icons.schedule_outlined,
                  {
                    'actor_name': 'الموظف',
                    'reason': 'التوضيح',
                    'created_at': 'التاريخ',
                  },
                ),
                DepartmentHeadCard(
                  title: 'سجل حركة المعاملة',
                  icon: Icons.history,
                  child: Column(
                    children: [
                      if (records('events').isEmpty)
                        const DepartmentHeadEmpty(
                          title: 'لا توجد أحداث مسجّلة',
                          icon: Icons.history,
                        ),
                      for (final event in records('events'))
                        DepartmentHeadTimelineItem(
                          title: eventTitle(event['event_type']),
                          description:
                              '${event['reason'] ?? ''}\n${event['actor_name'] ?? '—'} • ${headDate(event['occurred_at'])}',
                        ),
                      if (eventInfo is Map)
                        DepartmentHeadPagination(
                          page: provider.eventPage,
                          lastPage: eventInfo['last_page'] as int? ?? 1,
                          total: eventInfo['total'] as int?,
                          pageSize: eventInfo['per_page'] as int? ?? 50,
                          itemCount: records('events').length,
                          itemLabel: 'حدث',
                          busy: provider.isLocked,
                          onPage: (value) => provider.load(page: value),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
  String eventTitle(dynamic type) =>
      const {
        'receive_stage': 'استلام المعاملة بالقسم',
        'stage_received': 'استلام المعاملة بالقسم',
        'assigned': 'تكليف موظف',
        'assignment_created': 'تكليف موظف',
        'approve_stage': 'اعتماد النتيجة',
        'approved': 'اعتماد النتيجة',
        'returned_for_correction': 'إعادة للتصحيح',
        'waiting_citizen': 'اعتماد انتظار المواطن',
        'completed': 'إنجاز المعاملة',
        'rejected': 'رفض المعاملة',
        'cancelled': 'إلغاء المعاملة',
        'attachment_uploaded': 'إضافة مرفق',
        'contact_logged': 'تسجيل تواصل',
      }[type] ??
      'تحديث على مسار المعاملة';
}
