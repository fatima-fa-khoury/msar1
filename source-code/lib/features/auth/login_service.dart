import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/network/api_constants.dart';
import 'package:msar1/core/network/session_storage.dart';


class LoginService {
  const LoginService(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> loginWithEmail(
    String email,
    String password,
  ) async {
    final response = await _api.post(ApiConstants.authLogin, {
      'email': email.trim(),
      'password': password,
    });

    if (response is! Map<String, dynamic>) {
      throw const ApiException('تعذّرت قراءة رد تسجيل الدخول.');
    }

    final token = response['access_token'];
    final user = response['user'];

    if (token is! String ||
        token.trim().isEmpty ||
        user is! Map<String, dynamic> ||
        user['is_active'] != true) {
      throw const ApiException('تعذّرت قراءة جلسة المستخدم.');
    }

    final roles = user['roles'];
    if (roles is! List || roles.any((role) => role is! String)) {
      throw const ApiException('تعذّرت قراءة أدوار المستخدم.');
    }

   await SessionStorage.saveToken(token.trim());
_api.setAccessToken(token.trim());

return user;
  }
}