import 'api_date_parser.dart';


class TransactionModel {
  final int id;
  final String trackingNumber;
  final int citizenId;
  final String subject;
  final String description;
  final String? notes;
  final int targetDays;
  final int? currentDepartmentId;
  final int transactionTypeId;
  final String routingMode;
  final int? workflowVersionId;
  final String status;
  final int currentOwnerId;
  final int? currentAssigneeId;
  final int createdBy;
  final int lockVersion;
 final DateTime? processingCompletedAt;
final DateTime? deliveredAt;
final DateTime? closedAt;
final DateTime? createdAt;
final DateTime? updatedAt;

  const TransactionModel({
    required this.id,
    required this.trackingNumber,
    required this.citizenId,
    required this.subject,
    required this.description,
    required this.notes,
    required this.targetDays,
    required this.currentDepartmentId,
    required this.transactionTypeId,
    required this.routingMode,
    required this.workflowVersionId,
    required this.status,
    required this.currentOwnerId,
    required this.currentAssigneeId,
    required this.createdBy,
    required this.lockVersion,
    required this.processingCompletedAt,
    required this.deliveredAt,
    required this.closedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as int,
      trackingNumber: json['tracking_number'] as String,
      citizenId: json['citizen_id'] as int,
      subject: json['subject'] as String,
      description: json['description'] as String,
      notes: json['notes'] as String?,
      targetDays: json['target_days'] as int,
      currentDepartmentId: json['current_department_id'] as int?,
      transactionTypeId: json['transaction_type_id'] as int,
      routingMode: json['routing_mode'] as String,
      workflowVersionId: json['workflow_version_id'] as int?,
      status: json['status'] as String,
      currentOwnerId: json['current_owner_id'] as int,
      currentAssigneeId: json['current_assignee_id'] as int?,
      createdBy: json['created_by'] as int,
      lockVersion: json['lock_version'] as int,
      processingCompletedAt:
    parseApiDate(json['processing_completed_at']),
deliveredAt: parseApiDate(json['delivered_at']),
closedAt: parseApiDate(json['closed_at']),
createdAt: parseApiDate(json['created_at']),
updatedAt: parseApiDate(json['updated_at']),
    );
  }
}
//لموديل الذي يستقبل بيانات المعاملة من السيرفر بعد إنشائها بنجاح.