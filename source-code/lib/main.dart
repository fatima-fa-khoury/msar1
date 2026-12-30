import 'package:msar1/screens/department_head_screens/department_head_home_screen.dart';
import 'package:msar1/features/department_head/department_head_service.dart';
import 'package:msar1/core/theme/department_head_theme.dart';

import 'package:flutter/material.dart';

import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/theme/app_theme.dart';
import 'package:msar1/features/auth/login_provider.dart';
import 'package:msar1/screens/auth_screens/login_screen.dart';
import 'package:msar1/features/auth/login_service.dart';
import 'package:msar1/screens/reception_screens/reception_home_screen.dart';
import 'package:msar1/core/network/session_storage.dart';
import 'package:msar1/core/network/api_constants.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _LoginEntry(),
    ),
  );
}

class _LoginEntry extends StatefulWidget {
  const _LoginEntry({this.skipRestore = false});
  final bool skipRestore;

  @override
  State<_LoginEntry> createState() => _LoginEntryState();
}

class _LoginEntryState extends State<_LoginEntry> {
  final _api = ApiClient();

  late final _loginProvider = LoginProvider(LoginService(_api));

  late final _headService = DepartmentHeadService(apiClient: _api);
  Map<String, dynamic>? _headUser;
  bool _showReception = false;
  bool _isCheckingSession = true;
  String? _sessionError;

  @override
  void initState() {
    super.initState();
    if (widget.skipRestore) {
      _isCheckingSession = false;
    } else {
      _restoreSession();
    }
  }

  Future<void> _restoreSession() async {
    if (!mounted) return;

    setState(() {
      _isCheckingSession = true;
      _sessionError = null;
    });

    try {
      final token = await SessionStorage.getToken();

      if (token == null || token.isEmpty) return;

      _api.setAccessToken(token);

      final response = await _api.get(ApiConstants.authMe);

      final user = response['user'];

      if (user is! Map<String, dynamic>) {
        throw const FormatException();
      }

      final roles = user['roles'];

      if (user['is_active'] == true &&
          roles is List &&
          roles.contains('receptionist')) {
        _api.setCurrentUser(user);
        if (mounted) {
          setState(() => _showReception = true);
        }
      } else if (user['is_active'] == true &&
          roles is List &&
          roles.contains('department_head') &&
          user['department'] is Map) {
        _headService.token = token;
        if (mounted) setState(() => _headUser = user);
      } else {
        await _clearSession();
      }
    } on ApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        await _clearSession();
      } else {
        _sessionError = e.message;
      }
    } catch (_) {
      _sessionError = 'تعذّر استعادة جلسة العمل.';
    } finally {
      if (mounted) {
        setState(() => _isCheckingSession = false);
      }
    }
  }

  Future<void> _clearSession() async {
    _headService.token = null;
    _api.clearAccessToken();
    await SessionStorage.clearToken();
  }

  Future<void> _onAuthenticated(Map<String, dynamic> user) async {
    final roles = user['roles'];

    if (roles is List && roles.contains('receptionist')) {
      _api.setCurrentUser(user);

      setState(() => _showReception = true);

      return;
    }

    if (user['is_active'] == true &&
        roles is List &&
        roles.contains('department_head') &&
        user['department'] is Map) {
      _headService.token = await SessionStorage.getToken();
      if (mounted) setState(() => _headUser = user);
      return;
    }

    await _clearSession();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('واجهة هذا الدور غير مربوطة بعد.')),
    );
  }

  Future<void> _onLogout() async {
    await _clearSession();

    if (!mounted) return;

    setState(() {
      _headUser = null;
      _showReception = false;
      _sessionError = null;
    });
  }

  bool _endingHeadSession = false;
  Future<void> _onHeadLogout() async {
    if (_endingHeadSession) return;
    _endingHeadSession = true;
    try {
      await _clearSession();
    } catch (_) {
      // The in-memory token was already cleared; never keep sensitive routes open.
    } finally {
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil<void>(
          MaterialPageRoute(
            builder: (_) => const _LoginEntry(skipRestore: true),
          ),
          (_) => false,
        );
      }
    }
  }

  @override
  void dispose() {
    _loginProvider.dispose();
    _headService.dispose();
    _api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingSession) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.teal)),
      );
    }

    if (_sessionError != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_sessionError!),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _restoreSession,
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    if (_headUser != null) {
      return Theme(
        data: DepartmentHeadTheme.light,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: DepartmentHeadHomeScreen(
            service: _headService,
            user: _headUser!,
            onLogout: _onHeadLogout,
          ),
        ),
      );
    }

    if (_showReception) {
      return ReceptionHomeScreen(apiClient: _api, onLogout: _onLogout);
    }

    return LoginScreen(
      provider: _loginProvider,
      onAuthenticated: _onAuthenticated,
    );
  }
}
