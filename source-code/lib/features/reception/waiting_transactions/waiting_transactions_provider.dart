
import 'package:flutter/foundation.dart';

import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/network/request_key.dart';
import 'package:msar1/core/models/transaction_details/transaction_detail_model.dart';

import 'waiting_transactions_service.dart';

class WaitingTransactionsProvider extends ChangeNotifier {
  WaitingTransactionsProvider(this._service);

  final WaitingTransactionsService _service;

  List<WaitingRow> rows = [];
  TransactionDetailModel? selected;

  String search = '';
  String? error;
  String? actionError;
  String? notice;

  int page = 1;
  int lastPage = 1;

  bool isLoading = false;
  bool isOpening = false;
  bool isSubmitting = false;
  bool _disposed = false;

  ({int id, int version, String reason, String key})? _pending;

  bool get hasPendingRequest => _pending != null;

  bool get isBusy =>
      isLoading || isOpening || isSubmitting;

  bool get isLocked =>
      isBusy || hasPendingRequest;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // تحميل المعاملات
  Future<void> load({
    String? query,
    int targetPage = 1,
  }) async {
    if (isLocked || _disposed) return;

    isLoading = true;
    error = null;
    actionError = null;
    notice = null;
    selected = null;

    if (query != null) search = query.trim();

    _notify();

    try {
      final result = await _service.getWaitingTransactions(
        search: search,
        page: targetPage,
      );

      if (_disposed) return;

      rows = result.rows;
      page = result.page;
      lastPage = result.lastPage;
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'تعذّر تحميل المعاملات المنتظرة.';
    } finally {
      isLoading = false;
      _notify();
    }
  }

  // جلب أحدث تفاصيل المعاملة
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

//إغلاق قسم التفاصيل
  void closeDetails() {
    if (isLocked || _disposed) return;

    selected = null;
    actionError = null;
    _notify();
  }

  // استئناف المعاملة
  Future<void> resume(String reason) async {
    final detail = selected;
    final text = reason.trim();

    if (isLocked ||
        _disposed ||
        detail == null ||
        !detail.canResume) {
      return;
    }

    if (text.isEmpty || text.length > 10000) {
      actionError = 'يرجى إدخال ملاحظات الاستكمال.';
      _notify();
      return;
    }

    _pending = (
      id: detail.data.id,
      version: detail.data.lockVersion,
      reason: text,
      key: generateRequestKey(),
    );

    await _send(isRetry: false);
  }

  // إعادة إرسال نفس الطلب
  Future<void> retry() => _send(isRetry: true);

  Future<void> _send({required bool isRetry}) async {
    final request = _pending;

    if (isBusy || request == null || _disposed) {
      return;
    }

    isSubmitting = true;
    actionError = null;
    _notify();

    String? refreshNotice;

    try {
      await _service.resume(
        id: request.id,
        version: request.version,
        reason: request.reason,
        requestKey: request.key,
      );

      _pending = null;
      selected = null;

      refreshNotice =
          'تم استئناف المعاملة وإعادتها لرئيس القسم بنجاح.';

    } on ApiException catch (e) {
      actionError = e.message;

      if (e.statusCode == 409) {
        _pending = null;
        selected = null;
        refreshNotice =
            'تعارضت حالة المعاملة مع الطلب. '
            'تحقق من البيانات المحدثة قبل تنفيذ إجراء جديد.';
      } else if (!isRetry &&
          [400, 401, 403, 404, 422].contains(e.statusCode)) {
        _pending = null;
      }
    } catch (_) {
      actionError =
          'تعذّر التأكد من نتيجة العملية. أعِد محاولة نفس الطلب.';
    } finally {
      isSubmitting = false;
      _notify();
    }

    if (refreshNotice != null && !_disposed) {
      await load();

      if (!_disposed) {
        notice = refreshNotice;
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
