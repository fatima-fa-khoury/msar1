//هاد موديل واحد لأربعة إجراءات عند رئيس القسم


class HeadReasonRequestModel {
  final int expectedVersion;
  final String reason;

  const HeadReasonRequestModel({
    required this.expectedVersion,
    required this.reason,
  });

  Map<String, dynamic> toJson() {
    return {
      'expected_version': expectedVersion,
      'reason': reason,
    };
  }
}
