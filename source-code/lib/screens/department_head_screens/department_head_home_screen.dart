import '../widgets/department_head_pagination.dart';
import '../../features/department_head/department_head_file_service.dart';
import 'dart:ui' show ImageFilter;
import 'dart:async';
import '../widgets/department_head_filters.dart';
import 'package:flutter/material.dart';
import '../../core/theme/department_head_theme.dart';
import '../widgets/department_head_shell.dart';
import '../widgets/department_head_page.dart';
import '../widgets/department_head_search_filter_panel.dart';
import '../../features/department_head/department_head_service.dart';
import '../../features/department_head/department_head_provider.dart';
import '../widgets/department_head_card.dart';
import '../widgets/department_head_ui.dart';
import '../widgets/department_head_transactions_table.dart';
import 'department_head_transaction_details_screen.dart';
import 'department_head_notifications_screen.dart';
import 'department_head_profile_screen.dart';
import 'department_head_directory_screen.dart';
import '../../features/department_head/department_head_push_provider.dart';

class DepartmentHeadHomeScreen extends StatefulWidget {
  const DepartmentHeadHomeScreen({
    super.key,
    required this.service,
    required this.user,
    required this.onLogout,
    this.pushBridge,
  });
  final DepartmentHeadService service;
  final Map<String, dynamic> user;
  final Future<void> Function() onLogout;
  final DepartmentHeadPushBridge? pushBridge;
  @override
  State<DepartmentHeadHomeScreen> createState() =>
      _DepartmentHeadHomeScreenState();
}

class _DepartmentHeadHomeScreenState extends State<DepartmentHeadHomeScreen> {
  late final provider = DepartmentHeadProvider(widget.service);
  late final push = DepartmentHeadPushProvider(
    widget.service,
    bridge: widget.pushBridge,
    onOpenTransaction: open,
    onMessage: () {
      if (mounted) {
        setState(() => unread++);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('وصل تحديث جديد على معاملاتك.')),
        );
        unawaited(load());
      }
    },
  );
  final search = TextEditingController();
  int section = 0, page = 1, unread = 0;
  String stage = 'awaiting_head', review = '', bucket = '';
  Map<String, String> extraFilters = {};
  bool busy = false;
  bool exporting = false;
  String? error;
  static const labels = [
    'الرئيسية',
    'معاملات القسم',
    'بانتظار المواطن',
    'الحساب الشخصي',
    'المواطنون',
    'موظفو القسم',
  ];
  static const subtitles = [
    'متابعة معاملات القسم ومراجعة النتائج والقرارات المعلّقة.',
    'اختر ما تريد إنجازه، ثم افتح المعاملة لمتابعتها.',
    'متابعة المعاملات المتوقفة لاستكمال متطلبات المواطن.',
    'بيانات حسابك الوظيفي والصلاحية المسندة إليك.',
    'المواطنون ومعاملاتهم المتاحة.',
    'بيانات موظفي القسم الفعّالين.',
  ];
  static const icons = [
    Icons.dashboard_outlined,
    Icons.folder_outlined,
    Icons.hourglass_empty,
    Icons.person_outline,
    Icons.people_outline,
    Icons.badge_outlined,
  ];
  @override
  void initState() {
    widget.service.currentUserId = widget.user["id"] as int?;
    widget.service.onUnauthorized = endSession;
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        load();
        unawaited(push.start());
      }
    });
  }

  @override
  void dispose() {
    widget.service.onUnauthorized = null;
    push.dispose();
    provider.dispose();
    search.dispose();
    super.dispose();
  }

  bool _endingSession = false;
  void endSession() {
    if (_endingSession || !mounted) return;
    _endingSession = true;
    unawaited(widget.onLogout());
  }

  Future<void> load() async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await provider.load(
        page: page,
        waitingCitizen: section == 2,
        search: search.text,
        stage: stage,
        reviewType: review,
        bucket: bucket,
        filters: extraFilters,
      );
      try {
        final result = await widget.service.request(
          '/notifications/unread-count',
        );
        if (mounted) {
          unread = (result['data'] as Map?)?['unread_count'] as int? ?? 0;
        }
      } catch (_) {
        /* Notification availability does not hide transaction results. */
      }
    } catch (e) {
      if (mounted) {
        error = '$e';
        if (e is HeadApiError && e.status == 401) endSession();
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> exportExcel() async {
    if (busy ||
        exporting ||
        !provider.hasLoadedListing ||
        provider.error != null) {
      return;
    }
    final generation = widget.service.sessionGeneration;
    final filters = Map<String, String>.of(provider.appliedFilters);
    setState(() => exporting = true);
    try {
      final file = await widget.service.exportTransactionsFile(filters);
      if (!mounted || generation != widget.service.sessionGeneration) return;
      final saved = await DepartmentHeadFileService().save(
        file.bytes,
        file.fileName!,
      );
      if (saved && mounted && generation == widget.service.sessionGeneration) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إرسال ملف Excel للحفظ أو التنزيل.')),
        );
      }
    } catch (e) {
      if (mounted && generation == widget.service.sessionGeneration) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('تعذّر تصدير المعاملات: $e')));
      }
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  Future<void> showFilters() async {
    final values = await showDepartmentHeadFilterPanel<Map<String, String>>(
      context,
      builder: (context) => Theme(
        data: DepartmentHeadTheme.light,
        child: DepartmentHeadFilters(
          options: provider.listing['filter_options'] as Map? ?? {},
          waitingCitizen: section == 2,
          initial: {
            ...extraFilters,
            'search': search.text,
            if (stage.isNotEmpty) 'current_stage_status': stage,
            if (review.isNotEmpty) 'current_review_type': review,
          },
        ),
      ),
    );
    if (values != null && mounted) {
      setState(() {
        search.text = values.remove('search') ?? '';
        stage = values.remove('current_stage_status') ?? '';
        review = values.remove('current_review_type') ?? '';
        extraFilters = values;
        page = 1;
        if (review.isNotEmpty) stage = 'under_review';
      });
      load();
    }
  }

  Future<void> open(dynamic id) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => scope(
          DepartmentHeadTransactionDetailsScreen(api: widget.service, id: id),
        ),
      ),
    );
    if (mounted) await load();
  }

  void navigate(int index) {
    if (index >= 4) {
      final department = widget.user['department'] as Map?;
      final departmentId = int.tryParse('${department?['id']}');
      if (index == 5 && departmentId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تعذّر تحديد قسم الحساب. أعد تسجيل الدخول.'),
          ),
        );
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => scope(
            DepartmentHeadDirectoryScreen(
              service: widget.service,
              departmentId: index == 5 ? departmentId : null,
              onOpenTransaction: open,
            ),
          ),
        ),
      );
      return;
    }
    setState(() {
      section = index;
      page = 1;
      stage = index == 0 ? 'awaiting_head' : '';
      review = '';
      bucket = '';
      extraFilters = {};
      search.clear();
    });
    if (index != 3) load();
  }

  Future<void> logout() async {
    const buttonStyle = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, 48)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),
    );
    const buttonLabelStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
    );

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      useSafeArea: false,
      builder: (dialogContext) {
        return Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
                  child: const ColoredBox(color: Color(0x73002623)),
                ),
              ),
            ),
            SafeArea(
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Dialog(
                  backgroundColor: Colors.white,
                  surfaceTintColor: Colors.transparent,
                  elevation: 12,
                  shadowColor: const Color(0x40002623),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                  ),
                  insetPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 24,
                  ),
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: const BoxDecoration(
                                color: DepartmentHeadColors.wheatPale,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(12),
                                ),
                              ),
                              child: const Icon(
                                Icons.logout_rounded,
                                color: DepartmentHeadColors.forestDeep,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Semantics(
                                namesRoute: true,
                                header: true,
                                child: const Text(
                                  'تسجيل الخروج؟',
                                  style: TextStyle(
                                    color: DepartmentHeadColors.forestDeep,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'ستحتاج إلى تسجيل الدخول مجددًا لمتابعة معاملاتك.',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: Color(0xFF4B5563),
                            fontSize: 15,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: DepartmentHeadColors.border,
                        ),
                        const SizedBox(height: 16),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: FilledButton(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(true),
                                  style: buttonStyle.copyWith(
                                    backgroundColor:
                                        const WidgetStatePropertyAll(
                                          DepartmentHeadColors.forestDeep,
                                        ),
                                    foregroundColor:
                                        const WidgetStatePropertyAll(
                                          Colors.white,
                                        ),
                                  ),
                                  child: const Text(
                                    'تسجيل الخروج',
                                    textAlign: TextAlign.center,
                                    style: buttonLabelStyle,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(false),
                                  style: buttonStyle.copyWith(
                                    backgroundColor:
                                        const WidgetStatePropertyAll(
                                          Colors.white,
                                        ),
                                    foregroundColor:
                                        const WidgetStatePropertyAll(
                                          DepartmentHeadColors.forestDeep,
                                        ),
                                    side: const WidgetStatePropertyAll(
                                      BorderSide(
                                        color: DepartmentHeadColors.border,
                                      ),
                                    ),
                                  ),
                                  child: const Text(
                                    'البقاء في مسار',
                                    textAlign: TextAlign.center,
                                    style: buttonLabelStyle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    setState(() => busy = true);
    try {
      await push.disable().timeout(const Duration(seconds: 5));
    } catch (_) {
      // Failure to detach push must not prevent attempting server logout.
    }
    try {
      await widget.service
          .request('/auth/logout', body: {})
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // Local logout must complete even when server revocation cannot be confirmed.
    } finally {
      widget.service.token = null;
      if (!_endingSession) {
        _endingSession = true;
        await widget.onLogout();
      }
    }
  }

  Future<void> notifications() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => scope(
          DepartmentHeadNotificationsScreen(
            service: widget.service,
            push: push,
            onOpenTransaction: open,
          ),
        ),
      ),
    );
    if (mounted) load();
  }

  void navigateFromPage(int index) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    if (mounted) navigate(index);
  }

  List<DepartmentHeadNavItem> navigationItems({bool nested = false}) => [
    for (var i = 0; i < labels.length; i++)
      DepartmentHeadNavItem(
        label: labels[i],
        icon: icons[i],
        onTap: busy ? null : () => nested ? navigateFromPage(i) : navigate(i),
      ),
    DepartmentHeadNavItem(
      label: 'تسجيل الخروج',
      icon: Icons.logout,
      onTap: busy ? null : logout,
    ),
  ];

  Widget scope(Widget child) => DepartmentHeadShellScope(
    items: navigationItems(nested: true),
    userName: '${widget.user['name'] ?? 'رئيس القسم'}',
    department: '${(widget.user['department'] as Map?)?['name'] ?? ''}',
    onNotifications: notifications,
    unreadCount: unread,
    child: Theme(
      data: DepartmentHeadTheme.light,
      child: Directionality(textDirection: TextDirection.rtl, child: child),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth < 600
        ? 16.0
        : screenWidth < 1200
        ? 24.0
        : 40.0;
    return DepartmentHeadShell(
      roleName: 'رئيس القسم',
      roleSubtitle: '${(widget.user['department'] as Map?)?['name'] ?? ''}',
      userName: '${widget.user['name'] ?? 'رئيس القسم'}',
      navigationItems: navigationItems(),
      selectedItem: labels[section],
      onNotifications: notifications,
      unreadCount: unread,
      child: Column(
        children: [
          if (busy) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                screenWidth < 600 ? 24 : 36,
                horizontalPadding,
                40,
              ),
              children: [
                DepartmentHeadPageHeading(
                  title: section == 0 ? 'لوحة عملي' : labels[section],
                  subtitle: subtitles[section],
                ),
                const SizedBox(height: 16),
                if (section != 3)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: OutlinedButton.icon(
                      onPressed: busy ? null : load,
                      icon: const Icon(Icons.refresh),
                      label: Text(busy ? 'جارٍ التحديث...' : 'تحديث المعاملات'),
                    ),
                  ),
                const SizedBox(height: 30),
                if (error != null)
                  DepartmentHeadNotice(
                    title: 'تعذّر تحديث البيانات',
                    message: error!,
                    isError: true,
                    onRetry: busy ? null : load,
                  ),
                if (section == 3)
                  DepartmentHeadProfileScreen(
                    user: widget.user,
                    service: widget.service,
                  )
                else ...[
                  if (section == 0) ...[
                    DepartmentHeadSummary(
                      summary: provider.summary,
                      onSelect: (index) {
                        if (busy) return;
                        setState(() {
                          section = index == 2 ? 2 : 1;
                          bucket = index == 1 ? 'overdue' : '';
                          stage = '';
                          review = '';
                          extraFilters = {};
                          search.clear();
                          page = 1;
                        });
                        load();
                      },
                    ),
                    const DepartmentHeadNotice(
                      title: 'ابدأ من هنا',
                      message:
                          '١. استلم الوارد ليُكلّف الموظف تلقائياً.  ٢. تابع عمل الموظف من معاملات القسم.  ٣. راجع النتيجة أو النواقص واتخذ القرار.',
                    ),
                  ],
                  if (section == 2)
                    const DepartmentHeadNotice(
                      title: 'متابعة استكمال النواقص',
                      message:
                          'يتوقف احتساب وقت المعالجة أثناء الانتظار المعتمد. استلام الوثائق واستئناف العمل من اختصاص النافذة الواحدة أو المدير.',
                    ),
                  DepartmentHeadCard(
                    title: section == 0
                        ? 'المعاملات التي تحتاج إلى متابعة'
                        : 'قائمة المعاملات',
                    icon: Icons.folder_copy_outlined,
                    trailing: Text(
                      '${provider.listing['total'] ?? 0} معاملة',
                      style: const TextStyle(
                        fontSize: 12,
                        color: DepartmentHeadColors.forestSoft,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (section == 0 || section == 1)
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final tab in [
                                  if (section == 1) ('كل المعاملات', '', ''),
                                  ('الوارد للاستلام', 'awaiting_head', ''),
                                  ('مراجعة النتائج', 'under_review', 'result'),
                                  (
                                    'مراجعة النواقص',
                                    'under_review',
                                    'missing_requirements',
                                  ),
                                  if (section == 1)
                                    ('بانتظار الموظف', 'assigned', ''),
                                  if (section == 1)
                                    ('قيد عمل الموظف', 'working', ''),
                                ])
                                  Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      end: 8,
                                      bottom: 16,
                                    ),
                                    child: ChoiceChip(
                                      label: Text(tab.$1),
                                      selected:
                                          stage == tab.$2 && review == tab.$3,
                                      onSelected: busy
                                          ? null
                                          : (_) {
                                              setState(() {
                                                stage = tab.$2;
                                                review = tab.$3;
                                                bucket = '';
                                                extraFilters.remove('status');
                                                page = 1;
                                              });
                                              load();
                                            },
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        if (section == 1) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(
                              stage == 'awaiting_head'
                                  ? 'افتح المعاملة وراجع بياناتها، ثم استلمها ليُكلّف الموظف تلقائياً.'
                                  : stage == 'under_review'
                                  ? 'افتح المعاملة لقراءة ما رفعه الموظف واتخاذ القرار.'
                                  : stage == 'assigned' || stage == 'working'
                                  ? 'هذه المعاملات لدى الموظفين. افتح المعاملة لمتابعة تقدمها.'
                                  : 'ابدأ بالوارد للاستلام أو مراجعة النتائج. استخدم كل المعاملات للبحث والمتابعة.',
                            ),
                          ),
                          TextField(
                            controller: search,
                            enabled: !busy,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (_) {
                              page = 1;
                              load();
                            },
                            decoration: InputDecoration(
                              labelText: 'ابحث عن معاملة',
                              hintText: 'رقم المعاملة أو اسم المواطن',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: IconButton(
                                tooltip: 'بحث',
                                onPressed: busy
                                    ? null
                                    : () {
                                        FocusScope.of(context).unfocus();
                                        page = 1;
                                        load();
                                      },
                                icon: const Icon(Icons.arrow_back),
                              ),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (stage == 'under_review' && review.isNotEmpty)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 16),
                            child: Text(
                              'النتائج والنواقص تشتركان في طابور مراجعة واحد. قد يكون صاحب الدور في التبويب الآخر أو خارج فلاتر البحث الحالية.',
                            ),
                          ),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              onPressed:
                                  busy ||
                                      exporting ||
                                      !provider.hasLoadedListing ||
                                      provider.error != null
                                  ? null
                                  : exportExcel,
                              icon: const Icon(Icons.download_outlined),
                              label: Text(
                                exporting ? 'جارٍ التصدير...' : 'تصدير Excel',
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: busy ? null : showFilters,
                              icon: const Icon(Icons.manage_search),
                              label: Text(
                                section == 1
                                    ? 'تصفية متقدمة'
                                    : 'البحث والتصفية',
                              ),
                            ),
                            if (search.text.isNotEmpty)
                              InputChip(
                                label: Text('بحث: ${search.text}'),
                                onDeleted: busy
                                    ? null
                                    : () {
                                        search.clear();
                                        page = 1;
                                        load();
                                      },
                              ),
                            if (stage.isNotEmpty && section == 1)
                              InputChip(
                                label: Text(headStatus(stage)),
                                onDeleted: busy
                                    ? null
                                    : () {
                                        stage = '';
                                        page = 1;
                                        load();
                                      },
                              ),
                            if (extraFilters.isNotEmpty)
                              Chip(
                                label: Text(
                                  '${extraFilters.length} فلاتر مفعّلة',
                                ),
                              ),
                            if (bucket.isNotEmpty)
                              InputChip(
                                label: Text(
                                  bucket == 'overdue'
                                      ? 'المعاملات المتأخرة'
                                      : 'قيد المعالجة',
                                ),
                                onDeleted: busy
                                    ? null
                                    : () {
                                        bucket = '';
                                        page = 1;
                                        load();
                                      },
                              ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        DepartmentHeadTransactionsTable(
                          rows: provider.listing['data'] as List? ?? [],
                          busy: busy,
                          departmentId: int.tryParse(
                            '${(widget.user['department'] as Map?)?['id']}',
                          ),
                          stage: section == 2 ? 'waiting_citizen' : stage,
                          reviewType: section == 2 ? '' : review,
                          onOpen: (row) => open(row['id']),
                        ),
                        const SizedBox(height: 16),
                        DepartmentHeadPagination(
                          page: page,
                          lastPage: provider.listing['last_page'] as int? ?? 1,
                          total: provider.listing['total'] as int? ?? 0,
                          pageSize: provider.listing['per_page'] as int? ?? 25,
                          itemCount:
                              (provider.listing['data'] as List? ?? []).length,
                          busy: busy,
                          onPage: (value) {
                            setState(() => page = value);
                            load();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                const Text(
                  'مسار • منظومة تتبّع المعاملات الحكومية',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: DepartmentHeadColors.forestSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
