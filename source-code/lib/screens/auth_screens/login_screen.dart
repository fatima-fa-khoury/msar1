import '../../core/theme/geometric_background.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../features/auth/login_provider.dart';

import '../../core/theme/department_head_theme.dart';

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

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  static const _logo = AssetImage('assets/branding/logo.png');
  static const _background = AssetImage(
    'assets/branding/login-homs-background.jpg',
  );

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4500),
    animationBehavior: AnimationBehavior.preserve,
  );

  bool _introStarted = false;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  bool _hidePassword = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_introStarted || !_intro.isDismissed) return;
    _introStarted = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else {
      _startIntro();
    }
  }

  Future<void> _startIntro() async {
    await precacheImage(_logo, context);
    if (!mounted) return;

    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_intro.isDismissed) return;

    _intro.forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: DepartmentHeadTheme.light,
    child: ListenableBuilder(
      listenable: widget.provider,
      builder: (context, _) => _buildLogin(context),
    ),
  );

  Widget _buildLogin(BuildContext context) {
    final authProvider = widget.provider;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                DepartmentHeadColors.forestDeep,
                DepartmentHeadColors.forest,
              ],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const _LoginBackdrop(image: _background),
              const Positioned.fill(
                child: IgnorePointer(
                  child: GeometricBackground(
                    dark: true,
                    child: SizedBox.expand(),
                  ),
                ),
              ),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final height = constraints.maxHeight;
                    final logoSize = math.min(
                      width * 0.8,
                      width < 600 ? 150.0 : 250.0,
                    );
                    final largeLogoSize = math.min(
                      560.0,
                      math.min(width * 0.8, height * 0.8),
                    );

                    const gap = 8.0;
                    const referenceCardHeight = 511.0;
                    final top = math.max(
                      16.0,
                      (height - logoSize - gap - referenceCardHeight) / 2 - 24,
                    );
                    final logoOffset = height / 2 - top - logoSize / 2;
                    final cardOffset = math.max(
                      0.0,
                      height - top - logoSize - gap,
                    );

                    return AnimatedBuilder(
                      animation: _intro,
                      child: _buildLoginCard(authProvider),
                      builder: (context, card) {
                        final time = _intro.value;
                        final ready = time >= 1;

                        final approach = const Interval(
                          0,
                          1100 / 4500,
                          curve: Cubic(0.25, 0.47, 0.18, 1),
                        ).transform(time);
                        final lift = const Interval(
                          1530 / 4500,
                          2480 / 4500,
                          curve: Cubic(0.57, 0, 0.19, 1),
                        ).transform(time);
                        final logoFade = const Interval(
                          0,
                          330 / 4500,
                        ).transform(time);
                        final cardRise = const Interval(
                          2550 / 4500,
                          1,
                          curve: Cubic(0.24, 0.40, 0.28, 1),
                        ).transform(time);
                        final cardFade = const Interval(
                          2550 / 4500,
                          1,
                          curve: Cubic(0.30, 0.14, 0.58, 1),
                        ).transform(time);

                        final logoScale =
                            (0.075 + 0.925 * approach) *
                            (1 + (largeLogoSize / logoSize - 1) * (1 - lift));

                        return SingleChildScrollView(
                          physics: ready
                              ? null
                              : const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(16, top, 16, 24),
                          child: Column(
                            children: [
                              Transform.translate(
                                offset: Offset(0, logoOffset * (1 - lift)),
                                child: Transform.scale(
                                  scale: logoScale,
                                  child: Opacity(
                                    opacity: 0.32 + 0.68 * logoFade,
                                    child: SizedBox.square(
                                      dimension: logoSize,
                                      child: const Image(
                                        image: _logo,
                                        fit: BoxFit.contain,
                                        semanticLabel: 'شعار محافظة حمص',
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: gap),
                              Transform.translate(
                                offset: Offset(0, cardOffset * (1 - cardRise)),
                                child: Opacity(
                                  opacity: cardFade,
                                  child: ExcludeFocus(
                                    excluding: !ready,
                                    child: IgnorePointer(
                                      ignoring: !ready,
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 480,
                                        ),
                                        child: card,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoginCard(LoginProvider authProvider) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFFAF8F4),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55001A17),
            blurRadius: 32,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 5,
            color: DepartmentHeadColors.wheat,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 20, 28, 24),
            child: AutofillGroup(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCardHeader(),
                    const SizedBox(height: 24),
                    _buildEmailField(),
                    const SizedBox(height: 16),
                    _buildPasswordField(),
                    const SizedBox(height: 18),
                    _buildErrorMessage(authProvider.error),
                    if (authProvider.error != null) const SizedBox(height: 16),
                    _buildLoginButton(authProvider),
                    const SizedBox(height: 24),
                    _buildInternalSystemNotice(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardHeader() {
    return Center(
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: const Row(
              children: [
                Expanded(child: _GoldRule()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'مسار',
                    style: TextStyle(
                      color: DepartmentHeadColors.forestDeep,
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(child: _GoldRule(diamondAtEnd: true)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Semantics(
            header: true,
            child: const Text(
              'تسجيل الدخول',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: DepartmentHeadColors.forestDeep,
                fontSize: 30,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'نظام تتبع وتحليل حركة معاملات المواطنين',
            textAlign: TextAlign.center,
            style: TextStyle(color: DepartmentHeadColors.muted, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildEmailField() {
    return _LoginField(
      label: 'البريد الإلكتروني',
      child: TextFormField(
        controller: _emailController,
        enabled: !widget.provider.isLoading,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.right,
        autocorrect: false,
        enableSuggestions: false,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.username, AutofillHints.email],
        onChanged: (_) {
          widget.provider.clearError();
        },
        validator: (value) {
          final email = value?.trim() ?? '';

          if (email.isEmpty) {
            return 'يرجى إدخال البريد الإلكتروني';
          }

          if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
            return 'صيغة البريد الإلكتروني غير صحيحة';
          }

          return null;
        },
        decoration: _inputDecoration(Icons.mail_outline),
      ),
    );
  }

  Widget _buildPasswordField() {
    return _LoginField(
      label: 'كلمة المرور',
      child: TextFormField(
        controller: _passwordController,
        enabled: !widget.provider.isLoading,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.right,
        autocorrect: false,
        enableSuggestions: false,
        obscureText: _hidePassword,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.password],
        onChanged: (_) {
          widget.provider.clearError();
        },
        onFieldSubmitted: (_) {
          _submitLogin();
        },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'يرجى إدخال كلمة المرور';
          }

          return null;
        },
        decoration: _inputDecoration(
          Icons.lock_outline,
          suffixIcon: IconButton(
            tooltip: _hidePassword ? 'عرض كلمة المرور' : 'إخفاء كلمة المرور',
            onPressed: () {
              setState(() {
                _hidePassword = !_hidePassword;
              });
            },
            icon: Icon(
              _hidePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: DepartmentHeadColors.forest,
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(IconData icon, {Widget? suffixIcon}) {
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
      borderSide: BorderSide(color: Color(0xFFCCCBBE)),
    );

    return InputDecoration(
      prefixIcon: Icon(icon, color: DepartmentHeadColors.forest),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF0EFE8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(
          color: DepartmentHeadColors.forest,
          width: 1.5,
        ),
      ),
      errorBorder: border.copyWith(
        borderSide: const BorderSide(color: DepartmentHeadColors.umber),
      ),
      focusedErrorBorder: border.copyWith(
        borderSide: const BorderSide(
          color: DepartmentHeadColors.umber,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildErrorMessage(String? errorMessage) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: errorMessage == null
          ? const SizedBox.shrink()
          : Container(
              key: ValueKey(errorMessage),
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: DepartmentHeadColors.umberTint,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: DepartmentHeadColors.umber.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 20),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      errorMessage,
                      style: const TextStyle(
                        color: DepartmentHeadColors.umber,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildLoginButton(LoginProvider authProvider) {
    final isBusy = authProvider.isLoading;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: isBusy ? null : _submitLogin,
          style: FilledButton.styleFrom(
            backgroundColor: DepartmentHeadColors.forest,
            foregroundColor: Colors.white,
            disabledBackgroundColor: DepartmentHeadColors.forestDeep.withValues(
              alpha: 0.65,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: isBusy
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'تسجيل الدخول',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Icon(
                      Icons.arrow_back,
                      size: 21,
                      textDirection: TextDirection.ltr,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildInternalSystemNotice() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.verified_user_outlined,
          color: DepartmentHeadColors.forest,
          size: 20,
        ),
        SizedBox(width: 8),
        Flexible(
          child: Text(
            'نظام داخلي مخصص للمستخدمين المخولين',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: DepartmentHeadColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submitLogin() async {
    if (widget.provider.isLoading) return;
    FocusScope.of(context).unfocus();
    widget.provider.clearError();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final user = await widget.provider.login(
      _emailController.text.trim(),
      _passwordController.text,
    );
    if (!mounted || user == null) return;
    _passwordController.clear();
    widget.onAuthenticated(user);
  }
}

class _LoginBackdrop extends StatelessWidget {
  const _LoginBackdrop({required this.image});

  final ImageProvider image;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final artwork = Image(
            image: image,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.fill,
          );
          final isWide =
              constraints.maxWidth >= 720 &&
              constraints.maxWidth / constraints.maxHeight >= 1.3;
          if (isWide) return artwork;

          return Align(
            alignment: Alignment.bottomCenter,
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.white],
                  stops: [0.32, 0.65],
                ).createShader(bounds),
                child: artwork,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GoldRule extends StatelessWidget {
  const _GoldRule({this.diamondAtEnd = false});

  final bool diamondAtEnd;

  @override
  Widget build(BuildContext context) {
    final diamond = Transform.rotate(
      angle: math.pi / 4,
      child: const SizedBox.square(
        dimension: 7,
        child: ColoredBox(color: DepartmentHeadColors.wheat),
      ),
    );
    const line = Expanded(
      child: SizedBox(
        height: 1.5,
        child: ColoredBox(color: DepartmentHeadColors.wheat),
      ),
    );
    return Row(children: diamondAtEnd ? [line, diamond] : [diamond, line]);
  }
}

class _LoginField extends StatelessWidget {
  const _LoginField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: const TextStyle(
              color: DepartmentHeadColors.forestDeep,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Semantics(label: label, child: child),
      ],
    );
  }
}
