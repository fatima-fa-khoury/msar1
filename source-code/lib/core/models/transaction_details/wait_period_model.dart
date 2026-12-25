
import '../reception/api_date_parser.dart';

class WaitPeriodModel {
  final int id;
  final int transactionStageId;
  final int stageReviewId;
  final int approvedBy;
  final int? resumedBy;
  final String reason;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String? completionNotes;
  final int? activeSlot;

  const WaitPeriodModel({
    required this.id,
    required this.transactionStageId,
    required this.stageReviewId,
    required this.approvedBy,
    required this.resumedBy,
    required this.reason,
    required this.startedAt,
    required this.endedAt,
    required this.completionNotes,
    required this.activeSlot,
  });

  factory WaitPeriodModel.fromJson(Map<String, dynamic> json) {
    return WaitPeriodModel(
      id: json['id'] as int,
      transactionStageId: json['transaction_stage_id'] as int,
      stageReviewId: json['stage_review_id'] as int,
      approvedBy: json['approved_by'] as int,
      resumedBy: json['resumed_by'] as int?,
      reason: json['reason'] as String,
      startedAt: parseRequiredApiDate(
        json['started_at'],
        'started_at',
      ),
      endedAt: parseApiDate(json['ended_at']),
      completionNotes: json['completion_notes'] as String?,
      activeSlot: json['active_slot'] as int?,
    );
  }
}
