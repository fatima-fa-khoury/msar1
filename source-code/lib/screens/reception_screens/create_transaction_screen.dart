import 'package:flutter/material.dart';

import 'package:msar1/core/theme/app_theme.dart';
import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/models/reception/citizen_model.dart';
import 'package:msar1/core/models/reception/create_transaction_model.dart';

import 'package:msar1/features/reception/create_transaction/create_transaction_service.dart';
import 'package:msar1/features/reception/create_transaction/create_transaction_provider.dart';

import '../widgets/app_shell_responsive.dart';
import '../widgets/app_info_banner.dart';
import '../widgets/app_form_widgets.dart';
import '../widgets/reception_navigation.dart';

import '../widgets/national_id_search.dart';
import '../widgets/citizen_summary_card.dart';
import 'citizen_search_screen.dart';
//import 'waiting_transactions_screen.dart';
//import 'completed_transactions_screen.dart';


class CreateTransactionScreen extends StatefulWidget {
  const CreateTransactionScreen({
    super.key,
    required this.apiClient,
    this.userName,
    this.officeName,
    this.initialCitizen,
  });

  final ApiClient apiClient;
  final String? userName;
  final String? officeName;
  final CitizenModel? initialCitizen;

  @override
  State<CreateTransactionScreen> createState() =>
      _CreateTransactionScreenState();
}

class _CreateTransactionScreenState
    extends State<CreateTransactionScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nationalId = TextEditingController();
  final _subject = TextEditingController();
  final _description = TextEditingController();
  final _notes = TextEditingController();

  late final CreateTransactionProvider _provider;

  int? _typeId;
  int? _departmentId;
  String? _routingMode;

  bool get _locked =>
      _provider.isSubmitting || _provider.hasPendingRequest;

  @override
  void initState() {
    super.initState();

    _provider = CreateTransactionProvider(
      CreateTransactionService(widget.apiClient),
      initialCitizen: widget.initialCitizen,
    );

    _provider.load();
  }

  @override
  void dispose() {
    _nationalId.dispose();
    _subject.dispose();
    _description.dispose();
    _notes.dispose();
    _provider.dispose();
    super.dispose();
  }

/*Future<void> _navigate(ReceptionPage page) async { 
  if (page == ReceptionPage.newTransaction) return;

  if (_locked || _provider.isSearching) {
    _showMessage('يرجى انتظار نتيجة العملية الحالية.');
    return;
  }

if (page == ReceptionPage.completed) {
  final nextPage = await openCompletedTransactions(
    context,
    apiClient: widget.apiClient,
    userName: widget.userName,
    officeName: widget.officeName,
  );

  if (!mounted || nextPage == null) return;

  await _navigate(nextPage);
  return;
}


  // الانتقال إلى معاملات بانتظار المواطن
  if (page == ReceptionPage.waiting) {
    final nextPage =
        await Navigator.of(context).push<ReceptionPage>(
      MaterialPageRoute(
        builder: (_) => WaitingTransactionsScreen(
          apiClient: widget.apiClient,
          userName: widget.userName,
          officeName: widget.officeName,
        ),
      ),
    );

    if (!mounted || nextPage == null) return;

    await _navigate(nextPage);
    return;
  }

  // الانتقال إلى الرئيسية
  if (page == ReceptionPage.home) {
    Navigator.of(context).popUntil(
      (route) => route.isFirst,
    );
    return;
  }

  // الانتقال إلى البحث عن المواطن
  if (page == ReceptionPage.search) {
    final citizen =
        await Navigator.of(context).push<CitizenModel>(
      MaterialPageRoute(
        builder: (_) => CitizenSearchScreen(
          apiClient: widget.apiClient,
          userName: widget.userName,
          officeName: widget.officeName,
        ),
      ),
    );

    if (!mounted || citizen == null) return;

    _clearFields();
    _provider.selectCitizen(citizen);
    return;
  }

  _showMessage('هذه الصفحة لم تُربط بعد.');
}
*/

Future<void> _navigate(ReceptionPage page) async {
  if (page == ReceptionPage.newTransaction) return;

  if (_locked ||
      _provider.isSearching ||
      _provider.isLoading) {
    _showMessage(
      'يرجى انتظار نتيجة العملية الحالية.',
    );
    return;
  }

  if (page == ReceptionPage.search) {
    final result = await Navigator.of(context).push<Object>(
      MaterialPageRoute<Object>(
        builder: (_) => CitizenSearchScreen(
          apiClient: widget.apiClient,
          userName: widget.userName,
          officeName: widget.officeName,
        ),
      ),
    );

    if (!mounted || result == null) return;

    if (result is CitizenModel) {
      _clearFields();
      _provider.selectCitizen(result);
      return;
    }

    if (result is ReceptionPage) {
      await _navigate(result);
    }

    return;
  }

  Navigator.of(context).pop(page);
}


  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String? _required(String? value) {
    return (value ?? '').trim().isEmpty
        ? 'هذا الحقل مطلوب'
        : null;
  }

  void _clearFields() {
    _nationalId.clear();
    _subject.clear();
    _description.clear();
    _notes.clear();

    _typeId = null;
    _departmentId = null;
    _routingMode = null;
  }

  Future<void> _submit() async {
    if (_locked || _provider.citizen == null) return;

    if (!_formKey.currentState!.validate()) return;

    await _provider.submit(
      CreateTransactionModel(
        citizenId: _provider.citizen!.id,
        transactionTypeId: _typeId!,
        subject: _subject.text.trim(),
        description: _description.text.trim(),
        notes: _notes.text.trim().isEmpty
            ? null
            : _notes.text.trim(),
        departmentId: _routingMode == 'manual'
            ? _departmentId
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      roleName: 'موظف النافذة الواحدة',
      userName: widget.userName,
      officeName: widget.officeName,
      selectedItem: 'معاملة جديدة',
      navigationItems: receptionNavigationItems(_navigate),
      child: AnimatedBuilder(
        animation: _provider,
        builder: (context, _) => _buildBody(),
      ),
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
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'الرئيسية  /  إنشاء معاملة جديدة',
                    style: TextStyle(color: AppColors.teal),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'إنشاء معاملة جديدة',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'أدخل بيانات المعاملة وحدد القسم المسؤول عنها.',
                    style: TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 28),

                  if (_provider.createdTransaction != null)
                    _buildSuccess()
                  else ...[
                    _buildCitizenPanel(),
                    const SizedBox(height: 24),

                    if (_provider.isLoading)
                      const Center(
                        child: CircularProgressIndicator(),
                      )
                    else if (!_provider.isReady)
                      AppFormPanel(
                        child: Column(
                          children: [
                            Text(
                              _provider.error ??
                                  'تعذّر تحميل البيانات.',
                            ),
                            TextButton(
                              onPressed: _provider.load,
                              child: const Text('إعادة المحاولة'),
                            ),
                          ],
                        ),
                      )
                    else if (_provider.citizen != null)
                      _buildForm(),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // بطاقة المواطن أو البحث عنه
 
Widget _buildCitizenPanel() {
  final citizen = _provider.citizen;

  if (citizen != null) {
    return CitizenSummaryCard(
      citizen: citizen,
      action: TextButton.icon(
        onPressed: _locked
            ? null
            : () {
                _clearFields();
                _provider.clearCitizen();
              },
        icon: const Icon(Icons.swap_horiz),
        label: const Text('تغيير المواطن'),
      ),
    );
  }

  return AppFormPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NationalIdSearch(
          controller: _nationalId,
          isBusy: _provider.isSearching,
          onSearch: () =>
              _provider.searchCitizen(_nationalId.text),
        ),

        if (_provider.citizenError != null) ...[
          const SizedBox(height: 12),
          Text(
            _provider.citizenError!,
            style: TextStyle(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ],
    ),
  );
}

   
  // نموذج إنشاء المعاملة
  Widget _buildForm() {
    return AppFormPanel(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<int>(
              value: _typeId,
              isExpanded: true,
              decoration: appFormDecoration(
                label: 'نوع المعاملة *',
              ),
              items: _provider.transactionTypes.map((type) {
                return DropdownMenuItem(
                  value: type.id,
                  child: Text(type.name),
                );
              }).toList(),
              onChanged: _locked
                  ? null
                  : (id) {
                      if (id == null) return;

                      final type = _provider.transactionTypes
                          .firstWhere((item) => item.id == id);

                      setState(() {
                        _typeId = id;
                        _routingMode = type.routingMode;
                        _departmentId = null;
                      });
                    },
              validator: (value) {
                if (value == null) return 'اختر نوع المعاملة';

                if (_routingMode != 'manual' &&
                    _routingMode != 'automatic') {
                  return 'نوع المسار غير مدعوم';
                }

                return null;
              },
            ),

            const SizedBox(height: 24),

            TextFormField(
              controller: _subject,
              enabled: !_locked,
              maxLength: 255,
              decoration: appFormDecoration(
                label: 'موضوع المعاملة *',
              ),
              validator: _required,
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _description,
              enabled: !_locked,
              maxLines: 4,
              maxLength: 10000,
              decoration: appFormDecoration(
                label: 'الوصف التفصيلي *',
              ),
              validator: _required,
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _notes,
              enabled: !_locked,
              maxLines: 3,
              maxLength: 10000,
              decoration: appFormDecoration(
                label: 'ملاحظات (اختياري)',
              ),
            ),

            const SizedBox(height: 16),

            if (_routingMode == 'manual') ...[
              DropdownButtonFormField<int>(
                key: ValueKey(_typeId),
                value: _departmentId,
                isExpanded: true,
                decoration: appFormDecoration(
                  label: 'القسم الأول المسؤول *',
                ),
                items: _provider.departments.map((department) {
                  return DropdownMenuItem(
                    value: department.id,
                    child: Text(department.name),
                  );
                }).toList(),
                onChanged: _locked
                    ? null
                    : (value) {
                        setState(() => _departmentId = value);
                      },
                validator: (value) =>
                    value == null ? 'اختر القسم المسؤول' : null,
              ),
              const SizedBox(height: 24),
            ],

            if (_routingMode == 'automatic')
              const AppInfoBanner(
                title: 'مسار تلقائي',
                message:
                    'سيحدد النظام القسم الأول وفق المسار المعتمد.',
              ),

            const SizedBox(height: 16),

            const AppInfoBanner(
              title: 'إشعار إجرائي',
              message:
                  'بعد الإنشاء يولّد النظام رقم تتبع فريداً '
                  'ويرسل المعاملة إلى رئيس القسم المختص.',
            ),

            if (_provider.error != null) ...[
              const SizedBox(height: 16),
              Text(
                _provider.error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],

            const SizedBox(height: 24),

            if (_provider.hasPendingRequest &&
                !_provider.isSubmitting) ...[
              const AppInfoBanner(
                title: 'نتيجة الطلب غير مؤكدة',
                message:
                    'لا تنشئ طلباً جديداً قبل التأكد من نتيجة الطلب السابق.',
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _provider.retry,
                child: const Text('إعادة محاولة نفس الطلب'),
              ),
            ] else
              FilledButton.icon(
                onPressed: _locked ? null : _submit,
                icon: const Icon(Icons.send_outlined),
                label: Text(
                  _provider.isSubmitting
                      ? 'جارٍ إنشاء المعاملة...'
                      : 'إنشاء وإرسال إلى رئيس القسم',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccess() {
    final transaction = _provider.createdTransaction!;

    return AppFormPanel(
      child: Column(
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 60,
            color: AppColors.teal,
          ),
          const SizedBox(height: 16),
          const Text(
            'تم إنشاء المعاملة بنجاح',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 16),
          const Text('رقم التتبع'),
          SelectableText(
            transaction.trackingNumber,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppColors.teal,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              _clearFields();
              _provider.reset();
            },
            child: const Text('إنشاء معاملة أخرى'),
          ),
        ],
      ),
    );
  }
}