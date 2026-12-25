
import 'package:flutter/foundation.dart';
import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/models/reception/reception_home_data.dart';

import 'reception_home_service.dart';

class ReceptionHomeProvider extends ChangeNotifier {
  ReceptionHomeProvider(this._service);

  final ReceptionHomeService _service;

  ReceptionHomeData? data;
  String? error;
  bool isLoading = false;
  bool _disposed = false;

  Future<void> load() async {
    if (isLoading || _disposed) return;

    isLoading = true;
    error = null;
    notifyListeners();

    try {
      data = await _service.getHomeData();
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'تعذر تحميل بيانات الصفحة الرئيسية.';
    } finally {
      isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}


/*import 'package:flutter/foundation.dart';
import 'package:msar1/core/models/reception/reception_home_data.dart';

import 'reception_home_service.dart';

class ReceptionHomeProvider extends ChangeNotifier {
  ReceptionHomeProvider(this._service);

  final ReceptionHomeService _service;

  ReceptionHomeData? data;
  String? error;
  bool isLoading = false;

  bool _disposed = false;

  Future<void> load() async {
    if (isLoading || _disposed) return;

    isLoading = true;
    error = null;
    notifyListeners();

    try {
      data = await _service.getHomeData();
    } catch (_) {
      error = 'تعذر تحميل بيانات الصفحة الرئيسية.';
    } finally {
      isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}*/
