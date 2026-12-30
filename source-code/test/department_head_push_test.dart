import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:msar1/features/department_head/department_head_push_provider.dart';
import 'package:msar1/features/department_head/department_head_service.dart';

class TestPushBridge implements DepartmentHeadPushBridge {
  bool allowed = true;
  int deletes = 0, tokenReads = 0, permissionRequests = 0;
  final tokens = StreamController<String>.broadcast(sync: true);
  final foreground = StreamController<Map<String, dynamic>>.broadcast(
    sync: true,
  );
  final clicks = StreamController<Map<String, dynamic>>.broadcast(sync: true);
  @override
  String get platform => 'web';
  @override
  Future<bool> hasPermission() async => allowed;
  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return allowed;
  }

  @override
  Future<String?> getToken() async {
    tokenReads++;
    return 'fcm-test-token-123456789012345';
  }

  @override
  Future<void> deleteToken() async {
    deletes++;
  }

  @override
  Stream<String> get tokenRefresh => tokens.stream;
  @override
  Stream<Map<String, dynamic>> get messages => foreground.stream;
  @override
  Stream<Map<String, dynamic>> get opened => clicks.stream;
  @override
  Future<Map<String, dynamic>?> initialMessage() async => null;
  Future<void> close() async {
    await tokens.close();
    await foreground.close();
    await clicks.close();
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test(
    'FCM registration uses stable device UUID and supports token rotation',
    () async {
      final requests = <http.Request>[];
      final rotated = Completer<void>();
      final api = DepartmentHeadService(
        client: MockClient((r) async {
          requests.add(r);
          if (requests.length == 2) rotated.complete();
          return http.Response('{}', 200);
        }),
      )..token = 'session-token';
      final bridge = TestPushBridge();
      final push = DepartmentHeadPushProvider(
        api,
        bridge: bridge,
        onOpenTransaction: (_) async {},
        onMessage: () {},
      );
      await push.enable();
      expect(push.enabled, isTrue);
      final first = jsonDecode(requests.first.body) as Map;
      expect(requests.first.method, 'PUT');
      expect(requests.first.url.path, endsWith('/notifications/devices'));
      expect(requests.first.headers['Authorization'], 'Bearer session-token');
      expect(requests.first.headers.containsKey('Idempotency-Key'), isFalse);
      expect(first.containsKey('expected_version'), isFalse);
      expect(
        first['device_id'],
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-8[0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
      bridge.tokens.add('rotated-test-token-123456789012345');
      await rotated.future;
      final second = jsonDecode(requests.last.body) as Map;
      expect(second['device_id'], first['device_id']);
      expect(second['token'], 'rotated-test-token-123456789012345');
      expect(await push.deviceId(), first['device_id']);
      push.dispose();
      await bridge.close();
      api.dispose();
    },
  );
  test(
    'permission denial does not retrieve or register an FCM token',
    () async {
      var requests = 0;
      final api = DepartmentHeadService(
        client: MockClient((r) async {
          requests++;
          return http.Response('{}', 200);
        }),
      );
      final bridge = TestPushBridge()..allowed = false;
      final push = DepartmentHeadPushProvider(
        api,
        bridge: bridge,
        onOpenTransaction: (_) async {},
        onMessage: () {},
      );
      await push.enable();
      expect(requests, 0);
      expect(bridge.tokenReads, 0);
      expect(push.enabled, isFalse);
      expect(push.error, isNotNull);
      push.dispose();
      await bridge.close();
      api.dispose();
    },
  );
  test(
    'push clicks accept transaction IDs only and stop after disabling',
    () async {
      final requests = <http.Request>[];
      final api = DepartmentHeadService(
        client: MockClient((r) async {
          requests.add(r);
          return http.Response('{}', 200);
        }),
      );
      final bridge = TestPushBridge();
      final opened = <dynamic>[];
      var messages = 0;
      final push = DepartmentHeadPushProvider(
        api,
        bridge: bridge,
        onOpenTransaction: (id) async {
          opened.add(id);
        },
        onMessage: () => messages++,
      );
      await push.start();
      expect(bridge.permissionRequests, 0);
      bridge.clicks.add({'transaction_id': '44'});
      bridge.clicks.add({'transaction_id': 'https://other.invalid'});
      bridge.foreground.add({});
      expect(opened, [44]);
      expect(messages, 1);
      await push.disable();
      expect(requests.last.method, 'DELETE');
      expect(requests.last.url.path, contains('/notifications/devices/'));
      expect(bridge.deletes, 1);
      expect(push.enabled, isFalse);
      bridge.clicks.add({'transaction_id': 45});
      expect(opened, [44]);
      push.dispose();
      await bridge.close();
      api.dispose();
    },
  );
  test('local FCM token is deleted even if server unregister fails', () async {
    final api = DepartmentHeadService(
      client: MockClient(
        (r) async => http.Response('{}', r.method == 'DELETE' ? 503 : 200),
      ),
    );
    final bridge = TestPushBridge();
    final push = DepartmentHeadPushProvider(
      api,
      bridge: bridge,
      onOpenTransaction: (_) async {},
      onMessage: () {},
    );
    await push.enable();
    await push.disable();
    expect(bridge.deletes, 1);
    expect(push.enabled, isFalse);
    expect(push.error, isNotNull);
    push.dispose();
    await bridge.close();
    api.dispose();
  });
}
