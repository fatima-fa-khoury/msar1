import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:msar1/core/models/department_head/department_head_queue.dart';
import 'package:msar1/core/network/api_download.dart';
import 'package:msar1/core/theme/department_head_theme.dart';
import 'package:msar1/features/department_head/department_head_service.dart';
import 'package:msar1/features/department_head/department_head_provider.dart';
import 'package:msar1/features/department_head/department_head_details_provider.dart';
import 'package:msar1/screens/department_head_screens/department_head_home_screen.dart';
import 'package:msar1/screens/department_head_screens/department_head_review_screen.dart';
import 'package:msar1/screens/widgets/department_head_transactions_table.dart';

const excelMime =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

void main() {
  test(
    'preserves server queue order and original ranks across pagination and review filters',
    () async {
      final service = DepartmentHeadService(
        client: MockClient((r) async {
          if (r.url.path.endsWith('/summary')) {
            return http.Response('{"data":{}}', 200);
          }
          expect(r.url.queryParameters.containsKey('sort'), isFalse);
          final page = int.parse(r.url.queryParameters['page']!);
          final ids = page == 1 ? [40, 3, 21] : [1, 45, 10];
          return http.Response(
            jsonEncode({
              'data': [
                for (final id in ids)
                  {
                    'id': id,
                    'queue': {
                      'position': id == 40 ? 1 : id + 1,
                      'is_turn': id == 40,
                    },
                  },
              ],
              'current_page': page,
              'last_page': 2,
              'total': 45,
            }),
            200,
          );
        }),
      );
      final provider = DepartmentHeadProvider(service);
      await provider.load(page: 1, waitingCitizen: false);
      expect((provider.listing['data'] as List).map((e) => e['id']), [
        40,
        3,
        21,
      ]);
      await provider.load(
        page: 2,
        waitingCitizen: false,
        stage: 'under_review',
        reviewType: 'missing_requirements',
      );
      expect((provider.listing['data'] as List).map((e) => e['id']), [
        1,
        45,
        10,
      ]);
      expect(provider.listing['data'][0]['queue']['position'], 2);
      expect(provider.appliedFilters, {
        'current_stage_status': 'under_review',
        'current_review_type': 'missing_requirements',
      });
      provider.dispose();
      service.dispose();
    },
  );

  const parallel = {
    'execution_mode': 'parallel',
    'execution_tokens': [
      {
        'id': 'other',
        'department_id': 9,
        'department_name': 'قسم آخر',
        'current_stage_status': 'under_review',
        'queue': {'is_turn': true, 'position': 1},
        'available_actions': ['approve_stage'],
      },
      {
        'id': 'own',
        'department_id': 2,
        'department_name': 'قسمي',
        'current_stage_status': 'under_review',
        'queue': {'is_turn': false, 'position': 4},
        'available_actions': [],
      },
    ],
  };
  test(
    'parallel highlighting uses the scoped branch and never infers eligibility',
    () {
      expect(
        DepartmentHeadQueue.hasHeadTurn(parallel, departmentId: 2),
        isFalse,
      );
      expect(
        DepartmentHeadQueue.hasHeadTurn(parallel, departmentId: 9),
        isTrue,
      );
      expect(
        DepartmentHeadQueue.hasHeadTurn(
          parallel,
          departmentId: 9,
          stage: 'awaiting_head',
        ),
        isFalse,
      );
      expect(
        DepartmentHeadQueue.hasHeadTurn({
          'current_stage_status': 'under_review',
          'queue': {'position': 1, 'is_turn': false},
        }),
        isFalse,
      );
      expect(
        DepartmentHeadQueue.info({
          'queue_info': {'position': 2},
        })?['position'],
        2,
      );
    },
  );

  test(
    'parallel shared queue does not highlight a result turn in missing requirements tab',
    () {
      const transaction = {
        'execution_mode': 'parallel',
        'execution_tokens': [
          {
            'department_id': 2,
            'stage_status': 'under_review',
            'available_actions': ['approve_stage'],
            'queue': {'position': 1, 'is_turn': true},
          },
          {
            'department_id': 2,
            'stage_status': 'under_review',
            'available_actions': [],
            'queue': {'position': 2, 'is_turn': false},
          },
        ],
      };
      expect(
        DepartmentHeadQueue.hasHeadTurn(
          transaction,
          departmentId: 2,
          reviewType: 'missing_requirements',
        ),
        isFalse,
      );
      expect(
        DepartmentHeadQueue.hasHeadTurn(
          transaction,
          departmentId: 2,
          reviewType: 'result',
        ),
        isTrue,
      );
      expect(
        DepartmentHeadQueue.owners(
          transaction,
          departmentId: 2,
          reviewType: 'missing_requirements',
        ).length,
        1,
      );
    },
  );

  for (final width in [320.0, 1400.0]) {
    testWidgets('queue labels respect department at width $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: DepartmentHeadTheme.light,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SingleChildScrollView(
                child: DepartmentHeadTransactionsTable(
                  rows: const [
                    {
                      ...parallel,
                      'id': 42,
                      'tracking_number': 'MSR-42',
                      'delay_indicator': 'yellow',
                    },
                  ],
                  busy: false,
                  onOpen: (_) {},
                  departmentId: 2,
                  stage: 'under_review',
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('ترتيب الطابور: 4'), findsOneWidget);
      expect(find.text('فرع قسمي'), findsOneWidget);
      expect(find.text('فرع قسم آخر'), findsNothing);
      expect(find.text('الدور الحالي'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('review explains shared results and missing requirements queue', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DepartmentHeadReviewScreen(
          reviews: [],
          requirements: [],
          transaction: {
            'current_stage_status': 'under_review',
            'available_actions': [],
            'queue_info': {'position': 2, 'is_turn': false},
          },
        ),
      ),
    );
    expect(
      find.textContaining('النتائج والنواقص تشتركان في طابور مراجعة واحد'),
      findsOneWidget,
    );
    expect(find.widgetWithText(FilledButton, 'اعتماد النتيجة'), findsNothing);
  });

  test(
    'download filenames prefer UTF-8 extended header and fall back safely',
    () {
      final encoded = Uri.encodeComponent('معاملات القسم.xlsx');
      expect(
        ApiDownload.dispositionFileName(
          "attachment; filename=backup.xlsx; filename*=UTF-8''$encoded",
        ),
        'معاملات القسم.xlsx',
      );
      expect(
        ApiDownload.dispositionFileName(
          'attachment; filename="report; part 1.xlsx"',
        ),
        'report; part 1.xlsx',
      );
      expect(
        ApiDownload.dispositionFileName(
          "attachment; filename=backup.xlsx; filename*=UTF-8''%ZZ",
        ),
        'backup.xlsx',
      );
      expect(ApiDownload.dispositionFileName(null), isNull);
    },
  );

  test(
    'Excel export preserves server filename and bytes while dropping display parameters',
    () async {
      final service = DepartmentHeadService(
        client: MockClient((r) async {
          expect(r.url.queryParameters, {'status': 'in_progress'});
          return http.Response.bytes(
            [80, 75, 0, 255],
            200,
            headers: {
              'content-type': excelMime,
              'content-disposition': 'attachment; filename="../../report.xlsx"',
            },
          );
        }),
      );
      final file = await service.exportTransactionsFile({
        'status': 'in_progress',
        'page': '2',
        'per_page': '25',
        'filter_options_only': '1',
      });
      expect(file.fileName, 'report.xlsx');
      expect(file.bytes, [80, 75, 0, 255]);
      service.dispose();
    },
  );

  test('JSON success is not saved as Excel', () async {
    final service = DepartmentHeadService(
      client: MockClient(
        (_) async => http.Response(
          '{}',
          200,
          headers: {'content-type': 'application/json'},
        ),
      ),
    );
    await expectLater(
      service.exportTransactionsFile({}),
      throwsA(isA<HeadApiError>()),
    );
    service.dispose();
  });

  for (final retry in ['60', 'Thu, 01 Jan 2099 00:00:00 GMT']) {
    test(
      '429 honors Retry-After $retry without another transport request',
      () async {
        var calls = 0;
        final service = DepartmentHeadService(
          client: MockClient((_) async {
            calls++;
            return http.Response(
              '{"message":"rate limited","code":"TOO_MANY_REQUESTS"}',
              429,
              headers: {'retry-after': retry},
            );
          }),
        );
        await expectLater(
          service.request('/transactions'),
          throwsA(
            isA<HeadApiError>()
                .having((e) => e.code, 'code', 'TOO_MANY_REQUESTS')
                .having(
                  (e) => e.retryAfter!.inSeconds,
                  'seconds',
                  greaterThan(0),
                ),
          ),
        );
        await expectLater(
          service.request('/transactions'),
          throwsA(isA<HeadApiError>().having((e) => e.status, 'status', 429)),
        );
        expect(calls, 1);
        service.dispose();
      },
    );
  }

  test('zero Retry-After allows an explicit new request', () async {
    var calls = 0;
    final service = DepartmentHeadService(
      client: MockClient(
        (_) async => ++calls == 1
            ? http.Response('{}', 429, headers: {'retry-after': '0'})
            : http.Response('{}', 200),
      ),
    );
    await expectLater(
      service.request('/transactions'),
      throwsA(isA<HeadApiError>()),
    );
    await service.request('/transactions');
    expect(calls, 2);
    service.dispose();
  });

  test(
    'approval code survives adapter and rejected POST is not retried',
    () async {
      var posts = 0;
      final service = DepartmentHeadService(
        client: MockClient((r) async {
          if (r.method == 'POST') {
            posts++;
            return http.Response(
              '{"message":"No current custody","code":"WORKFLOW_APPROVAL_FORBIDDEN"}',
              403,
            );
          }
          return http.Response(
            '{"data":{"id":1,"lock_version":5,"available_actions":[]}}',
            200,
          );
        }),
      );
      service.token = 'test-token';
      final provider = DepartmentHeadDetailsProvider(service, 1);
      await provider.load();
      expect(await provider.command('approve', {'department_id': 2}), isFalse);
      expect(provider.error, contains('لم يسمح الخادم باعتماد المعاملة'));
      expect(provider.error, contains('No current custody'));
      expect(posts, 1);
      expect(service.token, 'test-token');
      provider.dispose();
      service.dispose();
    },
  );

  testWidgets(
    'Excel uses applied listing filters instead of unsubmitted search',
    (tester) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final requests = <http.Request>[];
      final service = DepartmentHeadService(
        client: MockClient((r) async {
          requests.add(r);
          if (r.url.path.endsWith('/export')) {
            return http.Response('{"message":"test stops before saving"}', 422);
          }
          return http.Response(
            jsonEncode(
              r.url.path.endsWith('/summary')
                  ? {'data': {}}
                  : r.url.path.endsWith('/unread-count')
                  ? {
                      'data': {'unread_count': 0},
                    }
                  : {'data': [], 'last_page': 1, 'total': 0},
            ),
            200,
          );
        }),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: DepartmentHeadTheme.light,
          home: DepartmentHeadHomeScreen(
            service: service,
            user: const {
              'id': 7,
              'department': {'id': 2},
            },
            onLogout: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('معاملات القسم').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'NOT-APPLIED');
      await tester.ensureVisible(find.text('تصدير Excel'));
      await tester.tap(find.text('تصدير Excel'));
      await tester.pumpAndSettle();
      expect(
        requests
            .lastWhere((r) => r.url.path.endsWith('/export'))
            .url
            .queryParameters
            .containsKey('search'),
        isFalse,
      );
      await tester.pumpWidget(const SizedBox());
      service.dispose();
    },
  );
}
