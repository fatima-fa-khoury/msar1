import 'package:flutter/foundation.dart';
import '../../core/network/api_client.dart';
import 'profile_service.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider(ProfileService service) : this.fromLoader(service.getProfile);

  ProfileProvider.fromLoader(this._load, {Map<String, dynamic>? initialUser})
    : _user = initialUser;

  final Future<Map<String, dynamic>> Function() _load;
  bool _disposed = false;

  Map<String, dynamic>? _user;
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic>? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadProfile() async {
    if (_isLoading || _disposed) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _load();
      if (!_disposed) _user = user;
    } on ApiException catch (e) {
      if (!_disposed) _error = e.message;
    } catch (_) {
      if (!_disposed) _error = 'تعذّر تحديث بيانات الحساب. حاول مرة أخرى.';
    } finally {
      _isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
