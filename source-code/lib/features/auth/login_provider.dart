import 'package:flutter/foundation.dart';
import 'package:msar1/core/network/api_client.dart';

import 'login_service.dart';

class LoginProvider extends ChangeNotifier {
  LoginProvider(this._service);

  final LoginService _service;

  bool _isLoading = false;
  bool _disposed = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<Map<String, dynamic>?> login(String email, String password) async {
    if (_isLoading || _disposed) return null;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      return await _service.loginWithEmail(email, password);
    } on ApiException catch (e) {
      _error = _messageFor(e);
    } catch (_) {
      _error = 'تعذّر تسجيل الدخول. حاول مرة أخرى.';
    } finally {
      _isLoading = false;
      if (!_disposed) notifyListeners();
    }

    return null;
  }

  String _messageFor(ApiException error) {
    switch (error.statusCode) {
      case 401:
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
      case 403:
        return 'هذا الحساب غير مخوّل بالدخول.';
      case 429:
        return 'تجاوزت عدد محاولات الدخول. انتظر قليلاً ثم حاول مجدداً.';
      case 422:
        for (final messages in error.errors?.values ?? const []) {
          if (messages is List) {
            for (final message in messages) {
              if (message is String && message.isNotEmpty) return message;
            }
          }
        }
        return error.message;
      default:
        return error.message;
    }
  }

  void clearError() {
    if (_error == null || _disposed) return;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}