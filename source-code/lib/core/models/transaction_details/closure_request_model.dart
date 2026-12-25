
import '../reception/api_date_parser.dart';

class ClosureRequestModel {
  final int id;
  final int transactionId;
  final int transactionStageId;
  final int stageAssignmentId;
  final int requestedBy;
  final String action;
  final String reason;
  final String status;
  final int? activeSlot;
  final int? reviewedBy;
  final String? reviewReason;
  final DateTime requestedAt;
  final DateTime? reviewedAt;

  const ClosureRequestModel({
    required this.id,
    required this.transactionId,
    required this.transactionStageId,
    required this.stageAssignmentId,
    required this.requestedBy,
    required this.action,
    required this.reason,
    required this.status,
    required this.activeSlot,
    required this.reviewedBy,
    required this.reviewReason,
    required this.requestedAt,
    required this.reviewedAt,
  });

  factory ClosureRequestModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return ClosureRequestModel(
      id: json['id'] as int,
      transactionId: json['transaction_id'] as int,
      transactionStageId:
          json['transaction_stage_id'] as int,
      stageAssignmentId:
          json['stage_assignment_id'] as int,
      requestedBy: json['requested_by'] as int,
      action: json['action'] as String,
      reason: json['reason'] as String,
      status: json['status'] as String,
      activeSlot: json['active_slot'] as int?,
      reviewedBy: json['reviewed_by'] as int?,
      reviewReason: json['review_reason'] as String?,
      requestedAt: parseRequiredApiDate(
        json['requested_at'],
        'requested_at',
      ),
      reviewedAt: parseApiDate(json['reviewed_at']),
    );
  }

  bool get isPending => status == 'pending';

  bool get isApproved => status == 'approved';

  bool get isDeclined => status == 'declined';

  bool get isSuperseded => status == 'superseded';
}
