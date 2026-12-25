
import 'package:flutter/material.dart';

import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/theme/app_theme.dart';

import 'package:msar1/features/reception/completed_transactions/completed_transactions_service.dart';
import 'package:msar1/features/reception/completed_transactions/completed_transactions_provider.dart';

import '../widgets/app_shell_responsive.dart';
import '../widgets/app_form_widgets.dart';
import '../widgets/app_info_banner.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/responsive_results_table.dart';
import '../widgets/results_pagination.dart';
import '../widgets/reception_navigation.dart';


Future<ReceptionPage?> openCompletedTransactions(
  BuildContext context, {
  required ApiClient apiClient,
  String? userName,
  String? officeName,
}) {
  return Navigator.of(context).push<ReceptionPage>(
    MaterialPageRoute(
      builder: (_) => CompletedTransactionsScreen(
        apiClient: apiClient,
        userName: userName,
        officeName: officeName,
      ),
    ),
  );
}

class CompletedTransactionsScreen extends StatefulWidget {
  const CompletedTransactionsScreen({
    super.key,
    required this.apiClient,
    this.userName,
    this.officeName,
  });

  final ApiClient apiClient;
  final String? userName;
  final String? officeName;

  @override
  State<CompletedTransactionsScreen> createState() =>
      _CompletedTransactionsScreenState();
}

class _CompletedTransactionsScreenState
    extends State<CompletedTransactionsScreen> {

  final _searchController = TextEditingController();

  late final CompletedTransactionsProvider _provider;

  @override
  void initState() {
    super.initState();

    _provider = CompletedTransactionsProvider(
      CompletedTransactionsService(widget.apiClient),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _provider.dispose();
    super.dispose();
  }

  void _navigate(ReceptionPage page) {
    if (page == ReceptionPage.completed) return;

    if (_provider.isLocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إنهاء العملية الحالية أولاً.'),
        ),
      );
      return;
    }

    Navigator.of(context).pop(page);
  }

  void _search() {
    FocusScope.of(context).unfocus();

    _provider.load(
      search: _searchController.text,
    );
  }

  // تنسيق التاريخ بتوقيت دمشق
  String _formatDate(Object? value) {
    if (value == null) return 'غير متاح';

    DateTime? date;

    if (value is DateTime) {
      date = value;
    } else {
      final text = value.toString().trim();

      final hasZone = RegExp(
        r'(Z|[+-]\d{2}:?\d{2})$',
        caseSensitive: false,
      ).hasMatch(text);

      date = DateTime.tryParse(
        hasZone ? text : '${text}Z',
      );
    }

    if (date == null) return 'غير متاح';

    final damascus = date.toUtc().add(
      const Duration(hours: 3),
    );

    return MaterialLocalizations.of(context)
        .formatCompactDate(damascus);
  }

  // نافذة تأكيد التسليم
  Future<void> _confirmDelivery() async {
    final transaction = _provider.selected?.data;

    if (transaction == null ||
        !transaction.canDeliver ||
        _provider.isLocked) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأكيد تسليم المعاملة'),
          content: const Text(
            'هل تؤكد تسليم المعاملة فعلياً للمواطن؟ '
            'سيتم تسجيل وقت التسليم في النظام.',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).pop(true),
              child: const Text('تأكيد التسليم'),
            ),
          ],
        ),
      ),
    );

    if (!mounted || confirmed != true) return;

    await _provider.deliver();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _provider,
      builder: (context, _) {
        return PopScope(
          canPop: !_provider.hasPendingRequest &&
              !_provider.isDelivering,
          child: AppShell(
            roleName: 'موظف النافذة الواحدة',
            userName: widget.userName,
            officeName: widget.officeName,
            selectedItem: 'المنجزة والاستفسار',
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
                    'الرئيسية / المنجزة والاستفسار',
                    style: TextStyle(color: AppColors.teal),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'المعاملات المنجزة والاستفسار',
                    style: Theme.of(context)
                        .textTheme.displaySmall,
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'ابحث عن المعاملة المنجزة '
                    'لتقديم الاستفسار أو تأكيد تسليمها للمواطن.',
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
                    _errorText(_provider.actionError!),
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
                    AppFormPanel(
                      child: _errorText(_provider.error!),
                    )
                  else ...[
                    _buildTable(),

                    if (_provider.hasSearched &&
                        _provider.rows.isNotEmpty)
                      ResultsPagination(
                        page: _provider.page,
                        lastPage: _provider.lastPage,
                        isBusy: _provider.isLocked,
                        onPageChanged: (page) =>
                            _provider.load(targetPage: page),
                      ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // جدول المعاملات
  Widget _buildTable() {
    return ResponsiveResultsTable(
      headers: const [
        'رقم التتبع',
        'المواطن',
        'نوع المعاملة',
        'تاريخ الإنجاز',
        'الحالة',
        'الإجراء',
      ],

      rows: _provider.rows.map((row) {
        final transaction = row.transaction;

        return <Widget>[
          SelectableText(
            transaction.trackingNumber,
            textAlign: TextAlign.center,
          ),

          Text(row.citizenName),

          Text(row.typeName),

          Text(
            _formatDate(transaction.processingCompletedAt),
          ),

          _statusBadge(
            delivered: transaction.isDelivered,
            canDeliver: transaction.canDeliver,
          ),

          TextButton.icon(
            onPressed: _provider.isLocked
                ? null
                : () => _provider.openDetails(
                      transaction.id,
                    ),
            icon: const Icon(Icons.visibility_outlined),
            label: const Text('التفاصيل'),
          ),
        ];
      }).toList(),

      emptyTitle: _provider.hasSearched
          ? 'لا توجد معاملات منجزة مطابقة للبحث.'
          : 'ابحث برقم التتبع أو الرقم الوطني '
              'لعرض المعاملة المنجزة.',

      emptyMessage:
          'تظهر هنا المعاملات التي تم إنجازها '
          'واعتمادها من الأقسام المختصة.',

      emptyIcon: Icons.manage_search,
    );
  }

  // حالة التسليم
  Widget _statusBadge({
    required bool delivered,
    required bool canDeliver,
  }) {
    final label = delivered
        ? 'تم التسليم'
        : canDeliver
            ? 'جاهزة للتسليم'
            : 'منجزة - غير مسلّمة';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: delivered
            ? AppColors.mint
            : AppColors.paleBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: delivered
              ? AppColors.teal
              : AppColors.navy,
        ),
      ),
    );
  }

  // تفاصيل المعاملة
  Widget _buildDetails() {
    final transaction = _provider.selected!.data;

    return AppFormPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'تفاصيل المعاملة',
                style: Theme.of(context).textTheme.titleLarge,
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

          const SizedBox(height: 16),

          _detailValue(
            'رقم التتبع',
            transaction.trackingNumber,
          ),

          _detailValue(
            'موضوع المعاملة',
            transaction.subject,
          ),

          _detailValue(
            'الوصف التفصيلي',
            transaction.description,
          ),

          if (transaction.notes != null)
            _detailValue(
              'الملاحظات',
              transaction.notes!,
            ),

          _detailValue(
            'تاريخ الإنجاز',
            _formatDate(transaction.processingCompletedAt),
          ),

          if (transaction.status != 'completed')
            const AppInfoBanner(
              title: 'تغيّرت حالة المعاملة',
              message:
                  'لم تعد المعاملة بحالة منجزة. '
                  'يرجى تحديث نتائج البحث.',
            )
          else if (transaction.isDelivered)
            AppInfoBanner(
              title: 'تم تسليم المعاملة',
              message:
                  'تاريخ التسليم: '
                  '${_formatDate(transaction.deliveredAt)}',
              icon: Icons.verified_outlined,
            )
          else if (_provider.hasPendingRequest) ...[
            const AppInfoBanner(
              title: 'نتيجة التسليم غير مؤكدة',
              message:
                  'أعد محاولة نفس الطلب قبل تنفيذ عملية أخرى.',
            ),

            const SizedBox(height: 16),

            FilledButton(
              onPressed: _provider.isDelivering
                  ? null
                  : _provider.retry,
              child: Text(
                _provider.isDelivering
                    ? 'جارٍ تسجيل التسليم...'
                    : 'إعادة محاولة نفس الطلب',
              ),
            ),
          ] else if (transaction.canDeliver) ...[
            const AppInfoBanner(
              title: 'المعاملة جاهزة للتسليم',
              message:
                  'أكد التسليم فقط بعد استلام المواطن '
                  'للمعاملة فعلياً.',
            ),

            const SizedBox(height: 20),

            FilledButton.icon(
              onPressed: _provider.isLocked
                  ? null
                  : _confirmDelivery,
              icon: const Icon(Icons.how_to_reg_outlined),
              label: const Text('تأكيد تسليم المعاملة'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ] else
            const AppInfoBanner(
              title: 'التسليم غير متاح',
              message:
                  'الصلاحيات الحالية لا تسمح '
                  'بتسجيل تسليم هذه المعاملة.',
            ),
        ],
      ),
    );
  }

  Widget _detailValue(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.muted),
          ),

          const SizedBox(height: 6),

          SelectableText(
            value,
            style: const TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorText(String message) {
    return Text(
      message,
      style: TextStyle(
        color: Theme.of(context).colorScheme.error,
      ),
    );
  }
}
