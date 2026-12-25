
import 'package:flutter/foundation.dart';
import 'logout_service.dart';

class LogoutProvider extends ChangeNotifier {
  LogoutProvider(this._service);

  final LogoutService _service;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> logout() async {
    if (_isLoading) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _service.logout();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
