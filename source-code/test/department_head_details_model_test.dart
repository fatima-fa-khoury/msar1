import 'package:flutter_test/flutter_test.dart';
import 'package:msar1/core/models/department_head/department_head_details_model.dart';

const branchA = '01AAAAAAAAAAAAAAAAAAAAAAAA',
    branchB = '01BBBBBBBBBBBBBBBBBBBBBBBB';
Map<String, dynamic> realShape() => {
  'data': {
    'id': 1,
    'execution_mode': 'parallel',
    'lock_version': 5,
    'current_stage_status': null,
    'available_actions': [],
    'execution_tokens': [
      {
        'id': branchA,
        'transaction_stage_id': 501,
        'department_name': 'القسم الأول',
        'owner_id': 7,
        'status': 'active',
        'stage_status': 'working',
        'available_actions': [
          'reject',
          'cancel',
          'approve_closure_request',
          'decline_closure_request',
        ],
        'processing_deadline': {'is_overdue': true, 'is_paused': false},
      },
      {
        'id': branchB,
        'transaction_stage_id': 502,
        'department_name': 'القسم الثاني',
        'owner_id': 17,
        'status': 'active',
        'stage_status': 'working',
        'available_actions': [],
        'processing_deadline': {'is_overdue': true, 'is_paused': false},
      },
    ],
  },
  'stages': [
    {'id': 501, 'active_slot': 1, 'status': 'working'},
  ],
  'assignments': [
    {
      'id': 601,
      'transaction_stage_id': 501,
      'active_slot': 1,
      'employee_id': 8,
      'employee_name': 'موظف تجريبي',
    },
  ],
  'reviews': [
    {
      'id': 901,
      'stage_assignment_id': 601,
      'kind': 'missing_requirements',
      'submission': 'يرجى استكمال الوثيقة',
      'reviewed_at': null,
    },
  ],
  'requirements': [
    {
      'id': 1001,
      'name': 'وثيقة الترخيص',
      'is_required': 1,
      'received_at': null,
    },
  ],
  'review_requirements': [
    {'stage_review_id': 901, 'transaction_requirement_id': 1001},
  ],
  'pending_closure_requests': [
    {
      'id': 701,
      'transaction_stage_id': 501,
      'active_slot': 1,
      'kind': 'cancel',
    },
  ],
  'missing_requirement_exceptions': [
    {
      'id': 801,
      'transaction_stage_id': 501,
      'stage_assignment_id': 601,
      'requested_by': 8,
      'status': 'pending',
      'active_slot': 1,
      'consumed_at': null,
    },
  ],
};
void main() {
  test(
    'raw sibling collections resolve assignee, branch and missing-document names',
    () {
      final model = DepartmentHeadDetailsModel.fromJson(realShape());
      final data = model.transaction;
      final token = (data['execution_tokens'] as List).first as Map;
      expect(token['current_stage_status'], 'working');
      expect(token['current_owner_id'], 7);
      expect(token['current_assignment_id'], 601);
      expect(token['current_assignee_name'], 'موظف تجريبي');
      final review = (model.json['reviews'] as List).single as Map;
      expect(review['employee_name'], 'موظف تجريبي');
      expect(review['token_id'], branchA);
      expect(review['requirement_names'], ['وثيقة الترخيص']);
      final requirement = (model.json['requirements'] as List).single as Map;
      expect(requirement['is_required'], true);
      expect(requirement['is_received'], false);
    },
  );
  test(
    'parallel closure request uses its branch actions, never root actions',
    () {
      final model = DepartmentHeadDetailsModel.fromJson(realShape());
      final request =
          (model.json['pending_closure_requests'] as List).single as Map;
      expect(model.transaction['available_actions'], isEmpty);
      expect(
        model.ownerFor(request)['available_actions'],
        contains('approve_closure_request'),
      );
      expect(model.tokenFor(request), branchA);
    },
  );
  test(
    'own, consumed, old and unrelated exceptions do not expose decisions',
    () {
      final model = DepartmentHeadDetailsModel.fromJson(realShape());
      final row = Map<String, dynamic>.from(
        (model.json['missing_requirement_exceptions'] as List).single as Map,
      );
      expect(model.exceptionDecisions(row, 7), ['approve', 'decline']);
      for (final invalid in [
        {...row, 'requested_by': '7'},
        {...row, 'consumed_at': '2026-12-28T10:00:00Z'},
        {...row, 'status': 'consumed'},
        {...row, 'stage_assignment_id': 999},
        {...row, 'active_slot': null},
      ]) {
        expect(model.exceptionDecisions(invalid, 7), isEmpty);
      }
    },
  );
  test('approved unconsumed exception only exposes withdrawal', () {
    final model = DepartmentHeadDetailsModel.fromJson(realShape());
    final row = Map<String, dynamic>.from(
      (model.json['missing_requirement_exceptions'] as List).single as Map,
    )..['status'] = 'approved';
    expect(model.exceptionDecisions(row, 7), ['decline']);
  });
  test('conflicting explicit token and stage cannot select another owner', () {
    final model = DepartmentHeadDetailsModel.fromJson(realShape());
    expect(
      model.ownerFor({'token_id': branchB, 'transaction_stage_id': 501}),
      isEmpty,
    );
    expect(
      model.tokenFor({'token_id': branchB, 'transaction_stage_id': 501}),
      isNull,
    );
  });
  test('delay explanation requires own active overdue branch', () {
    final model = DepartmentHeadDetailsModel.fromJson(realShape());
    final token = (model.transaction['execution_tokens'] as List).first as Map;
    expect(model.canExplainDelay(token, 7), true);
    expect(model.canExplainDelay(token, 17), false);
    expect(
      model.canExplainDelay({
        ...token,
        'processing_deadline': {'is_overdue': true, 'is_paused': true},
      }, 7),
      false,
    );
    expect(
      model.canExplainDelay({...token, 'available_actions': []}, 7),
      false,
    );
  });
  test('serial active stage resolves custody without sending token id', () {
    final raw = realShape();
    raw['data'] = {
      'id': 1,
      'execution_mode': 'sequential',
      'current_owner_id': 7,
      'current_assignment_id': 601,
      'current_stage_status': 'working',
      'available_actions': ['reject', 'cancel'],
    };
    final model = DepartmentHeadDetailsModel.fromJson(raw);
    expect(model.transaction['current_stage_id'], 501);
    expect(model.transaction['current_assignee_name'], 'موظف تجريبي');
    expect(
      model.ownerFor({'transaction_stage_id': 501})['current_owner_id'],
      7,
    );
    expect(model.ownerFor({'transaction_stage_id': 502}), isEmpty);
    expect(model.tokenFor({'transaction_stage_id': 501}), isNull);
  });
}
