//هاد لإجراء استلام رئيس القسم للمعاملة.


class ReceiveStageRequestModel {
  final int expectedVersion;

  const ReceiveStageRequestModel({
    required this.expectedVersion,
  });

  Map<String, dynamic> toJson() {
    return {
      'expected_version': expectedVersion,
    };
  }
}
