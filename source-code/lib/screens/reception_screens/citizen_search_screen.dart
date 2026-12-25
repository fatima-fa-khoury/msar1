
import 'package:flutter/material.dart';

import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/theme/app_theme.dart';

import 'package:msar1/features/reception/citizen_search/citizen_search_service.dart';
import 'package:msar1/features/reception/citizen_search/citizen_search_provider.dart';

import '../widgets/app_shell_responsive.dart';
import '../widgets/app_form_widgets.dart';
import '../widgets/app_info_banner.dart';
import '../widgets/reception_navigation.dart';
import '../widgets/national_id_search.dart';
import '../widgets/citizen_summary_card.dart';
//import 'waiting_transactions_screen.dart';

class CitizenSearchScreen extends StatefulWidget {
  const CitizenSearchScreen({
    super.key,
    required this.apiClient,
    this.userName,
    this.officeName,
  });

  final ApiClient apiClient;
  final String? userName;
  final String? officeName;

  @override
  State<CitizenSearchScreen> createState() =>
      _CitizenSearchScreenState();
}

class _CitizenSearchScreenState
    extends State<CitizenSearchScreen> {

  final _formKey = GlobalKey<FormState>();

  final _nationalId = TextEditingController();
  final _fullName = TextEditingController();
  final _phone = TextEditingController();

  late final CitizenSearchProvider _provider;

  @override
  void initState() {
    super.initState();

    _provider = CitizenSearchProvider(
      CitizenSearchService(widget.apiClient),
    );
  }

  @override
  void dispose() {
    _nationalId.dispose();
    _fullName.dispose();
    _phone.dispose();
    _provider.dispose();
    super.dispose();
  }

  void _search() {
    if (_provider.isBusy) return;

    FocusScope.of(context).unfocus();

    _fullName.clear();
    _phone.clear();

    _provider.search(_nationalId.text);
  }

  void _register() {
    if (_provider.isBusy) return;

    if (_formKey.currentState?.validate() != true) return;

    FocusScope.of(context).unfocus();

    _provider.register(_fullName.text, _phone.text);
  }

  void _selectCitizen() {
    final citizen = _provider.citizen;

    if (citizen == null || _provider.isBusy) return;

    Navigator.of(context).pop(citizen);
  }

  /*Future<void> _navigate(ReceptionPage page) async {
  if (_provider.isBusy ||
      page == ReceptionPage.search) {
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

  // الانتقال إلى إنشاء معاملة
  if (page == ReceptionPage.newTransaction &&
      _provider.citizen != null) {
    _selectCitizen();
    return;
  }

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        page == ReceptionPage.newTransaction
            ? 'يرجى تحديد المواطن أولاً.'
            : 'هذه الصفحة لم تُربط بعد.',
      ),
    ),
  );
}*/

void _navigate(ReceptionPage page) {
  if (_provider.isBusy ||
      page == ReceptionPage.search) {
    return;
  }

  if (page == ReceptionPage.newTransaction &&
      _provider.citizen != null) {
    _selectCitizen();
    return;
  }

  Navigator.of(context).pop(page);
}


  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _provider,
      builder: (context, _) {
        return AppShell(
          roleName: 'موظف النافذة الواحدة',
          userName: widget.userName,
          officeName: widget.officeName,
          selectedItem: 'البحث عن مواطن أو معاملة',
          navigationItems: receptionNavigationItems(_navigate),
          child: _buildBody(),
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
                maxWidth: 1200,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'الرئيسية / البحث وتسجيل المواطن',
                    style: TextStyle(color: AppColors.teal),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'البحث وتسجيل المواطن',
                    style: Theme.of(context)
                        .textTheme.displaySmall,
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'ابدأ بالبحث بالرقم الوطني للتحقق من وجود سجل المواطن.',
                    style: TextStyle(color: AppColors.muted),
                  ),

                  const SizedBox(height: 28),

                  _buildSearchPanel(),

                  if (_provider.isSearching)
                    const Padding(
                      padding: EdgeInsets.all(30),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),

                  if (_provider.error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        _provider.error!,
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme.error,
                        ),
                      ),
                    ),

                  if (_provider.citizen != null) ...[
                    const SizedBox(height: 24),

                    CitizenSummaryCard(
                      citizen: _provider.citizen!,
                      action: FilledButton.icon(
                        onPressed: _selectCitizen,
                        icon: const Icon(
                          Icons.post_add_outlined,
                        ),
                        label: const Text('إنشاء معاملة'),
                      ),
                    ),
                  ],

                  if (_provider.notFound) ...[
                    const SizedBox(height: 24),
                    _buildRegistrationForm(),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // صندوق البحث
  Widget _buildSearchPanel() {
    return AppFormPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NationalIdSearch(
            controller: _nationalId,
            isBusy: _provider.isBusy,
            onSearch: _search,
            onChanged: (_) => _provider.clearResult(),
          ),

          const SizedBox(height: 10),

          const Text(
            'يُستخدم الرقم الوطني كمعرّف فريد للمواطن.',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 20),

          const AppInfoBanner(
            title: 'التحقق من سجل المواطن',
            message:
                'عند إتمام البحث، سيتم جلب بيانات المواطن '
                'المسجل في منظومة مسار، أو إتاحة تسجيل '
                'مواطن جديد في حال عدم وجود سجل سابق.',
            icon: Icons.verified_user_outlined,
          ),
        ],
      ),
    );
  }

  // نموذج تسجيل مواطن جديد
  Widget _buildRegistrationForm() {
    return AppFormPanel(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppInfoBanner(
              title: 'المواطن غير مسجل',
              message:
                  'لم يتم العثور على سجل بهذا الرقم الوطني. '
                  'يرجى إدخال بيانات المواطن لتسجيله.',
              icon: Icons.person_add_outlined,
            ),

            const SizedBox(height: 24),

            Text(
              'تسجيل مواطن جديد',
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 20),

            TextFormField(
              key: ValueKey(_provider.searchedNationalId),
              initialValue: _provider.searchedNationalId,
              readOnly: true,
              decoration: appFormDecoration(
                label: 'الرقم الوطني',
              ),
            ),

            const SizedBox(height: 18),

            TextFormField(
              controller: _fullName,
              enabled: !_provider.isBusy,
              maxLength: 255,
              decoration: appFormDecoration(
                label: 'الاسم الكامل *',
              ),
              validator: (value) =>
                  (value ?? '').trim().isEmpty
                      ? 'يرجى إدخال الاسم الكامل.'
                      : null,
            ),

            const SizedBox(height: 18),

            TextFormField(
              controller: _phone,
              enabled: !_provider.isBusy,
              keyboardType: TextInputType.phone,
              maxLength: 30,
              decoration: appFormDecoration(
                label: 'رقم الهاتف *',
              ),
              validator: (value) =>
                  (value ?? '').trim().isEmpty
                      ? 'يرجى إدخال رقم الهاتف.'
                      : null,
            ),

            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: _provider.isBusy ? null : _register,
              icon: const Icon(Icons.person_add_outlined),
              label: Text(
                _provider.isRegistering
                    ? 'جارٍ تسجيل المواطن...'
                    : 'حفظ بيانات المواطن',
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
}
