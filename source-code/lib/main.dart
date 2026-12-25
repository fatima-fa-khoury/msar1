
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
  const _LoginEntry();

  @override
  State<_LoginEntry> createState() => _LoginEntryState();

 
}


class _LoginEntryState extends State<_LoginEntry> {
  final _api = ApiClient();

  late final _loginProvider =
      LoginProvider(LoginService(_api));

  bool _showReception = false;
  bool _isCheckingSession = true;
  String? _sessionError;

  @override
  void initState() {
    super.initState();
    _restoreSession();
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

      final response = await _api.get(
        ApiConstants.authMe,
      );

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
    _api.clearAccessToken();
    await SessionStorage.clearToken();
  }

  Future<void> _onAuthenticated(
    Map<String, dynamic> user,
  ) async {
    final roles = user['roles'];

    if (roles is List &&
        roles.contains('receptionist')) {
      _api.setCurrentUser(user);

      setState(() => _showReception = true);

      return;
    }

    await _clearSession();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'واجهة هذا الدور غير مربوطة بعد.',
        ),
      ),
    );
  }

Future<void> _onLogout() async {
  await _clearSession();

  if (!mounted) return;

  setState(() {
    _showReception = false;
    _sessionError = null;
  });
}


  @override
  void dispose() {
    _loginProvider.dispose();
    _api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingSession) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.teal,
          ),
        ),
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

    if (_showReception) {
  return ReceptionHomeScreen(
    apiClient: _api,
    onLogout: _onLogout,
  );
}

    return LoginScreen(
      provider: _loginProvider,
      onAuthenticated: _onAuthenticated,
    );
  }
}



