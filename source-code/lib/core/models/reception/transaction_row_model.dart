
import 'transaction_model.dart';

class TransactionRowModel extends TransactionModel {
  final int elapsedSeconds;
  final int citizenWaitSeconds;
  final int closedPeriodSeconds;
  final int administrativeSeconds;
  final int targetSeconds;
  final int overdueSeconds;
  final bool isOverdue;
  final List<String> availableActions;

  TransactionRowModel({
    required TransactionModel transaction,
    required this.elapsedSeconds,
    required this.citizenWaitSeconds,
    required this.closedPeriodSeconds,
    required this.administrativeSeconds,
    required this.targetSeconds,
    required this.overdueSeconds,
    required this.isOverdue,
    required this.availableActions,
  }) : super(
          id: transaction.id,
          trackingNumber: transaction.trackingNumber,
          citizenId: transaction.citizenId,
          subject: transaction.subject,
          description: transaction.description,
          notes: transaction.notes,
          targetDays: transaction.targetDays,
          currentDepartmentId: transaction.currentDepartmentId,
          transactionTypeId: transaction.transactionTypeId,
          routingMode: transaction.routingMode,
          workflowVersionId: transaction.workflowVersionId,
          status: transaction.status,
          currentOwnerId: transaction.currentOwnerId,
          currentAssigneeId: transaction.currentAssigneeId,
          createdBy: transaction.createdBy,
          lockVersion: transaction.lockVersion,
          processingCompletedAt: transaction.processingCompletedAt,
          deliveredAt: transaction.deliveredAt,
          closedAt: transaction.closedAt,
          createdAt: transaction.createdAt,
          updatedAt: transaction.updatedAt,
        );

  factory TransactionRowModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final transaction = TransactionModel.fromJson(json);

    return TransactionRowModel(
      transaction: transaction,
      elapsedSeconds: _readInt(json, 'elapsed_seconds'),
      citizenWaitSeconds: _readInt(json, 'citizen_wait_seconds'),
      closedPeriodSeconds: _readInt(json, 'closed_period_seconds'),
      administrativeSeconds: _readInt(json, 'administrative_seconds'),
      targetSeconds: _readInt(json, 'target_seconds'),
      overdueSeconds: _readInt(json, 'overdue_seconds'),
      isOverdue: json['is_overdue'] as bool,
      availableActions: (json['available_actions'] as List)
          .map((action) => action as String)
          .toList(),
    );
  }

  static int _readInt(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];

    if (value is num) {
      return value.toInt();
    }

    throw FormatException(
      'Invalid numeric value for $key: $value',
    );
  }
}
