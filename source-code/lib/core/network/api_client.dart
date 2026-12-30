import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'api_download.dart';

import 'package:http/http.dart' as http;
import 'package:msar1/core/network/api_constants.dart';

import 'package:flutter/foundation.dart' show debugPrint;

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.errors,
    this.code,
    this.retryAfter,
  });

  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;
  final String? code;
  final Duration? retryAfter;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isConflict => statusCode == 409;
  bool get isValidationError => statusCode == 422;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client, this.timeout = const Duration(seconds: 30)})
    : _client = client ?? http.Client();

  static const String baseUrl = ApiConstants.baseUrl;

  final http.Client _client;
  final Duration timeout;
  String? _accessToken;
  DateTime? _retryNotBefore;

  //حفظ البيانات ووقت انتهاء صلاحيتها
  final _cache = <String, ({dynamic data, DateTime expiresAt})>{};

  //منع تكرار الطلبات اللي لسا قيد التنفيذ
  final _pendingGets = <String, Future<dynamic>>{};

  //منع حفظ نتائج جلسة قديمة بعد تبديل الحساب
  int _cacheGeneration = 0;

  //مكان مشترك لحفظ بيانات المستخدم بالذاكرة
  Map<String, dynamic>? _currentUser;

  Map<String, dynamic>? get currentUser => _currentUser;

  void setCurrentUser(Map<String, dynamic> user) {
    _currentUser = user;
  }

  //حتى ما تبقى بيانات المستخدم السابق بالذاكرة عند تسجيل الدخول بحساب مختلف
  void setAccessToken(String token) {
    final newToken = token.trim();

    if (_accessToken != newToken) {
      _currentUser = null;
      clearCache();
    }

    _accessToken = newToken;
  }

  void clearAccessToken() {
    _accessToken = null;
    _currentUser = null;
    clearCache();
  }

  Uri _uri(String endpoint, {Map<String, String>? queryParameters}) {
    final base = baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final path = endpoint.trim().replaceFirst(RegExp(r'^/+'), '');
    final uri = Uri.parse('$base/$path');

    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }

    return uri.replace(
      queryParameters: {...uri.queryParameters, ...queryParameters},
    );
  }

  Map<String, String> _headers({
    Map<String, String>? extra,
    bool hasJsonBody = false,
    String? idempotencyKey,
  }) {
    final token = _accessToken;

    return {
      'Accept': 'application/json',
      if (hasJsonBody) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      if (idempotencyKey != null && idempotencyKey.isNotEmpty)
        'Idempotency-Key': idempotencyKey,
      ...?extra,
    };
  }

  Future<dynamic> get(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
  }) {
    return _request(
      'GET',
      endpoint,
      headers: headers,
      queryParameters: queryParameters,
    );
  }

  Future<dynamic> getCached(
    String endpoint, {
    Map<String, String>? queryParameters,
    Duration ttl = const Duration(minutes: 5),
  }) async {
    // السماح بتخزين البيانات المرجعية فقط.
    if (_accessToken == null ||
        _accessToken!.isEmpty ||
        (endpoint != ApiConstants.departments &&
            endpoint != ApiConstants.transactionTypes)) {
      return get(endpoint, queryParameters: queryParameters);
    }

    final key = _uri(endpoint, queryParameters: queryParameters).toString();

    final cached = _cache[key];

    // استخدام البيانات إذا كانت لا تزال صالحة.
    if (cached != null && DateTime.now().isBefore(cached.expiresAt)) {
      return cached.data;
    }

    _cache.remove(key);

    // إذا كان الطلب قيد التنفيذ ننتظر نتيجته.
    final pending = _pendingGets[key];

    if (pending != null) {
      return pending;
    }

    final generation = _cacheGeneration;

    final request = () async {
      final data = await get(endpoint, queryParameters: queryParameters);

      if (generation != _cacheGeneration) {
        throw const ApiException('تغيرت الجلسة أثناء تحميل البيانات.');
      }

      _cache[key] = (data: data, expiresAt: DateTime.now().add(ttl));

      return data;
    }();

    _pendingGets[key] = request;

    try {
      return await request;
    } finally {
      if (identical(_pendingGets[key], request)) {
        _pendingGets.remove(key);
      }
    }
  }

  Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data, {
    Map<String, String>? headers,
    String? idempotencyKey,
  }) {
    return _request(
      'POST',
      endpoint,
      body: data,
      headers: headers,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<dynamic> put(
    String endpoint,
    Map<String, dynamic> data, {
    Map<String, String>? headers,
    String? idempotencyKey,
  }) {
    return _request(
      'PUT',
      endpoint,
      body: data,
      headers: headers,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<dynamic> patch(
    String endpoint,
    Map<String, dynamic> data, {
    Map<String, String>? headers,
    String? idempotencyKey,
  }) {
    return _request(
      'PATCH',
      endpoint,
      body: data,
      headers: headers,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<void> delete(String endpoint, {Map<String, String>? headers}) async {
    await _request('DELETE', endpoint, headers: headers);
  }

  Future<dynamic> _request(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
    String? idempotencyKey,
  }) async {
    final request = http.Request(
      method,
      _uri(endpoint, queryParameters: queryParameters),
    );

    if (body != null) {
      request.bodyBytes = utf8.encode(jsonEncode(body));
    }

    request.headers.addAll(
      _headers(
        extra: headers,
        hasJsonBody: body != null,
        idempotencyKey: idempotencyKey,
      ),
    );

    final response = await _send(request);
    return _decodeJson(response);
  }

  Future<dynamic> postMultipart(
    String endpoint, {
    Map<String, String>? fields,
    List<http.MultipartFile>? files,
    Map<String, String>? headers,
    String? idempotencyKey,
  }) async {
    final request = http.MultipartRequest('POST', _uri(endpoint));

    request.headers.addAll(
      _headers(extra: headers, idempotencyKey: idempotencyKey),
    );

    if (fields != null) request.fields.addAll(fields);
    if (files != null) request.files.addAll(files);

    final response = await _send(request);
    return _decodeJson(response);
  }

  Future<Uint8List> getBytes(
    String endpoint, {
    Map<String, String>? headers,
  }) async => (await getDownload(endpoint, headers: headers)).bytes;

  Future<ApiDownload> getDownload(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    final request = http.Request('GET', _uri(endpoint));
    request.headers.addAll(_headers(extra: headers));
    final response = await _send(request);
    return ApiDownload(
      response.bodyBytes,
      fileName: ApiDownload.dispositionFileName(
        response.headers['content-disposition'],
      ),
      contentType: response.headers['content-type'],
    );
  }

  Future<http.Response> _send(http.BaseRequest request) async {
    final remaining = _retryNotBefore?.difference(DateTime.now().toUtc());
    if (remaining != null && remaining > Duration.zero) {
      throw ApiException(
        'طلبات كثيرة. انتظر قليلاً قبل المحاولة مجدداً.',
        statusCode: 429,
        retryAfter: remaining,
      );
    }
    try {
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final error = _serverError(response);
        if (error.statusCode == 429 && error.retryAfter != null) {
          _retryNotBefore = DateTime.now().toUtc().add(error.retryAfter!);
        }
        throw error;
      }

      return response;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('انتهت مهلة الاتصال بالخادم.');
    } on http.ClientException catch (e) {
      debugPrint('HTTP ${request.method} ${request.url} — ${e.message}');
      throw const ApiException('تعذّر الاتصال بالخادم.');
    }
    /* on http.ClientException {
      throw const ApiException('تعذّر الاتصال بالخادم.');
    }*/
  }

  dynamic _decodeJson(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;

    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ApiException('تعذّرت قراءة استجابة الخادم.');
    }
  }

  ApiException _serverError(http.Response response) {
    var message = 'تعذّر إتمام الطلب (${response.statusCode}).';
    Map<String, dynamic>? errors;
    String? code;

    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (data is Map<String, dynamic>) {
        final serverMessage = data['message'];
        final fieldErrors = data['errors'];
        if (data['code'] is String) code = data['code'] as String;

        if (serverMessage is String && serverMessage.trim().isNotEmpty) {
          message = serverMessage;
        }

        if (fieldErrors is Map<String, dynamic>) {
          errors = fieldErrors;
        }
      }
    } on FormatException {
      // يبقى رمز HTTP متاحاً حتى لو كان رد الخادم نصاً عادياً.
    }

    return ApiException(
      message,
      statusCode: response.statusCode,
      errors: errors,
      code: code,
      retryAfter: response.statusCode == 429
          ? _retryAfter(response.headers['retry-after'])
          : null,
    );
  }

  static Duration? _retryAfter(String? value) {
    if (value == null) return null;
    final seconds = int.tryParse(value.trim());
    if (seconds != null) return seconds < 0 ? null : Duration(seconds: seconds);
    final match = RegExp(
      r'^\w{3}, (\d{2}) (\w{3}) (\d{4}) (\d{2}):(\d{2}):(\d{2}) GMT$',
    ).firstMatch(value.trim());
    if (match == null) return null;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months.indexOf(match.group(2)!) + 1;
    if (month == 0) return null;
    final until = DateTime.utc(
      int.parse(match.group(3)!),
      month,
      int.parse(match.group(1)!),
      int.parse(match.group(4)!),
      int.parse(match.group(5)!),
      int.parse(match.group(6)!),
    );
    final remaining = until.difference(DateTime.now().toUtc());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  void clearCache() {
    _cacheGeneration++;
    _cache.clear();
    _pendingGets.clear();
  }

  void dispose() {
    _client.close();
  }
}

/*import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:msar1/core/network/api_constants.dart';
import 'package:path/path.dart' as path;

class ApiClient {
  static const String baseUrl = ApiConstants.baseUrl;
  final http.Client _client = http.Client();

  // GET Request
  Future<dynamic> get(String endpoint, {Map<String, String>? headers}) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers ?? {'Content-Type': 'application/json'},
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('GET Error: $e');
    }
  }

  // POST Request
  Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers ?? {'Content-Type': 'application/json'},
        body: json.encode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('POST Error: $e');
    }
  }

  // PUT Request
  Future<dynamic> put(
    String endpoint,
    Map<String, dynamic> data, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers ?? {'Content-Type': 'application/json'},
        body: json.encode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('PUT Error: $e');
    }
  }

  // PATCH Request (لتحديث جزئي)
  Future<dynamic> patch(
    String endpoint,
    Map<String, dynamic> data, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _client.patch(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers ?? {'Content-Type': 'application/json'},
        body: json.encode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('PATCH Error: $e');
    }
  }

  // DELETE Request
  Future<void> delete(String endpoint, {Map<String, String>? headers}) async {
    try {
      final response = await _client.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers ?? {'Content-Type': 'application/json'},
      );
      _handleResponse(response);
    } catch (e) {
      throw Exception('DELETE Error: $e');
    }
  }

  // معالجة الاستجابة
  Future<dynamic> postMultipart(
    String endpoint, {
    Map<String, String>? fields,
    Map<String, File>? files,
    Map<String, String>? headers,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl$endpoint'),
      );

      // 1. إضافة الهيدرز
      if (headers != null) {
        request.headers.addAll(headers);
      } else {
        request.headers.addAll({'Accept': 'application/json'});
      }

      // 2. إضافة الحقول النصية (مثل الاسم، الرقم، أو _method=PUT)
      if (fields != null) {
        request.fields.addAll(fields);
      }

      // 3. إضافة الملفات (الصور)
      if (files != null) {
        for (var entry in files.entries) {
          var file = entry.value;
          var stream = http.ByteStream(file.openRead());
          var length = await file.length();
          var multipartFile = http.MultipartFile(
            entry.key,
            stream,
            length,
            filename: path.basename(file.path),
          );
          request.files.add(multipartFile);
        }
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Multipart Error: $e');
    }
  }

  // معالجة الاستجابة
  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return json.decode(response.body);
    } else {
      // تفريغ الاستجابة لاستخراج رسالة الخطأ المخصصة إن وجدت من السيرفر
      String errorMessage = response.reasonPhrase ?? 'Unknown Error';
      try {
        final errorBody = json.decode(response.body);
        if (errorBody['message'] != null) {
          errorMessage = errorBody['message'];
        }
      } catch (_) {
        // تجاهل الخطأ في حال لم يكن الرد بصيغة JSON
      }
      throw Exception('HTTP ${response.statusCode}: $errorMessage');
    }
  }

  // إغلاق الاتصال لتفريغ الذاكرة
  void dispose() {
    _client.close();
  }
}*/
