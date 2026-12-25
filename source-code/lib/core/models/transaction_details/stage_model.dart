
import '../reception/api_date_parser.dart';

class StageModel {
  final int id;
  final int transactionId;
  final int sequence;
  final int? workflowStepId;
  final int departmentId;
  final String status;
  final int? activeSlot;
  final DateTime openedAt;
  final DateTime? receivedAt;
  final DateTime? completedAt;
  final DateTime? dueAt;
  final String? result;

  const StageModel({
    required this.id,
    required this.transactionId,
    required this.sequence,
    required this.workflowStepId,
    required this.departmentId,
    required this.status,
    required this.activeSlot,
    required this.openedAt,
    required this.receivedAt,
    required this.completedAt,
    required this.dueAt,
    required this.result,
  });

  factory StageModel.fromJson(Map<String, dynamic> json) {
    return StageModel(
      id: json['id'] as int,
      transactionId: json['transaction_id'] as int,
      sequence: json['sequence'] as int,
      workflowStepId: json['workflow_step_id'] as int?,
      departmentId: json['department_id'] as int,
      status: json['status'] as String,
      activeSlot: json['active_slot'] as int?,
      openedAt: parseRequiredApiDate(
        json['opened_at'],
        'opened_at',
      ),
      receivedAt: parseApiDate(json['received_at']),
      completedAt: parseApiDate(json['completed_at']),
      dueAt: parseApiDate(json['due_at']),
      result: json['result'] as String?,
    );
  }
}
