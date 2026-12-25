//هاد لاعتماد نتيجة الموظف، وبعدها رئيس القسم بيقرر يكمل مسار المعاملة أو ينهيها.
//في عنا ثلاث حالات: إنهاء يدوي، تحويل يدوي لقسم آخر، أو اعتماد مسار تلقائي.

class ApproveStageRequestModel {
  final int expectedVersion;
  final int? departmentId;
  final bool? finish;

  const ApproveStageRequestModel.manualFinish({
    required this.expectedVersion,
  })  : departmentId = null,
        finish = true;

  const ApproveStageRequestModel.manualTransfer({
    required this.expectedVersion,
    required int departmentId,
  })  : departmentId = departmentId,
        finish = null;

  const ApproveStageRequestModel.automatic({
    required this.expectedVersion,
  })  : departmentId = null,
        finish = null;

  Map<String, dynamic> toJson() {
    return {
      'expected_version': expectedVersion,
      if (departmentId != null)
        'department_id': departmentId,
      if (finish != null) 'finish': finish,
    };
  }
}
