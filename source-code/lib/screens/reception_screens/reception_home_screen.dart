
import 'package:flutter/material.dart';
import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/models/reception/reception_home_data.dart';
import 'package:msar1/core/theme/app_theme.dart';
import 'package:msar1/features/reception/home/reception_home_provider.dart';
import 'package:msar1/features/reception/home/reception_home_service.dart';
import 'package:msar1/screens/widgets/app_shell_responsive.dart';
import 'package:msar1/screens/widgets/quick_action_card.dart';
import 'package:msar1/screens/widgets/app_info_banner.dart';
import 'create_transaction_screen.dart';
import '../widgets/reception_navigation.dart';
import 'citizen_search_screen.dart';
import 'package:msar1/core/models/reception/citizen_model.dart';
import 'waiting_transactions_screen.dart';
import 'completed_transactions_screen.dart';
import '../auth_screens/profile_screen.dart';

import 'package:msar1/features/auth/logout_service.dart';
import 'package:msar1/features/auth/logout_provider.dart';
import 'package:msar1/screens/widgets/logout_dialog.dart';



class ReceptionHomeScreen extends StatefulWidget {
  const ReceptionHomeScreen({
    super.key,
    required this.apiClient,
    this.onNavigate,
    required this.onLogout,
  });

  final ApiClient apiClient;
  final ValueChanged<ReceptionPage>? onNavigate;
  final Future<void> Function() onLogout;
  @override
  State<ReceptionHomeScreen> createState() =>
      _ReceptionHomeScreenState();
}


class _ReceptionHomeScreenState
    extends State<ReceptionHomeScreen> {
  late final ReceptionHomeProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = ReceptionHomeProvider( ReceptionHomeService(widget.apiClient),);
    _provider.load();
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

 
Future<void> _navigate(
  ReceptionPage page, {
  CitizenModel? initialCitizen,
}) async {
  if (!mounted) return;

  if (page == ReceptionPage.logout) {
    await _handleLogout();
    return;
  }

  if (page == ReceptionPage.home) return;

  if (widget.onNavigate != null) {
    widget.onNavigate!(page);
    return;
  }

  final userName = _provider.data?.employeeName;
  final officeName = _provider.data?.officeName;

  Object? result;

  switch (page) {
    case ReceptionPage.home:
    case ReceptionPage.logout:
      return;

    case ReceptionPage.profile:
      result = await Navigator.of(context).push<ReceptionPage>(
        MaterialPageRoute<ReceptionPage>(
          builder: (_) => ProfileScreen(
            apiClient: widget.apiClient,
            userName: userName,
            officeName: officeName,
          ),
        ),
      );
      break;

    case ReceptionPage.completed:
      result = await openCompletedTransactions(
        context,
        apiClient: widget.apiClient,
        userName: userName,
        officeName: officeName,
      );
      break;

    case ReceptionPage.waiting:
      result = await Navigator.of(context).push<ReceptionPage>(
        MaterialPageRoute<ReceptionPage>(
          builder: (_) => WaitingTransactionsScreen(
            apiClient: widget.apiClient,
            userName: userName,
            officeName: officeName,
          ),
        ),
      );
      break;

    case ReceptionPage.search:
      result = await Navigator.of(context).push<Object>(
        MaterialPageRoute<Object>(
          builder: (_) => CitizenSearchScreen(
            apiClient: widget.apiClient,
            userName: userName,
            officeName: officeName,
          ),
        ),
      );
      break;

    case ReceptionPage.newTransaction:
      result = await Navigator.of(context).push<ReceptionPage>(
        MaterialPageRoute<ReceptionPage>(
          builder: (_) => CreateTransactionScreen(
            apiClient: widget.apiClient,
            userName: userName,
            officeName: officeName,
            initialCitizen: initialCitizen,
          ),
        ),
      );
      break;
  }

  if (!mounted || result == null) return;

  if (result is ReceptionPage) {
    await _navigate(result);
  } else if (result is CitizenModel) {
    await _navigate(
      ReceptionPage.newTransaction,
      initialCitizen: result,
    );
  }
}

    

  



Future<void> _handleLogout() async {
  final confirmed = await showLogoutDialog(context);

  if (!mounted || !confirmed) return;

  final logoutProvider = LogoutProvider(
    LogoutService(widget.apiClient),
  );

  try {
    final success = await logoutProvider.logout();

    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            logoutProvider.error ?? 'تعذر تسجيل الخروج',
          ),
        ),
      );
      return;
    }

    await widget.onLogout();
  } finally {
    logoutProvider.dispose();
  }
}


 

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _provider,
      builder: (context, _) {
        final data = _provider.data;

        return AppShell(
          roleName: data?.roleName ?? 'موظف النافذة الواحدة',
          userName: data?.employeeName,
          officeName: data?.officeName,
          selectedItem: 'الرئيسية',
         // navigationItems: _navigationItems,
         navigationItems: receptionNavigationItems(_navigate),
          child: _buildBody(data),
        );
      },
    );
  }

  Widget _buildBody(ReceptionHomeData? data) {
    if (_provider.isLoading && data == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_provider.error != null && data == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_provider.error!),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _provider.load,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }

    if (data == null) {
      return const SizedBox.shrink();
    }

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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeading(data),
                  const SizedBox(height: 32),
                  _buildActions(),
                  const SizedBox(height: 36),
                  const AppInfoBanner(
                    title: 'إشعار إجرائي',
                    message:
                        'المعاملة الجديدة تُرسل مباشرة بعد إنشائها '
                        'إلى رئيس القسم المختص لإجراء الفحص '
                        'والاعتماد والتوجيه وفق الإجراءات المعتمدة.',
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeading(ReceptionHomeData data) {
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'بوابة موظف النافذة الواحدة',
          style: TextStyle(
            color: AppColors.teal,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'الرئيسية',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: 30,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'إدارة تسجيل معاملات المواطنين ومتابعة '
          'ما يعود إلى النافذة الواحدة.',
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 15,
          ),
        ),
      ],
    );

    final session = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.calendar_today_outlined,
            color: AppColors.teal,
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.sessionTitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.navy,
                  ),
                ),
                Text(
                  data.sessionDescription,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 740) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title,
              const SizedBox(height: 18),
              session,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: title),
            const SizedBox(width: 20),
            session,
          ],
        );
      },
    );
  }

  Widget _buildActions() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 24.0;
        final compact = constraints.maxWidth < 760;

        final cardWidth = compact
            ? constraints.maxWidth
            : (constraints.maxWidth - gap) / 2;

        final cards = [
          QuickActionCard(
            title: 'إنشاء معاملة جديدة',
            description: 'يبدأ تسجيل المواطن والمعاملة.',
            badge: 'إجراء رئيسي',
            icon: Icons.post_add_outlined,
            buttonText: 'بدء التسجيل',
            buttonIcon: Icons.arrow_back,
            buttonColor: AppColors.navy,
            compact: compact,
            onPressed: () =>
                _navigate(ReceptionPage.newTransaction),
          ),
          QuickActionCard(
            title: 'البحث عن مواطن أو معاملة',
            description:
                'للبحث بالرقم الوطني أو رقم تتبع المعاملة.',
            badge: 'سجل البيانات',
            icon: Icons.person_search_outlined,
            buttonText: 'فتح البحث',
            buttonIcon: Icons.search,
            buttonColor: AppColors.paleBlue,
            compact: compact,
            onPressed: () =>
                _navigate(ReceptionPage.search),
          ),
          QuickActionCard(
            title: 'معاملات بانتظار المواطن',
            description:
                'لاستلام النواقص ثم إعادة المعاملة '
                'إلى رئيس القسم نفسه.',
            badge: 'نواقص وتعديل',
            icon: Icons.pending_actions_outlined,
            buttonText: 'عرض النواقص',
            buttonIcon: Icons.report_outlined,
            buttonColor: AppColors.paleBlue,
            compact: compact,
            onPressed: () =>
                _navigate(ReceptionPage.waiting),
          ),
          QuickActionCard(
            title: 'المعاملات المنجزة والاستفسار',
            description:
                'للاستعلام عن المعاملة المنجزة '
                'وتأكيد تسليمها للمواطن.',
            badge: 'تسليم واعتماد',
            icon: Icons.verified_outlined,
            buttonText: 'تسليم واستفسار',
            buttonIcon: Icons.how_to_reg_outlined,
            buttonColor: AppColors.teal,
            compact: compact,
            onPressed: () =>
                _navigate(ReceptionPage.completed),
          ),
        ];

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards)
              SizedBox(
                width: cardWidth,
                child: card,
              ),
          ],
        );
      },
    );
  }


}
