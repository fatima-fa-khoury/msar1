import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'department_head_service.dart';

/// Implemented by the Firebase adapter once the platform project is configured.
abstract class DepartmentHeadPushBridge {
  String get platform;
  Future<bool> hasPermission();
  Future<bool> requestPermission();
  Future<String?> getToken();
  Future<void> deleteToken();
  Stream<String> get tokenRefresh;
  Stream<Map<String, dynamic>> get messages;
  Stream<Map<String, dynamic>> get opened;
  Future<Map<String, dynamic>?> initialMessage();
}

class DepartmentHeadPushProvider extends ChangeNotifier {
  DepartmentHeadPushProvider(
    this.service, {
    this.bridge,
    required this.onOpenTransaction,
    required this.onMessage,
  }) {
    service.addListener(_sessionChanged);
  }
  final DepartmentHeadService service;
  final DepartmentHeadPushBridge? bridge;
  final Future<void> Function(dynamic) onOpenTransaction;
  final VoidCallback onMessage;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  bool busy = false, enabled = false, _disposed = false;
  int _generation = 0;
  Future<void> _registration = Future<void>.value();
  String? error;
  bool get available => bridge != null;
  static const _deviceKey = 'massar_department_head_device_id';

  Future<String> deviceId() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_deviceKey);
    if (saved != null &&
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ).hasMatch(saved)) {
      return saved;
    }
    final raw = service.newKey();
    final value =
        '${raw.substring(0, 8)}-${raw.substring(8, 12)}-4${raw.substring(13, 16)}-8${raw.substring(17, 20)}-${raw.substring(20)}';
    if (!await prefs.setString(_deviceKey, value)) {
      throw StateError('تعذّر حفظ معرّف الجهاز.');
    }
    return value;
  }

  Future<void> start() async {
    if (bridge == null || _disposed) return;
    try {
      if (await bridge!.hasPermission()) await enable(askPermission: false);
    } catch (_) {
      error = 'تعذّر التحقق من إعدادات إشعارات الجهاز.';
      _notify();
    }
  }

  Future<void> enable({bool askPermission = true}) async {
    if (bridge == null || busy || _disposed) return;
    final generation = ++_generation;
    busy = true;
    error = null;
    _notify();
    try {
      final allowed = askPermission
          ? await bridge!.requestPermission()
          : await bridge!.hasPermission();
      if (!allowed) {
        throw StateError(
          'لم تُمنح صلاحية إشعارات الجهاز. يمكنك تغييرها من إعدادات الجهاز.',
        );
      }
      final token = await bridge!.getToken();
      if (generation != _generation || _disposed) return;
      await _register(token, generation);
      if (generation != _generation || _disposed) return;
      await _cancelSubscriptions();
      _subscriptions.add(
        bridge!.tokenRefresh.listen((token) async {
          try {
            await _register(token, generation);
          } catch (_) {
            if (!_disposed && generation == _generation) {
              enabled = false;
              error = 'تعذّر تحديث تسجيل الجهاز. أعد التفعيل.';
              _notify();
            }
          }
        }),
      );
      _subscriptions.add(
        bridge!.messages.listen((_) {
          if (!_disposed && generation == _generation) onMessage();
        }),
      );
      _subscriptions.add(
        bridge!.opened.listen((data) => _open(data, generation)),
      );
      final initial = await bridge!.initialMessage();
      if (initial != null) await _open(initial, generation);
    } catch (e) {
      if (!_disposed && generation == _generation) {
        enabled = false;
        error = e is StateError
            ? e.message
            : 'تعذّر تفعيل إشعارات الجهاز. حاول مجدداً.';
      }
    } finally {
      if (!_disposed && generation == _generation) {
        busy = false;
        _notify();
      }
    }
  }

  Future<void> _register(String? token, int generation) {
    final next = _registration
        .catchError((_) {})
        .then((_) => _registerNow(token, generation));
    _registration = next;
    return next;
  }

  Future<void> _registerNow(String? token, int generation) async {
    if (_disposed || generation != _generation) return;
    if (token == null || token.length < 20 || token.length > 4096) {
      throw StateError('تعذّر الحصول على رمز إشعارات صالح لهذا الجهاز.');
    }
    final id = await deviceId();
    if (_disposed || generation != _generation) return;
    await service.put('/notifications/devices', {
      'device_id': id,
      'token': token,
      'platform': bridge!.platform,
    });
    if (!_disposed && generation == _generation) {
      enabled = true;
      _notify();
    }
  }

  Future<void> _open(Map data, int generation) async {
    if (_disposed || generation != _generation) return;
    final id = int.tryParse('${data['transaction_id']}');
    if (id != null && id > 0) await onOpenTransaction(id);
  }

  Future<void> disable() async {
    if (bridge == null || _disposed) return;
    ++_generation;
    enabled = false;
    busy = true;
    error = null;
    _notify();
    await _cancelSubscriptions();
    try {
      await _registration
          .catchError((_) {})
          .timeout(const Duration(seconds: 5));
      await service.delete('/notifications/devices/${await deviceId()}');
    } catch (_) {
      error = 'تعذّر تأكيد فك تسجيل الجهاز على الخادم.';
    } finally {
      try {
        await bridge!.deleteToken();
      } catch (_) {
        error = 'تعذّر تأكيد إيقاف إشعارات الجهاز. أوقف الإذن من إعداداته.';
      }
      if (!_disposed) {
        busy = false;
        _notify();
      }
    }
  }

  Future<void> _cancelSubscriptions() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
  }

  void _sessionChanged() {
    _generation++;
    enabled = false;
    busy = false;
    unawaited(_cancelSubscriptions());
    if (bridge != null) unawaited(bridge!.deleteToken().catchError((_) {}));
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    service.removeListener(_sessionChanged);
    unawaited(_cancelSubscriptions());
    super.dispose();
  }
}
