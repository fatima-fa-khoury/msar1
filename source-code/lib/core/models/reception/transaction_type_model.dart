
import 'api_date_parser.dart';


class TransactionTypeModel {
  final int id;
  final String name;
  final String? description;
  final int targetDays;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String routingMode;

  const TransactionTypeModel({
    required this.id,
    required this.name,
    required this.description,
    required this.targetDays,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.routingMode,
  });

  factory TransactionTypeModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return TransactionTypeModel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      targetDays: json['target_days'] as int,
      isActive: json['is_active'] as bool,
      createdAt: parseApiDate(json['created_at']),
       updatedAt: parseApiDate(json['updated_at']),
      routingMode: json['routing_mode'] as String,
    );
  }
}
//هذا الموديل مخصص لاستقبال أنواع المعاملات من السيرفر، وليس لإرسال نوع معاملة جديد