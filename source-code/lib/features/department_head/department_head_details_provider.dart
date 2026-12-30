import '../../core/models/department_head/pending_command_model.dart';
import '../../core/models/department_head/department_head_details_model.dart';
import 'package:flutter/foundation.dart';
import 'department_head_service.dart';

class DepartmentHeadDetailsProvider extends ChangeNotifier {
  DepartmentHeadDetailsProvider(this.service, this.id) {
    service.addListener(_sessionChanged);
  }
  void _sessionChanged() {
    response = null;
    _details = null;
    _pending = null;
    accessLostAfterSave = false;
    _needsRefresh = true;
    error = 'انتهت جلسة العمل. سجّل الدخول من جديد.';
    _notify();
  }

  final DepartmentHeadService service;
  final dynamic id;
  Map<String, dynamic>? response;
  bool isLoading = false, isSubmitting = false;
  String? error;
  int eventPage = 1;
  bool accessLostAfterSave = false;
  bool _disposed = false;
  bool _needsRefresh = true;
  DepartmentHeadPendingCommand? _pending;
  DepartmentHeadDetailsModel? _details;
  Map<String, dynamic> ownerForRecord(Map record) =>
      _details?.ownerFor(record) ?? {};
  String? tokenForRecord(Map record) => _details?.tokenFor(record);
  List<String> exceptionDecisions(Map record) =>
      _details?.exceptionDecisions(record, service.currentUserId) ?? [];
  bool canExplainDelay(Map owner) =>
      _details?.canExplainDelay(owner, service.currentUserId) ?? false;
  bool get hasPending => _pending != null;
  Map<String, dynamic> get transaction =>
      Map<String, dynamic>.from(response?['data'] as Map? ?? {});
  bool get isLocked => isLoading || isSubmitting || hasPending || _needsRefresh;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load({int? page, bool afterSuccessfulCommand = false}) async {
    if (_disposed || isLoading) return;
    isLoading = true;
    accessLostAfterSave = false;
    error = null;
    _notify();
    try {
      final value = await service.request(
        '/transactions/$id',
        query: {'page': '${page ?? eventPage}'},
      );
      if (_disposed) return;
      final details = DepartmentHeadDetailsModel.fromJson(value);
      _details = details;
      response = details.json;
      _needsRefresh = false;
      eventPage = page ?? eventPage;
    } catch (e) {
      _needsRefresh = true;
      if (!_disposed) {
        if (e is HeadApiError && (e.status == 403 || e.status == 404)) {
          response = null;
          _details = null;
          accessLostAfterSave = afterSuccessfulCommand;
        }
        error = accessLostAfterSave ? null : '$e';
      }
    } finally {
      isLoading = false;
      _notify();
    }
  }

  Future<bool> command(
    String suffix,
    Map<String, dynamic> fields, {
    String? tokenId,
  }) async {
    if (isLocked || _disposed || transaction['lock_version'] is! int) {
      return false;
    }
    _pending = DepartmentHeadPendingCommand(
      path: '/transactions/$id/$suffix',
      body: Map<String, dynamic>.unmodifiable({
        'expected_version': transaction['lock_version'],
        ...fields,
        'token_id': ?tokenId,
      }),
      key: service.newKey(),
    );
    return retry();
  }

  Future<bool> upload(
    List<int> bytes,
    String name,
    String category,
    String notes, {
    String? tokenId,
  }) async {
    if (isLocked || _disposed || transaction['lock_version'] is! int) {
      return false;
    }
    if (bytes.isEmpty ||
        name.lastIndexOf('.') <= 0 ||
        bytes.length > 10 * 1024 * 1024 ||
        ![
          'pdf',
          'jpg',
          'jpeg',
          'png',
          'webp',
          'docx',
        ].contains(name.split('.').last.toLowerCase())) {
      error = 'اختر ملفاً مسموحاً بحجم لا يتجاوز 10 ميغابايت.';
      _notify();
      return false;
    }
    if (![
      'identity',
      'document',
      'missing_requirement',
      'stage_output',
    ].contains(category)) {
      error = 'اختر تصنيفاً صالحاً للمرفق.';
      _notify();
      return false;
    }
    if (notes.trim().length > 2000) {
      error = 'ملاحظات المرفق يجب ألّا تتجاوز 2000 حرف.';
      _notify();
      return false;
    }
    if (transaction['execution_mode'] == 'parallel' &&
        (tokenId == null || tokenId.length != 26)) {
      error = 'اختر فرع التنفيذ الخاص بالمرفق.';
      _notify();
      return false;
    }
    _pending = DepartmentHeadPendingCommand(
      path: '/transactions/$id/attachments',
      body: Map.unmodifiable({
        'expected_version': transaction['lock_version'],
        'category': category,
        if (notes.trim().isNotEmpty) 'notes': notes.trim(),
        'token_id': ?tokenId,
      }),
      key: service.newKey(),
      fileBytes: List<int>.unmodifiable(bytes),
      fileName: name,
    );
    return retry();
  }

  Future<bool> retry() async {
    final pending = _pending;
    if (pending == null || isSubmitting || _disposed) return false;
    isSubmitting = true;
    error = null;
    _notify();
    bool success = false;
    try {
      if (pending.fileBytes != null) {
        await service.uploadAttachment(
          pending.path,
          bytes: pending.fileBytes!,
          fileName: pending.fileName!,
          fields: pending.body,
          key: pending.key,
        );
      } else {
        await service.request(
          pending.path,
          body: pending.body,
          key: pending.key,
        );
      }
      _pending = null;
      _needsRefresh = true;
      success = true;
      await load(afterSuccessfulCommand: true);
    } on HeadApiError catch (e) {
      if (e.status >= 400 && e.status < 500) {
        _pending = null;
        if (e.status == 409 || e.status == 403) await load();
      }
      error = e.status == 409
          ? 'تغيّرت المعاملة. تم تحديث بياناتها؛ راجع الحالة قبل اتخاذ قرار جديد.'
          : e.code == 'WORKFLOW_APPROVAL_FORBIDDEN'
          ? 'لم يسمح الخادم باعتماد المعاملة. تم تحديث التفاصيل؛ تحقّق من العهدة والقسم وفرع التنفيذ والإجراءات المتاحة.\n${e.message}'
          : e.toString();
    } catch (_) {
      error =
          'تعذّر تأكيد نتيجة الحفظ. أعد محاولة العملية نفسها للتحقق من نتيجتها.';
    } finally {
      isSubmitting = false;
      _notify();
    }
    return success;
  }

  @override
  void dispose() {
    service.removeListener(_sessionChanged);
    _disposed = true;
    super.dispose();
  }
}
