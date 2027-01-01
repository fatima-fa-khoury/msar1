import 'package:flutter/material.dart';
import 'package:msar1/core/theme/app_theme.dart';

import '../../features/auth/login_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.provider,
    required this.onAuthenticated,
  });

  final LoginProvider provider;
  final ValueChanged<Map<String, dynamic>> onAuthenticated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  bool _hidePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.provider.isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final user = await widget.provider.login(_email.text, _password.text);
    if (!mounted || user == null) return;

    _password.clear();
    widget.onAuthenticated(user);
  }

  @override
 /* Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, viewport) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: viewport.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const _LoginHeader(),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 24,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: _buildCard(context, viewport.maxWidth),
                          ),
                        ),
                      ),
                      const _LoginFooter(),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }*/
@override
Widget build(BuildContext context) {
  return Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) {
            final cardWidth = (viewport.maxWidth - 32)
                .clamp(0.0, 480.0)
                .toDouble();

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: viewport.maxHeight,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const _LoginHeader(),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: SizedBox(
                          width: cardWidth,
                          child: _buildCard(context, viewport.maxWidth),
                        ),
                      ),
                    ),
                    const _LoginFooter(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

  Widget _buildCard(BuildContext context, double screenWidth) {
    final theme = Theme.of(context);
    final sidePadding = screenWidth < 420 ? 20.0 : 36.0;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withAlpha(16),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(
            height: 6,
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.teal, AppColors.navy],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(sidePadding, 34, sidePadding, 36),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: _panel(AppColors.paleBlue),
                  child: const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.navy,
                    size: 29,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'تسجيل الدخول',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'نظام تتبع وتحليل حركة معاملات المواطنين',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: AppColors.muted),
                ),
                const SizedBox(height: 28),
                ListenableBuilder(
                  listenable: widget.provider,
                  builder: (context, _) => _buildForm(context),
                ),
                const SizedBox(height: 24),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 20),
                const _Badge(
                  text: 'نظام داخلي مخصص للمستخدمين المخولين',
                  icon: Icons.info_outline,
                  fullWidth: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final provider = widget.provider;
    final colors = Theme.of(context).colorScheme;
    const labelStyle = TextStyle(
      fontSize: 14,
      color: AppColors.navy,
      fontWeight: FontWeight.w600,
    );

    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('البريد الإلكتروني', style: labelStyle),
            const SizedBox(height: 8),
            TextFormField(
              controller: _email,
              enabled: !provider.isLoading,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
              autofillHints: const [AutofillHints.username],
              autocorrect: false,
              enableSuggestions: false,
              decoration: _input(
                hint: 'أدخل بريدك الإلكتروني',
                icon: Icons.person_outline_rounded,
              ),
              validator: (value) {
                final email = (value ?? '').trim();
                if (email.isEmpty) return 'أدخل بريدك الإلكتروني.';
                if (!_emailPattern.hasMatch(email)) {
                  return 'أدخل بريداً إلكترونياً صحيحاً.';
                }
                return null;
              },
              onChanged: (_) => provider.clearError(),
            ),
            const SizedBox(height: 18),
            const Text('كلمة المرور', style: labelStyle),
            const SizedBox(height: 8),
            TextFormField(
              controller: _password,
              enabled: !provider.isLoading,
              obscureText: _hidePassword,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
              autocorrect: false,
              enableSuggestions: false,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: _input(
                hint: '••••••••',
                icon: Icons.lock_outline_rounded,
                suffix: IconButton(
                  tooltip: _hidePassword ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
                  onPressed: () {
                    setState(() => _hidePassword = !_hidePassword);
                  },
                  icon: Icon(
                    _hidePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 19,
                    color: AppColors.muted,
                  ),
                ),
              ),
              validator: (value) =>
                  (value ?? '').isEmpty ? 'أدخل كلمة المرور.' : null,
              onChanged: (_) => provider.clearError(),
            ),
            if (provider.error != null) ...[
              const SizedBox(height: 10),
              Semantics(
                liveRegion: true,
                child: Text(
                  provider.error!,
                  style: TextStyle(color: colors.error),
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: provider.isLoading ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.navy,
                foregroundColor: colors.onPrimary,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: provider.isLoading
                  ? const SizedBox.square(
                      dimension: 21,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.navy,
                        semanticsLabel: 'جارٍ تسجيل الدخول',
                      ),
                    )
                  : const Text(
                      'تسجيل الدخول',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _input({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border),
    );

    return InputDecoration(
      hintText: hint,
      hintTextDirection: TextDirection.rtl,
      hintStyle: const TextStyle(fontSize: 14, color: AppColors.navy),
      filled: true,
      fillColor: AppColors.paleBlue,
      prefixIcon: Icon(icon, size: 19, color: AppColors.muted),
      suffixIcon: suffix,
      border: outline,
      enabledBorder: outline,
      focusedBorder: outline.copyWith(
        borderSide: const BorderSide(color: AppColors.teal, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
    );
  }
}

BoxDecoration _panel(Color background) {
  return BoxDecoration(
    color: background,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: AppColors.border),
  );
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.text,
    required this.icon,
    this.fullWidth = false,
  });

  final String text;
  final IconData icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: fullWidth ? 8 : 6),
      decoration: _panel(fullWidth ? AppColors.canvas : AppColors.paleBlue),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: AppColors.navy),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: fullWidth ? 14 : 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        border: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 18,
        runSpacing: 10,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Λ',
                  style: TextStyle(
                    color: colors.onPrimary,
                    fontSize: 23,
                    height: 1,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: AppColors.mint,
                    decorationThickness: 2,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'مسار',
                            style: TextStyle(
                              fontSize: 22,
                              color: AppColors.navy,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          TextSpan(text: ' | ', style: TextStyle(color: AppColors.border)),
                          TextSpan(
                            text: 'MASAR',
                            style: TextStyle(
                              color: AppColors.teal,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'منظومة إدارة وتتبع معاملات المواطنين',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const _Badge(
            text: 'بوابة النفاذ الداخلي الموحد',
            icon: Icons.verified_user_outlined,
          ),
        ],
      ),
    );
  }
}

class _LoginFooter extends StatelessWidget {
  const _LoginFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: const Text(
        'نظام مسار الموحد لإدارة وتتبع المعاملات • واجهة مستخدم متوافقة مع معايير الأمان الحكومية',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12, color: AppColors.muted),
      ),
    );
  }
}