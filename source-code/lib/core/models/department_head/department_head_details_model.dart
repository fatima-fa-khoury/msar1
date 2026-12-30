/// Joins the collections returned beside `data` without changing the API payload.
class DepartmentHeadDetailsModel {
  DepartmentHeadDetailsModel._(this.json);
  final Map<String, dynamic> json;

  static bool sameId(dynamic left, dynamic right) =>
      left != null && right != null && '$left' == '$right';
  static List<Map<String, dynamic>> rows(dynamic value) {
    final list = value is List
        ? value
        : value is Map
        ? value['data']
        : null;
    return list is List
        ? [
            for (final row in list)
              if (row is Map) Map<String, dynamic>.from(row),
          ]
        : [];
  }

  factory DepartmentHeadDetailsModel.fromJson(Map<String, dynamic> raw) {
    if (raw['data'] is! Map) {
      throw const FormatException('تعذّرت قراءة تفاصيل المعاملة.');
    }
    final result = Map<String, dynamic>.from(raw);
    final data = Map<String, dynamic>.from(raw['data'] as Map);
    final stages = rows(raw['stages']);
    final assignments = rows(raw['assignments']);
    final requirements = rows(raw['requirements']);
    final links = rows(raw['review_requirements']);
    final tokens = rows(data['execution_tokens']);
    for (final requirement in requirements) {
      if (requirement['is_required'] != null) {
        requirement['is_required'] =
            requirement['is_required'] == true ||
            requirement['is_required'] == 1 ||
            requirement['is_required'] == '1';
      }
      requirement['is_received'] ??= requirement['received_at'] != null;
    }
    result['requirements'] = requirements;

    Map<String, dynamic>? assignmentFor(
      dynamic stageId, [
      dynamic assignmentId,
    ]) {
      for (final assignment in assignments) {
        if (assignmentId != null && sameId(assignment['id'], assignmentId)) {
          return assignment;
        }
        if (assignmentId == null &&
            sameId(assignment['transaction_stage_id'], stageId) &&
            assignment['active_slot'] == 1) {
          return assignment;
        }
      }
      return null;
    }

    if (data['execution_mode'] != 'parallel') {
      Map<String, dynamic>? stage;
      for (final candidate in stages) {
        if (candidate['active_slot'] == 1) {
          stage = candidate;
          break;
        }
      }
      final assignment = assignmentFor(
        stage?['id'],
        data['current_assignment_id'],
      );
      data['current_stage_id'] ??=
          stage?['id'] ?? assignment?['transaction_stage_id'];
      data['current_stage_status'] ??= stage?['status'];
      data['current_assignment_id'] ??= assignment?['id'];
      data['current_assignee_name'] ??= assignment?['employee_name'];
    }

    for (final token in tokens) {
      final assignment = assignmentFor(token['transaction_stage_id']);
      token['current_stage_status'] ??= token['stage_status'];
      token['current_assignment_id'] ??= assignment?['id'];
      token['current_assignee_name'] ??= assignment?['employee_name'];
      token['current_owner_id'] ??= token['owner_id'];
    }
    if (data.containsKey('execution_tokens')) data['execution_tokens'] = tokens;

    Map<String, dynamic> contextual(Map<String, dynamic> row) {
      final joined = Map<String, dynamic>.from(row);
      for (final stage in stages) {
        if (sameId(joined['transaction_stage_id'], stage['id'])) {
          joined['department_name'] ??= stage['department_name'];
          break;
        }
      }
      for (final token in tokens) {
        if (sameId(
          joined['transaction_stage_id'],
          token['transaction_stage_id'],
        )) {
          joined['token_id'] ??= token['id'];
          joined['department_name'] ??= token['department_name'];
          break;
        }
      }
      return joined;
    }

    result['reviews'] = [
      for (final rawReview in rows(raw['reviews']))
        (() {
          final review = Map<String, dynamic>.from(rawReview);
          final assignment = assignmentFor(null, review['stage_assignment_id']);
          review['employee_name'] ??= assignment?['employee_name'];
          review['transaction_stage_id'] ??=
              assignment?['transaction_stage_id'];
          final names = <String>[];
          for (final link in links) {
            if (!sameId(link['stage_review_id'], review['id'])) continue;
            for (final requirement in requirements) {
              if (sameId(
                    requirement['id'],
                    link['transaction_requirement_id'],
                  ) &&
                  requirement['name'] is String) {
                names.add(requirement['name'] as String);
              }
            }
          }
          if (names.isNotEmpty) review['requirement_names'] = names;
          return contextual(review);
        })(),
    ];
    for (final key in [
      'pending_closure_requests',
      'closure_requests',
      'closures',
      'processing_deadline_alerts',
      'missing_requirement_exceptions',
      'delay_explanations',
      'wait_periods',
    ]) {
      if (raw.containsKey(key)) {
        result[key] = [for (final row in rows(raw[key])) contextual(row)];
      }
    }
    if (raw['pending_closure_request'] is Map) {
      result['pending_closure_request'] = contextual(
        Map<String, dynamic>.from(raw['pending_closure_request'] as Map),
      );
    }
    result['data'] = data;
    return DepartmentHeadDetailsModel._(result);
  }

  Map<String, dynamic> get transaction =>
      Map<String, dynamic>.from(json['data'] as Map);

  Map<String, dynamic> ownerFor(Map record) {
    final data = transaction;
    if (data['execution_mode'] != 'parallel') {
      if (record['transaction_stage_id'] != null &&
          !sameId(record['transaction_stage_id'], data['current_stage_id'])) {
        return {};
      }
      return data;
    }
    for (final token in rows(data['execution_tokens'])) {
      if (record['token_id'] != null) {
        if (!sameId(record['token_id'], token['id'])) continue;
        if (record['transaction_stage_id'] != null &&
            !sameId(
              record['transaction_stage_id'],
              token['transaction_stage_id'],
            )) {
          return {};
        }
        return token;
      }
      if (sameId(
        record['transaction_stage_id'],
        token['transaction_stage_id'],
      )) {
        return token;
      }
    }
    return {};
  }

  String? tokenFor(Map record) => transaction['execution_mode'] == 'parallel'
      ? ownerFor(record)['id']?.toString()
      : null;

  List<String> exceptionDecisions(Map record, int? actorId) {
    if (actorId == null ||
        sameId(record['requested_by'], actorId) ||
        record['active_slot'] != 1 ||
        record['consumed_at'] != null) {
      return [];
    }
    final owner = ownerFor(record);
    final actions = owner['available_actions'] as List? ?? [];
    final authorized = actions.contains('reject') || actions.contains('cancel');
    if (!authorized ||
        owner['current_stage_status'] != 'working' ||
        !sameId(
          owner['current_assignment_id'],
          record['stage_assignment_id'],
        )) {
      return [];
    }
    if (record['status'] == 'pending') return ['approve', 'decline'];
    if (record['status'] == 'approved') return ['decline'];
    return [];
  }

  bool canExplainDelay(Map owner, int? actorId) {
    final deadline = owner['processing_deadline'] as Map? ?? {};
    final actions = owner['available_actions'] as List? ?? [];
    return actorId != null &&
        sameId(owner['current_owner_id'], actorId) &&
        (actions.contains('reject') || actions.contains('cancel')) &&
        deadline['is_overdue'] == true &&
        deadline['is_paused'] != true;
  }
}
