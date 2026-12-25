
class CitizenInputModel {
  final String fullName;
  final String nationalId;
  final String phone;

  const CitizenInputModel({
    required this.fullName,
    required this.nationalId,
    required this.phone,
  });

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'national_id': nationalId,
      'phone': phone,
    };
  }
}
//وظيفة هذا الموديل تجهيز البيانات للإرسال.