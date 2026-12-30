import 'package:flutter/foundation.dart';
import 'department_head_service.dart';

class DepartmentHeadDirectoryProvider extends ChangeNotifier {
  DepartmentHeadDirectoryProvider(this.service) {
    service.addListener(_clearSession);
  }
  final DepartmentHeadService service;
  List<Map<String, dynamic>> rows = [];
  int page = 1, lastPage = 1, total = 0;
  bool busy = false, limitedSearch = false, _disposed = false;
  int _generation = 0;
  String? error;

  void _clearSession() {
    _generation++;
    rows = [];
    total = 0;
    busy = false;
    error = 'انتهت جلسة العمل.';
    _notify();
  }

  Future<void> citizens({
    int requestedPage = 1,
    String term = '',
    String field = 'q',
  }) async {
    final value = term.trim();
    if (value.isNotEmpty &&
        (field == 'national_id'
            ? !RegExp(r'^\d{11}$').hasMatch(value)
            : value.length < 2)) {
      error = field == 'national_id'
          ? 'أدخل رقماً وطنياً من 11 رقماً.'
          : 'أدخل حرفين على الأقل للبحث.';
      rows = [];
      page = lastPage = 1;
      limitedSearch = false;
      _notify();
      return;
    }
    await _load(
      () => value.isEmpty
          ? service.request('/citizens', query: {'page': '$requestedPage'})
          : service.request(
              '/citizens/search',
              body: {
                (['q', 'phone', 'national_id'].contains(field) ? field : 'q'):
                    value,
              },
            ),
      requestedPage,
      search: value.isNotEmpty,
    );
  }

  Future<void> employees({
    required int departmentId,
    int requestedPage = 1,
    String search = '',
  }) => _load(
    () => service.request(
      '/users',
      query: {
        'department_id': '$departmentId',
        'role': 'department_employee',
        'is_active': '1',
        'page': '$requestedPage',
        if (search.trim().isNotEmpty) 'search': search.trim(),
      },
    ),
    requestedPage,
    nested: true,
  );

  Future<void> _load(
    Future<Map<String, dynamic>> Function() request,
    int requestedPage, {
    bool nested = false,
    bool search = false,
  }) async {
    final generation = ++_generation;
    busy = true;
    error = null;
    rows = [];
    _notify();
    try {
      final response = await request();
      if (_disposed || generation != _generation) return;
      final payload = nested ? response['data'] : response;
      if (payload is! Map || payload['data'] is! List) {
        throw const FormatException('تعذّرت قراءة القائمة.');
      }
      rows = [
        for (final row in payload['data'] as List)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
      page = search ? 1 : (payload['current_page'] as int? ?? requestedPage);
      lastPage = search ? 1 : (payload['last_page'] as int? ?? 1);
      total = payload['total'] as int? ?? rows.length;
      limitedSearch = search && total > rows.length;
    } catch (e) {
      if (!_disposed && generation == _generation) error = '$e';
    } finally {
      if (!_disposed && generation == _generation) {
        busy = false;
        _notify();
      }
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    service.removeListener(_clearSession);
    super.dispose();
  }
}
