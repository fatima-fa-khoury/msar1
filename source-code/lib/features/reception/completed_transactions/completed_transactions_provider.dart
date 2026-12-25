
import 'package:flutter/foundation.dart';
import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/network/request_key.dart';
import 'package:msar1/core/models/transaction_details/transaction_detail_model.dart';

import 'completed_transactions_service.dart';

class CompletedTransactionsProvider extends ChangeNotifier {
  CompletedTransactionsProvider(this._service);

  final CompletedTransactionsService _service;

  List<CompletedRow> rows = [];
  TransactionDetailModel? selected;

  String query = '';
  String? error;
  String? actionError;
  String? notice;

  int page = 1;
  int lastPage = 1;

  bool hasSearched = false;
  bool isLoading = false;
  bool isOpening = false;
  bool isDelivering = false;
  bool _disposed = false;

  ({int id, int version, String key})? _pending;

  bool get hasPendingRequest => _pending != null;

  bool get isBusy =>
      isLoading || isOpening || isDelivering;

  bool get isLocked => isBusy || hasPendingRequest;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // البحث وتحميل النتائج
  Future<void> load({
    String? search,
    int targetPage = 1,
  }) async {
    if (isLocked || _disposed) return;

    if (search != null) query = search.trim();

    error = null;
    actionError = null;
    notice = null;
    selected = null;
    rows = [];

    if (query.isEmpty || query.length > 255) {
      hasSearched = false;
      error = 'أدخل رقم التتبع أو الرقم الوطني الصحيح.';
      _notify();
      return;
    }

    hasSearched = true;
    isLoading = true;
    _notify();

    try {
      final result = await _service.search(
        query: query,
        page: targetPage,
      );

      if (_disposed) return;

      rows = result.rows;
      page = result.page;
      lastPage = result.lastPage;
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'تعذّر تحميل المعاملات المنجزة.';
    } finally {
      isLoading = false;
      _notify();
    }
  }

  // عرض أحدث تفاصيل المعاملة
  Future<void> openDetails(int id) async {
    if (isLocked || _disposed) return;

    isOpening = true;
    actionError = null;
    notice = null;
    selected = null;
    _notify();

    try {
      selected = await _service.getDetail(id);
    } on ApiException catch (e) {
      actionError = e.message;
    } catch (_) {
      actionError = 'تعذّر تحميل تفاصيل المعاملة.';
    } finally {
      isOpening = false;
      _notify();
    }
  }

  void closeDetails() {
    if (isLocked || _disposed) return;

    selected = null;
    actionError = null;
    _notify();
  }

  // تسجيل التسليم
  Future<void> deliver() async {
    final transaction = selected?.data;

    if (isLocked ||
        _disposed ||
        transaction == null ||
        !transaction.canDeliver) {
      return;
    }

    _pending = (
      id: transaction.id,
      version: transaction.lockVersion,
      key: generateRequestKey(),
    );

    await _send(isRetry: false);
  }

  Future<void> retry() => _send(isRetry: true);

  Future<void> _send({required bool isRetry}) async {
    final request = _pending;

    if (isBusy || request == null || _disposed) return;

    isDelivering = true;
    actionError = null;
    _notify();

    String? resultMessage;

    try {
      await _service.deliver(
        id: request.id,
        version: request.version,
        requestKey: request.key,
      );

      _pending = null;
      selected = null;

      resultMessage = 'تم تسجيل تسليم المعاملة بنجاح.';
    } on ApiException catch (e) {
      actionError = e.message;

      if (e.statusCode == 409) {
        _pending = null;
        selected = null;

        resultMessage =
            'تغيّرت حالة المعاملة. تحقق من النتائج المحدثة.';
      } else if (!isRetry &&
          [400, 401, 403, 404, 422].contains(e.statusCode)) {
        _pending = null;
        selected = null;
      }
    } catch (_) {
      actionError =
          'تعذّر التأكد من نتيجة التسليم. '
          'أعِد محاولة نفس الطلب.';
    } finally {
      isDelivering = false;
      _notify();
    }

    if (resultMessage != null && !_disposed) {
      await load(targetPage: page);

      if (!_disposed) {
        notice = resultMessage;
        _notify();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
