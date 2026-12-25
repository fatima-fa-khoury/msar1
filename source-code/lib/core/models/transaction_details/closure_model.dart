
import '../reception/api_date_parser.dart';

class ClosureModel {
  final int id;
  final int transactionId;
  final int transactionStageId;
  final String status;
  final String? reason;
  final int closedBy;
  final DateTime closedAt;
  final DateTime? reopenedAt;
  final int? reopenedBy;

  const ClosureModel({
    required this.id,
    required this.transactionId,
    required this.transactionStageId,
    required this.status,
    required this.reason,
    required this.closedBy,
    required this.closedAt,
    required this.reopenedAt,
    required this.reopenedBy,
  });

  factory ClosureModel.fromJson(Map<String, dynamic> json) {
    return ClosureModel(
      id: json['id'] as int,
      transactionId: json['transaction_id'] as int,
      transactionStageId: json['transaction_stage_id'] as int,
      status: json['status'] as String,
      reason: json['reason'] as String?,
      closedBy: json['closed_by'] as int,
      closedAt: parseRequiredApiDate(
        json['closed_at'],
        'closed_at',
      ),
      reopenedAt: parseApiDate(json['reopened_at']),
      reopenedBy: json['reopened_by'] as int?,
    );
  }
}
