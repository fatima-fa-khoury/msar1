
import 'package:flutter/foundation.dart';
import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/models/reception/citizen_model.dart';
import 'package:msar1/core/models/reception/citizen_input_model.dart';

import 'citizen_search_service.dart';

class CitizenSearchProvider extends ChangeNotifier {
  CitizenSearchProvider(this._service);

  final CitizenSearchService _service;

  CitizenModel? citizen;
  String? error;
  String? searchedNationalId;

  bool isSearching = false;
  bool isRegistering = false;
  bool notFound = false;
  bool _disposed = false;

  bool get isBusy => isSearching || isRegistering;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // البحث عن المواطن
  Future<void> search(String nationalId) async {
    if (isBusy || _disposed) return;

    clearResult();

    final id = nationalId.trim();

    if (!RegExp(r'^[0-9]{11}$').hasMatch(id)) {
      error = 'الرقم الوطني يجب أن يتكون من 11 رقماً.';
      _notify();
      return;
    }

    isSearching = true;
    _notify();

    try {
      citizen = await _service.findCitizen(id);
      searchedNationalId = id;
      notFound = citizen == null;
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'تعذّر البحث عن المواطن.';
    } finally {
      isSearching = false;
      _notify();
    }
  }

  // تسجيل مواطن جديد
  Future<void> register(String fullName, String phone) async {
    if (isBusy || !notFound || _disposed ||
        searchedNationalId == null) {
      return;
    }

    final name = fullName.trim();
    final number = phone.trim();

    if (name.isEmpty || name.length > 255 ||
        number.isEmpty || number.length > 30) {
      error = 'يرجى التحقق من الاسم ورقم الهاتف.';
      _notify();
      return;
    }

    isRegistering = true;
    error = null;
    _notify();

    try {
      citizen = await _service.registerCitizen(
        CitizenInputModel(
          fullName: name,
          nationalId: searchedNationalId!,
          phone: number,
        ),
      );

      notFound = false;
    } on ApiException catch (e) {
      if (e.statusCode == 422) {
        error = e.message;
      } else {
        notFound = false;
        error = '${e.message} يرجى إعادة البحث.';
      }
    } catch (_) {
      notFound = false;
      error = 'تعذّر التأكد من التسجيل. أعِد البحث أولاً.';
    } finally {
      isRegistering = false;
      _notify();
    }
  }

  // تصفير نتيجة البحث
  void clearResult() {
    if (isBusy || _disposed) return;

    citizen = null;
    error = null;
    searchedNationalId = null;
    notFound = false;

    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
