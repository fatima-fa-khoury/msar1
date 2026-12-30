/// Reads queue metadata without changing server order or granting actions.
class DepartmentHeadQueue {
  static Map? info(Map owner) => owner['queue'] is Map
      ? owner['queue'] as Map
      : owner['queue_info'] is Map
      ? owner['queue_info'] as Map
      : null;

  static String? reviewKind(Map owner) {
    if (owner['current_review_type'] is String) {
      return owner['current_review_type'] as String;
    }
    final actions = owner['available_actions'];
    if (actions is List) {
      if (actions.contains('approve_wait')) return 'missing_requirements';
      if (actions.contains('approve_stage')) return 'result';
    }
    return null;
  }

  static List<Map> owners(
    Map transaction, {
    int? departmentId,
    String stage = '',
    String reviewType = '',
  }) {
    if (transaction['execution_mode'] != 'parallel') return [transaction];
    final tokens = transaction['execution_tokens'];
    if (tokens is! List) return [];
    return [
      for (final token in tokens)
        if (token is Map &&
            (departmentId != null
                ? '${token['department_id']}' == '$departmentId'
                : (token['available_actions'] is List &&
                      (token['available_actions'] as List).isNotEmpty)) &&
            (stage.isEmpty ||
                '${token['current_stage_status'] ?? token['stage_status'] ?? info(token)?['queue']}' ==
                    stage) &&
            (reviewType.isEmpty ||
                reviewKind(token) == reviewType ||
                (reviewKind(token) == null && info(token)?['is_turn'] != true)))
          token,
    ];
  }

  static bool hasHeadTurn(
    Map transaction, {
    int? departmentId,
    String stage = '',
    String reviewType = '',
  }) =>
      owners(
        transaction,
        departmentId: departmentId,
        stage: stage,
        reviewType: reviewType,
      ).any((owner) {
        final queue = info(owner);
        final status =
            owner['current_stage_status'] ??
            owner['stage_status'] ??
            queue?['queue'];
        return queue?['is_turn'] == true &&
            ['awaiting_head', 'with_head', 'under_review'].contains(status);
      });
}
