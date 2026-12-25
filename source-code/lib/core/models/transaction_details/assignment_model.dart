
import '../reception/api_date_parser.dart';

class AssignmentModel {
  final int id;
  final int transactionStageId;//رقم المرحلة التي أُسندت للموظف
  final int employeeId;//رقم الموظف الذي اسند اليه التكليف.
  final int assignedBy;//رقم المستخدم الذي قام بالتكليف
  final int? activeSlot;//يوضح حالة التكليف النشط، وممكن يكون null بعد انتهاء التكليف
  final DateTime assignedAt;//وقت إنشاء التكليف
  final DateTime? receivedAt;//وقت استلام الموظف للتكليف
  final DateTime? endedAt;//وقت انتهاء التكليف
  final String? reason;//سبب التكليف، وممكن يكون null

  const AssignmentModel({
    required this.id,
    required this.transactionStageId,
    required this.employeeId,
    required this.assignedBy,
    required this.activeSlot,
    required this.assignedAt,
    required this.receivedAt,
    required this.endedAt,
    required this.reason,
  });

  factory AssignmentModel.fromJson(Map<String, dynamic> json) {
    return AssignmentModel(
      id: json['id'] as int,
      transactionStageId: json['transaction_stage_id'] as int,
      employeeId: json['employee_id'] as int,
      assignedBy: json['assigned_by'] as int,
      activeSlot: json['active_slot'] as int?,
      assignedAt: parseRequiredApiDate(
        json['assigned_at'],
        'assigned_at',
      ),
      receivedAt: parseApiDate(json['received_at']),
      endedAt: parseApiDate(json['ended_at']),
      reason: json['reason'] as String?,
    );
  }
}//الموديل اللي بيمثل تكليف موظف بمعالجة مرحلة معيّنة.
