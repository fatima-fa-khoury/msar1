
class ReceptionHomeData {
  const ReceptionHomeData({
    required this.employeeName,
    required this.roleName,
    required this.officeName,
    required this.sessionTitle,
    required this.sessionDescription,
  });

  final String employeeName;
  final String roleName;
  final String officeName;
  final String sessionTitle;
  final String sessionDescription;

  factory ReceptionHomeData.fromJson(Map<String, dynamic> json) {
    return ReceptionHomeData(
      employeeName: json['employee_name'] as String,
      roleName: json['role_name'] as String,
      officeName: json['office_name'] as String,
      sessionTitle: json['session_title'] as String,
      sessionDescription: json['session_description'] as String,
    );
  }
}
