
import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/network/api_constants.dart';

class LogoutService {
  const LogoutService(this._api);

  final ApiClient _api;

  Future<void> logout() async {
    await _api.post(
      ApiConstants.authLogout,
      <String, dynamic>{},
    );
  }
}
