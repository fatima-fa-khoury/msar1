//عرض الأقسام ومعرفة القسم الحالي للمعاملة

import '../reception/api_date_parser.dart';

class DepartmentModel {
  final int id;
  final String name;
  final String type;
  final int? parentId;
  final String? description;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // العلاقات المحمّلة من API
  final Map<String, dynamic>? parent;
  final Map<String, dynamic>? currentHeadHistory;

  const DepartmentModel({
    required this.id,
    required this.name,
    required this.type,
    required this.parentId,
    required this.description,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.parent,
    required this.currentHeadHistory,
  });

  factory DepartmentModel.fromJson(Map<String, dynamic> json) {
    return DepartmentModel(
      id: json['id'] as int,
      name: json['name'] as String,
      type: json['type'] as String,
      parentId: json['parent_id'] as int?,
      description: json['description'] as String?,
      isActive: json['is_active'] as bool,
      createdAt: parseApiDate(json['created_at']),
      updatedAt: parseApiDate(json['updated_at']),
      parent: json['parent'] == null
          ? null
          : Map<String, dynamic>.from(json['parent'] as Map),
      currentHeadHistory: json['current_head_history'] == null//بيحتوي معلومات الرئيس الحالي، إذا موجود
          ? null
          : Map<String, dynamic>.from(
              json['current_head_history'] as Map,
            ),
    );
  }
}
