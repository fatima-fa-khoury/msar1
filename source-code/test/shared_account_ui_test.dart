import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/theme/department_head_theme.dart';
import 'package:msar1/features/auth/login_provider.dart';
import 'package:msar1/features/auth/login_service.dart';
import 'package:msar1/features/auth/profile_provider.dart';
import 'package:msar1/features/department_head/department_head_service.dart';
import 'package:msar1/screens/auth_screens/account_profile_content.dart';
import 'package:msar1/screens/auth_screens/login_screen.dart';
import 'package:msar1/screens/department_head_screens/department_head_profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _user = <String, dynamic>{
  'id': 7,
  'name': 'حساب رئيس قسم تجريبي',
  'employee_number': 'HEAD-007',
  'email': 'head@example.test',
  'roles': ['department_head'],
  'is_active': true,
  'department': {'id': 2, 'name': 'قسم تجريبي'},
};

http.Response _json(Object data, [int status = 200]) => http.Response(
  jsonEncode(data),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  setUpAll(() async {
    for (final entry in {
      'NotoSansArabic': 'assets/font/NotoSansArabic-Variable.ttf',
      'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
    }.entries) {
      final loader = FontLoader(entry.key)
        ..addFont(rootBundle.load(entry.value));
      await loader.load();
    }
  });

  Future<void> screen(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1280, 1000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: DepartmentHeadTheme.light,
        home: MediaQuery(
          data: MediaQueryData(size: size, disableAnimations: true),
          child: Directionality(textDirection: TextDirection.rtl, child: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> preview(WidgetTester tester, GlobalKey key, String name) async {
    if (!const bool.fromEnvironment('SAVE_UI_PREVIEW')) return;
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(
        'ui_previews/$name.png',
      ).writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  testWidgets(
    'Diab login validates, prevents duplicate submission and preserves authenticated callback',
    (tester) async {
      final response = Completer<http.Response>();
      final requests = <http.Request>[];
      final api = ApiClient(
        client: MockClient((request) {
          requests.add(request);
          return response.future;
        }),
      );
      final provider = LoginProvider(LoginService(api));
      Map<String, dynamic>? authenticated;
      await screen(
        tester,
        LoginScreen(
          provider: provider,
          onAuthenticated: (user) => authenticated = user,
        ),
      );
      expect(find.text('مسار'), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(requests, isEmpty);
      expect(find.text('يرجى إدخال البريد الإلكتروني'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'head@example.test',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'test-only-password',
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(provider.isLoading, isTrue);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      expect(
        tester.widget<TextFormField>(find.byType(TextFormField).first).enabled,
        isFalse,
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(requests, hasLength(1));
      expect(requests.single.method, 'POST');
      expect(requests.single.url.path, '/api/v1/auth/login');
      expect(jsonDecode(requests.single.body), {
        'email': 'head@example.test',
        'password': 'test-only-password',
      });
      response.complete(
        _json({'access_token': 'test-only-token', 'user': _user}),
      );
      await tester.pumpAndSettle();
      expect(authenticated?['roles'], ['department_head']);
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).at(1))
            .controller!
            .text,
        isEmpty,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      provider.dispose();
      api.dispose();
    },
  );

  for (final mobile in [false, true]) {
    final label = mobile ? 'mobile' : 'desktop';
    testWidgets('login and profile stay RTL on $label and show server data', (
      tester,
    ) async {
      final api = ApiClient(client: MockClient((_) async => _json({}, 401)));
      final provider = LoginProvider(LoginService(api));
      final key = GlobalKey();
      final size = mobile ? const Size(390, 900) : const Size(1440, 1100);
      await screen(
        tester,
        RepaintBoundary(
          key: key,
          child: LoginScreen(provider: provider, onAuthenticated: (_) {}),
        ),
        size: size,
      );
      await preview(tester, key, 'shared-login-$label');
      expect(tester.takeException(), isNull);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'head@example.test',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'test-only-password',
      );
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(
        find.text('البريد الإلكتروني أو كلمة المرور غير صحيحة.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'other@example.test',
      );
      await tester.pumpAndSettle();
      expect(provider.error, isNull);

      final profileKey = GlobalKey();
      await screen(
        tester,
        RepaintBoundary(
          key: profileKey,
          child: const Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: AccountProfileContent(
                user: _user,
                role: AccountProfileRole.departmentHead,
              ),
            ),
          ),
        ),
        size: size,
      );
      expect(find.text('HEAD-007'), findsOneWidget);
      expect(find.text('head@example.test'), findsOneWidget);
      expect(find.text('رئيس القسم'), findsOneWidget);
      expect(find.text('موظف القسم'), findsNothing);
      expect(tester.takeException(), isNull);
      await preview(tester, profileKey, 'shared-profile-$label');
      await tester.pumpWidget(const SizedBox());
      provider.dispose();
      api.dispose();
    });
  }

  testWidgets(
    'head profile refresh uses bearer, retains data on failure and ends unauthorized session',
    (tester) async {
      var calls = 0;
      var ended = 0;
      final service = DepartmentHeadService(
        client: MockClient((request) async {
          expect(request.url.path, '/api/v1/auth/me');
          expect(request.headers['Authorization'], 'Bearer test-only-token');
          calls++;
          return switch (calls) {
            1 => _json({
              'user': {..._user, 'name': 'الاسم المحدث من الخادم'},
            }),
            2 => _json({'message': 'تعذّر الاتصال مؤقتاً'}, 503),
            _ => _json({'message': 'انتهت الجلسة'}, 401),
          };
        }),
      )..token = 'test-only-token';
      service.onUnauthorized = () => ended++;
      await screen(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: DepartmentHeadProfileScreen(user: _user, service: service),
          ),
        ),
      );
      expect(find.text('الاسم المحدث من الخادم'), findsOneWidget);
      await tester.tap(find.text('تحديث بيانات الحساب'));
      await tester.pumpAndSettle();
      expect(find.text('الاسم المحدث من الخادم'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(ended, 1);
      expect(service.token, isNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      service.dispose();
    },
  );

  test(
    'profile request completing after disposal does not notify or replace data',
    () async {
      final response = Completer<Map<String, dynamic>>();
      final provider = ProfileProvider.fromLoader(
        () => response.future,
        initialUser: _user,
      );
      var notifications = 0;
      provider.addListener(() => notifications++);
      final pending = provider.loadProfile();
      expect(notifications, 1);
      provider.dispose();
      response.complete({..._user, 'name': 'late response'});
      await pending;
      expect(notifications, 1);
      expect(provider.user, _user);
    },
  );
}
