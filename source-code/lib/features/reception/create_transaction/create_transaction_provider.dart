
import 'package:flutter/foundation.dart';
import 'package:msar1/core/network/api_client.dart';

import 'package:msar1/core/models/reception/citizen_model.dart';
import 'package:msar1/core/models/reception/create_transaction_model.dart';
import 'package:msar1/core/models/reception/transaction_model.dart';
import 'package:msar1/core/models/reception/transaction_type_model.dart';

import 'create_transaction_service.dart';
import 'package:msar1/core/network/request_key.dart';


class CreateTransactionProvider extends ChangeNotifier {
  CreateTransactionProvider(
    this._service, {
    CitizenModel? initialCitizen,
  }) : citizen = initialCitizen;

  final CreateTransactionService _service;

  CitizenModel? citizen;
  TransactionModel? createdTransaction;

  List<TransactionTypeModel> transactionTypes = [];
  List<DepartmentOption> departments = [];

  bool isLoading = false;
  bool isSearching = false;
  bool isSubmitting = false;
  bool isReady = false;

  String? error;
  String? citizenError;

  CreateTransactionModel? _pendingRequest;
  String? _requestKey;



  bool _disposed = false;

  bool get hasPendingRequest => _pendingRequest != null;

  void _notify() {
    if (!_disposed) notifyListeners();
  }


  // تحميل القوائم
  Future<void> load() async {
    if (isLoading || _disposed) return;

    isLoading = true;
    error = null;
    _notify();
     try {
  final results = await Future.wait([
    _service.getTransactionTypes(),
    _service.getDepartments(),
  ]);

  transactionTypes =
      results[0] as List<TransactionTypeModel>;

  departments =
      results[1] as List<DepartmentOption>;

  isReady = true;
} on ApiException catch (e) {
  error = e.message;
} catch (_) {
  error = 'تعذّر تحميل بيانات المعاملة.';
}
     finally {
      isLoading = false;
      _notify();
    }
  }

  // البحث عن المواطن
  Future<void> searchCitizen(String nationalId) async {
    if (isSearching || hasPendingRequest || _disposed) return;

    if (!RegExp(r'^[0-9]{11}$').hasMatch(nationalId.trim())) {
      citizenError = 'الرقم الوطني يجب أن يتكون من 11 رقماً.';
      _notify();
      return;
    }

    isSearching = true;
    citizenError = null;
    citizen = null;
    _notify();

    try {
      citizen = await _service.findCitizen(nationalId);

      if (citizen == null) {
        citizenError = 'لم يتم العثور على مواطن بهذا الرقم.';
      }
    } on ApiException catch (e) {
      citizenError = e.message;
    } catch (_) {
      citizenError = 'تعذّر البحث عن المواطن.';
    } finally {
      isSearching = false;
      _notify();
    }
  }

void selectCitizen(CitizenModel value) {
  if (isSubmitting ||
      isSearching ||
      hasPendingRequest ||
      _disposed) {
    return;
  }

  citizen = value;
  citizenError = null;
  _notify();
}

  void clearCitizen() {
    if (isSubmitting || hasPendingRequest) return;

    citizen = null;
    citizenError = null;
    _notify();
  }

  // إرسال طلب جديد
  Future<void> submit(CreateTransactionModel request) async {
    if (isSubmitting ||
        hasPendingRequest ||
        createdTransaction != null ||
        _disposed) {
      return;
    }

    _pendingRequest = request;
    _requestKey = generateRequestKey();

    await _send(isRetry: false);
  }

  // إعادة نفس العملية عند انقطاع الاتصال
  Future<void> retry() => _send(isRetry: true);

  Future<void> _send({required bool isRetry}) async {
    if (isSubmitting || _pendingRequest == null || _disposed) {
      return;
    }

    isSubmitting = true;
    error = null;
    _notify();

    try {
      createdTransaction = await _service.createTransaction(
        _pendingRequest!,
        idempotencyKey: _requestKey!,
      );

      _clearPending();
    } on ApiException catch (e) {
      error = e.message;

      const rejectedStatuses = [400, 401, 403, 404, 422];

      if (!isRetry && rejectedStatuses.contains(e.statusCode)) {
        _clearPending();
      }
    } catch (_) {
      error = 'تعذّر التأكد من نتيجة إنشاء المعاملة.';
    } finally {
      isSubmitting = false;
      _notify();
    }
  }

  void _clearPending() {
    _pendingRequest = null;
    _requestKey = null;
  }

  void reset() {
    if (isSubmitting || hasPendingRequest) return;

    createdTransaction = null;
    error = null;
    citizenError = null;
    citizen = null;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}