//هاد لإسناد المعاملة لموظف من نفس القسم.


class AssignTransactionRequestModel {
  final int expectedVersion;
  final int employeeId;//معرّف الموظف اللي اختاره رئيس القسم من القائمة
  final String? reason;

  const AssignTransactionRequestModel({
    required this.expectedVersion,
    required this.employeeId,
    this.reason,
  });

  Map<String, dynamic> toJson() {
    return {
      'expected_version': expectedVersion,
      'employee_id': employeeId,
      if (reason != null) 'reason': reason,
    };
  }
}
