//هاد لرئيس القسم حتى يوافق على طلب رفض أو إلغاء مقدم من موظف القسم، أو يرفض هاد الطلب.


class ClosureDecisionRequestModel {
  final int expectedVersion;
  final String reviewReason;

  const ClosureDecisionRequestModel({
    required this.expectedVersion,
    required this.reviewReason,
  });

  Map<String, dynamic> toJson() {
    return {
      'expected_version': expectedVersion,
      'review_reason': reviewReason,
    };
  }
}
//هون لازم نرسل review_reason مو reason، والحد الأقصى 2000 حرف. ومعرّف طلب الإغلاق بينحط بالرابط، مو بجسم الطلب.