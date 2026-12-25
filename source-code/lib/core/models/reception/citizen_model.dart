import 'api_date_parser.dart';


class CitizenModel {
  final int id;
  final String fullName;
  final String? nationalId;//الرقم الوطني ممكن يرجع null أو يكون محجوباً حسب صلاحية المستخدم.
  final String phone;
  final  DateTime?  createdAt;
  final  DateTime? updatedAt;

  const CitizenModel({
    required this.id,
    required this.fullName,
    required this.nationalId,
    required this.phone,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CitizenModel.fromJson(Map<String, dynamic> json) {
    return CitizenModel(
      id: json['id'] as int,
      fullName: json['full_name'] as String,
      nationalId: json['national_id'] as String?,
      phone: json['phone'] as String,
      createdAt: parseApiDate(json['created_at']),
updatedAt: parseApiDate(json['updated_at']),

    /*  createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,*/
    );
  }
}//ما أضفنا toJson() هون لأن هذا موديل استقبال بيانات المواطن من الـAPI
