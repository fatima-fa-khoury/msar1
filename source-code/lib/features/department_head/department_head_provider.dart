import 'package:flutter/foundation.dart';
import 'department_head_service.dart';

class DepartmentHeadProvider extends ChangeNotifier {
  DepartmentHeadProvider(this._service) {
    _service.addListener(_clearSession);
  }
  void _clearSession() {
    _generation++;
    summary = {};
    listing = {};
    appliedFilters = const {};
    hasLoadedListing = false;
    error = 'انتهت جلسة العمل.';
    isLoading = false;
    _notify();
  }

  final DepartmentHeadService _service;
  Map<String, dynamic> summary = {};
  Map<String, dynamic> listing = {};
  Map<String, String> appliedFilters = const {};
  bool hasLoadedListing = false;
  bool isLoading = false;
  String? error;
  bool _disposed = false;
  int _generation = 0;

  static Map<String, String> transactionFilters({
    required bool waitingCitizen,
    String search = '',
    String stage = '',
    String reviewType = '',
    String bucket = '',
    Map<String, String> filters = const {},
  }) {
    final appliedFilters = Map<String, String>.of(filters);
    if (waitingCitizen) {
      // A parallel branch can wait while the transaction remains in progress.
      // Filter the head's active stage, not the transaction's top-level status.
      for (final field in [
        'status',
        'dashboard_bucket',
        'current_stage_status',
        'current_review_type',
      ]) {
        appliedFilters.remove(field);
      }
    }
    return {
      ...appliedFilters,
      if (!waitingCitizen && reviewType.isNotEmpty)
        'current_review_type': reviewType,
      if (bucket.isNotEmpty && !waitingCitizen) 'dashboard_bucket': bucket,
      if (search.trim().isNotEmpty) 'search': search.trim(),
      if (waitingCitizen) 'current_stage_status': 'waiting_citizen',
      if (!waitingCitizen && stage.isNotEmpty) 'current_stage_status': stage,
    };
  }

  Future<void> load({
    required int page,
    required bool waitingCitizen,
    String search = '',
    String stage = '',
    String reviewType = '',
    String bucket = '',
    Map<String, String> filters = const {},
  }) async {
    final generation = ++_generation;
    isLoading = true;
    error = null;
    _notify();
    try {
      final appliedFilters = transactionFilters(
        waitingCitizen: waitingCitizen,
        search: search,
        stage: stage,
        reviewType: reviewType,
        bucket: bucket,
        filters: filters,
      );
      final results = await Future.wait([
        _service.request('/dashboard/summary'),
        _service.request(
          '/transactions',
          query: {
            ...appliedFilters,
            'page': '$page',
            'per_page': '25',
            'include_filter_options': '1',
          },
        ),
      ]);
      if (_disposed || generation != _generation) return;
      summary = Map<String, dynamic>.from(results[0]['data'] as Map);
      listing = results[1];
      this.appliedFilters = Map.unmodifiable(appliedFilters);
      hasLoadedListing = true;
    } catch (e) {
      if (!_disposed && generation == _generation) error = e.toString();
      rethrow;
    } finally {
      if (!_disposed && generation == _generation) {
        isLoading = false;
        _notify();
      }
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _service.removeListener(_clearSession);
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
