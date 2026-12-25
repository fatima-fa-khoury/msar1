
import 'package:flutter/material.dart';

import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/theme/app_theme.dart';

import 'package:msar1/features/reception/waiting_transactions/waiting_transactions_service.dart';
import 'package:msar1/features/reception/waiting_transactions/waiting_transactions_provider.dart';

import '../widgets/app_shell_responsive.dart';
import '../widgets/app_form_widgets.dart';
import '../widgets/app_info_banner.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/responsive_results_table.dart';
import '../widgets/reception_navigation.dart';
import '../widgets/results_pagination.dart';

class WaitingTransactionsScreen extends StatefulWidget {
  const WaitingTransactionsScreen({
    super.key,
    required this.apiClient,
    this.userName,
    this.officeName,
  });

  final ApiClient apiClient;
  final String? userName;
  final String? officeName;

  @override
  State<WaitingTransactionsScreen> createState() =>
      _WaitingTransactionsScreenState();
}

class _WaitingTransactionsScreenState
    extends State<WaitingTransactionsScreen> {
  final _searchController = TextEditingController();
  final _reasonController = TextEditingController();
  final _scrollController = ScrollController();

  late final WaitingTransactionsProvider _provider;

  @override
  void initState() {
    super.initState();

    _provider = WaitingTransactionsProvider(
      WaitingTransactionsService(widget.apiClient),
    );

    _provider.load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _reasonController.dispose();
    _scrollController.dispose();
    _provider.dispose();
    super.dispose();
  }

  void _navigate(ReceptionPage page) {
    if (page == ReceptionPage.waiting) return;

    if (_provider.isLocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'يرجى إنهاء العملية الحالية أولاً.',
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pop(page);
  }

  void _search() {
    FocusScope.of(context).unfocus();

    _provider.load(
      query: _searchController.text,
    );
  }

  Future<void> _open(int id) async {
    _reasonController.clear();

    await _provider.openDetails(id);

    if (!mounted || !_scrollController.hasClients) return;

    await _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _provider,
      builder: (context, _) {
        return PopScope(
          canPop: !_provider.hasPendingRequest &&
              !_provider.isSubmitting,
          child: AppShell(
            roleName: 'موظف النافذة الواحدة',
            userName: widget.userName,
            officeName: widget.officeName,
            selectedItem: 'بانتظار المواطن',
            navigationItems:
                receptionNavigationItems(_navigate),
            child: _buildBody(),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final padding =
            constraints.maxWidth < 600 ? 16.0 : 32.0;

        return SingleChildScrollView(
          controller: _scrollController,
          padding: EdgeInsets.all(padding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1300,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'الرئيسية / بانتظار المواطن',
                    style: TextStyle(color: AppColors.teal),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'معاملات بانتظار المواطن',
                    style: Theme.of(context)
                        .textTheme.displaySmall,
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'تابع استكمال النواقص ثم أعد المعاملة '
                    'إلى رئيس القسم نفسه.',
                    style: TextStyle(color: AppColors.muted),
                  ),

                  const SizedBox(height: 28),

                  AppFormPanel(
                    child: AppSearchBar(
                      controller: _searchController,
                      hint:
                          'البحث برقم التتبع أو الرقم الوطني...',
                      onSearch: _search,
                      isBusy: _provider.isLocked,
                    ),
                  ),

                  const SizedBox(height: 24),

                  if (_provider.notice != null) ...[
                    AppInfoBanner(
                      title: 'نتيجة العملية',
                      message: _provider.notice!,
                    ),
                    const SizedBox(height: 20),
                  ],

                  if (_provider.actionError != null) ...[
                    Text(
                      _provider.actionError!,
                      style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme.error,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  if (_provider.selected != null) ...[
                    _buildDetails(),
                    const SizedBox(height: 24),
                  ],

                  if (_provider.isLoading ||
                      _provider.isOpening)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_provider.error != null)
                    _buildError()
                  else ...[
                    _buildTable(),
                    _buildPagination(),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTable() {
    return ResponsiveResultsTable(
      headers: const [
        'رقم التتبع',
        'المواطن',
        'القسم الذي أوقف المعاملة',
        'تاريخ الإعادة إلى النافذة',
        'الإجراء',
      ],

      rows: _provider.rows.map((row) {
        final detail = row.detail;
        final date = detail.activeWait?.startedAt;

        final dateText = date == null
            ? 'غير متاح'
            : MaterialLocalizations.of(context)
                .formatCompactDate(date.toLocal());

        return <Widget>[
          SelectableText(
            detail.data.trackingNumber,
            textAlign: TextAlign.center,
          ),

          Text(row.citizenName),

          Text(row.departmentName),

          Text(dateText),

          TextButton.icon(
            onPressed: _provider.isLocked
                ? null
                : () => _open(detail.data.id),
            icon: const Icon(Icons.visibility_outlined),
            label: const Text('التفاصيل'),
          ),
        ];
      }).toList(),

      emptyTitle: _provider.search.isEmpty
          ? 'لا توجد معاملات بانتظار استكمال المواطن '
              'في هذه الصفحة.'
          : 'لا توجد معاملات مطابقة في هذه الصفحة.',

      emptyMessage:
          'تظهر هنا المعاملات التي تنتظر استكمال '
          'النواقص المطلوبة من المواطن.',
    );
  }

 Widget _buildPagination() {
  return ResultsPagination(
    page: _provider.page,
    lastPage: _provider.lastPage,
    isBusy: _provider.isLocked,
    onPageChanged: (page) =>
        _provider.load(targetPage: page),
  );
}



  Widget _buildDetails() {
    final detail = _provider.selected!;
    final wait = detail.activeWait;

    return AppFormPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'تفاصيل النواقص المطلوبة',
                style: Theme.of(context)
                    .textTheme.titleLarge,
              ),
              IconButton(
                tooltip: 'إغلاق التفاصيل',
                onPressed: _provider.isLocked
                    ? null
                    : _provider.closeDetails,
                icon: const Icon(Icons.close),
              ),
            ],
          ),

          const Divider(color: AppColors.border),

          const SizedBox(height: 12),

          const Text(
            'رقم التتبع',
            style: TextStyle(color: AppColors.muted),
          ),

          SelectableText(
            detail.data.trackingNumber,
            style: const TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          AppInfoBanner(
            title: 'سبب إيقاف المعاملة',
            message: wait?.reason ??
                'لا توجد فترة انتظار نشطة.',
          ),

          const SizedBox(height: 16),

          AppInfoBanner(
            title: 'النواقص المطلوبة من المواطن',
            message: detail.missingRequirements ??
                'لا يتوفر نص مستقل للنواقص.',
            icon: Icons.assignment_outlined,
          ),

          const SizedBox(height: 24),

          if (detail.canResume) ...[
            TextField(
              controller: _reasonController,
              enabled: !_provider.isLocked,
              maxLines: 4,
              maxLength: 10000,
              decoration: appFormDecoration(
                label: 'ملاحظات استكمال النواقص *',
                hint:
                    'اذكر الوثائق أو النواقص التي تم استلامها...',
              ),
            ),

            const SizedBox(height: 16),

            const AppInfoBanner(
              title: 'إشعار إجرائي',
              message:
                  'عند تأكيد الاستكمال ستعود المعاملة '
                  'إلى رئيس القسم المختص لمتابعة الإجراءات.',
            ),

            const SizedBox(height: 24),

            if (_provider.hasPendingRequest &&
                !_provider.isSubmitting) ...[
              const AppInfoBanner(
                title: 'نتيجة العملية غير مؤكدة',
                message:
                    'أعد محاولة الطلب نفسه قبل الانتقال '
                    'إلى معاملة أخرى.',
              ),

              const SizedBox(height: 12),

              FilledButton(
                onPressed: _provider.retry,
                child: const Text('إعادة محاولة نفس الطلب'),
              ),
            ] else
              FilledButton.icon(
                onPressed: _provider.isLocked
                    ? null
                    : () => _provider.resume(
                          _reasonController.text,
                        ),
                icon: const Icon(Icons.send_outlined),
                label: Text(
                  _provider.isSubmitting
                      ? 'جارٍ إعادة المعاملة...'
                      : 'تأكيد الاستكمال وإعادة المعاملة',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
          ] else
            const AppInfoBanner(
              title: 'الاستئناف غير متاح',
              message:
                  'حالة المعاملة الحالية أو صلاحيات '
                  'المستخدم لا تسمح باستئنافها.',
            ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return AppFormPanel(
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            size: 40,
            color: Theme.of(context).colorScheme.error,
          ),

          const SizedBox(height: 16),

          Text(
            _provider.error!,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: () => _provider.load(
              query: _searchController.text,
            ),
            icon: const Icon(Icons.refresh),
            label: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }
}
