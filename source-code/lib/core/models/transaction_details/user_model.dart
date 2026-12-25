
import '../reception/api_date_parser.dart';

class UserModel {
  final int id;
  final String name;
  final String email;
  final DateTime? emailVerifiedAt;
  final int? departmentId;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // أدوار المستخدم تأتي ككائنات من API
  final List<Map<String, dynamic>> roles;

  // القسم المرتبط بالمستخدم، وقد يكون null
  final Map<String, dynamic>? department;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.emailVerifiedAt,
    required this.departmentId,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.roles,
    required this.department,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      emailVerifiedAt:
          parseApiDate(json['email_verified_at']),
      departmentId: json['department_id'] as int?,
      isActive: json['is_active'] as bool,
      createdAt: parseApiDate(json['created_at']),
      updatedAt: parseApiDate(json['updated_at']),
      roles: (json['roles'] as List)
          .map(
            (role) => Map<String, dynamic>.from(
              role as Map,
            ),
          )
          .toList(),
      department: json['department'] == null
          ? null
          : Map<String, dynamic>.from(
              json['department'] as Map,
            ),
    );
  }

  bool hasRole(String roleName) {
    return roles.any(
      (role) => role['name'] == roleName,
    );
  }
}//هاد الموديل بيحتاجه رئيس القسم حتى يشوف موظفي قسمه ويختار الموظف اللي رح يكلّفه بمعاملة.
