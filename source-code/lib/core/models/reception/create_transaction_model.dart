
class CreateTransactionModel {
  final int citizenId;
  final int transactionTypeId;
  final String subject;
  final String description;
  final String? notes;
  final int? departmentId;

  const CreateTransactionModel({
    required this.citizenId,
    required this.transactionTypeId,
    required this.subject,
    required this.description,
    this.notes,
    this.departmentId,
  });

  Map<String, dynamic> toJson() {
    return {
      'citizen_id': citizenId,
      'transaction_type_id': transactionTypeId,
      'subject': subject,
      'description': description,
      if (notes != null) 'notes': notes,
      if (departmentId != null) 'department_id': departmentId,
    };
  }
}//Request Model
//الموديل مسؤول عن تجهيز البيانات التي سيرسلها التطبيق إلى السيرفر عند إنشاء معاملة.
//لم نضف routing_mode أو target_days أو workflow_version_id؛ لأن السيرفر هو الذي يحددها.
