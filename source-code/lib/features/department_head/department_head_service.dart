import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/network/api_client.dart';
import '../../core/network/api_download.dart';
import 'department_head_file_service.dart';
import '../../core/network/api_constants.dart';
import '../../core/network/request_key.dart';

class HeadApiError implements Exception {
  HeadApiError(this.message, this.status, {this.code, this.retryAfter});
  final String? code;
  final Duration? retryAfter;
  final String message;
  final int status;
  @override
  String toString() => retryAfter == null
      ? message
      : '$message انتظر ${(retryAfter!.inMilliseconds / 1000).ceil()} ثانية قبل المحاولة مجدداً.';
}

class DepartmentHeadService extends ChangeNotifier {
  DepartmentHeadService({ApiClient? apiClient, http.Client? client})
    : _api = apiClient ?? ApiClient(client: client),
      _ownsApi = apiClient == null;
  final ApiClient _api;
  final bool _ownsApi;
  static const base = ApiConstants.baseUrl;
  String? _token;
  int? currentUserId;
  VoidCallback? onUnauthorized;
  int sessionGeneration = 0;
  bool _disposed = false;
  bool _unauthorizedReported = false;
  final _pendingCommands = <String, String>{};
  String? get token => _token;
  set token(String? value) {
    final changed = value != _token;
    if (changed) {
      sessionGeneration++;
      _pendingCommands.clear();
    }
    _token = value;
    if (value != null) _unauthorizedReported = false;
    if (value == null) {
      currentUserId = null;
      _api.clearAccessToken();
    } else {
      _api.setAccessToken(value);
    }
    if (changed && !_disposed) notifyListeners();
  }

  String newKey() => generateRequestKey();
  HeadApiError _error(ApiException error, int generation) {
    if (generation == sessionGeneration &&
        error.statusCode == 401 &&
        !_unauthorizedReported &&
        !_disposed) {
      _unauthorizedReported = true;
      token = null;
      onUnauthorized?.call();
    }
    return HeadApiError(
      '${error.message}${error.errors == null ? '' : '\n${error.errors!.values.expand((v) => v is List ? v : [v]).join('\n')}'}',
      error.statusCode ?? 0,
      code: error.code,
      retryAfter: error.retryAfter,
    );
  }

  void _checkSession(int generation) {
    if (_disposed || generation != sessionGeneration) {
      throw HeadApiError('تغيّرت جلسة العمل. أعد تسجيل الدخول.', 401);
    }
  }

  Future<Map<String, dynamic>> request(
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    String? key,
  }) async {
    final generation = sessionGeneration;
    final fingerprint = key == null ? null : jsonEncode([token, path, body]);
    final operationKey = fingerprint == null
        ? null
        : _pendingCommands.putIfAbsent(fingerprint, () => key!);
    try {
      final value = body == null
          ? await _api.get(path, queryParameters: query)
          : await _api.post(path, body, idempotencyKey: operationKey);
      _checkSession(generation);
      if (value != null && value is! Map<String, dynamic>) {
        throw HeadApiError('تعذّرت قراءة استجابة الخادم.', 0);
      }
      if (fingerprint != null) _pendingCommands.remove(fingerprint);
      return value as Map<String, dynamic>? ?? {};
    } on ApiException catch (e) {
      if (fingerprint != null &&
          e.statusCode != null &&
          e.statusCode! >= 400 &&
          e.statusCode! < 500) {
        _pendingCommands.remove(fingerprint);
      }
      throw _error(e, generation);
    }
  }

  Future<List<int>> exportTransactions(Map<String, String> filters) async =>
      (await exportTransactionsFile(filters)).bytes;

  Future<ApiDownload> exportTransactionsFile(
    Map<String, String> filters,
  ) async {
    final query = Map<String, String>.of(filters)
      ..remove('page')
      ..remove('per_page')
      ..remove('include_filter_options')
      ..remove('filter_options_only');
    final generation = sessionGeneration;
    try {
      final result = await _api.getDownload(
        Uri(
          path: '/transactions/export',
          queryParameters: query.isEmpty ? null : query,
        ).toString(),
      );
      _checkSession(generation);
      final mime = result.contentType?.split(';').first.trim().toLowerCase();
      if (mime != null &&
          mime !=
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' &&
          mime != 'application/octet-stream') {
        throw HeadApiError('تعذّرت قراءة ملف Excel من استجابة الخادم.', 0);
      }
      var name = DepartmentHeadFileService.safeName(
        result.fileName ??
            'transactions_${DateTime.now().millisecondsSinceEpoch}.xlsx',
      );
      if (!name.toLowerCase().endsWith('.xlsx')) name = '$name.xlsx';
      return ApiDownload(
        result.bytes,
        fileName: name,
        contentType: result.contentType,
      );
    } on ApiException catch (e) {
      throw _error(e, generation);
    }
  }

  Future<List<int>> download(String path) async {
    final generation = sessionGeneration;
    try {
      final bytes = await _api.getBytes(path);
      _checkSession(generation);
      return bytes;
    } on ApiException catch (e) {
      throw _error(e, generation);
    }
  }

  Future<Map<String, dynamic>> uploadAttachment(
    String path, {
    required List<int> bytes,
    required String fileName,
    required Map<String, dynamic> fields,
    required String key,
  }) async {
    final generation = sessionGeneration;
    try {
      final result = await _api.postMultipart(
        path,
        fields: fields.map((name, value) => MapEntry(name, '$value')),
        files: [
          http.MultipartFile.fromBytes('file', bytes, filename: fileName),
        ],
        idempotencyKey: key,
      );
      _checkSession(generation);
      if (result is! Map<String, dynamic>) {
        throw HeadApiError('تعذّرت قراءة نتيجة رفع الملف.', 0);
      }
      return result;
    } on ApiException catch (e) {
      throw _error(e, generation);
    }
  }

  Future<void> put(String path, Map<String, dynamic> body) async {
    final generation = sessionGeneration;
    try {
      await _api.put(path, body);
      _checkSession(generation);
    } on ApiException catch (e) {
      throw _error(e, generation);
    }
  }

  Future<void> delete(String path) async {
    final generation = sessionGeneration;
    try {
      await _api.delete(path);
      _checkSession(generation);
    } on ApiException catch (e) {
      throw _error(e, generation);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    onUnauthorized = null;
    if (_ownsApi) _api.dispose();
    super.dispose();
  }
}
