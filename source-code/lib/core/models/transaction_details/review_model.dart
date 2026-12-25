
import '../reception/api_date_parser.dart';

class ReviewModel {
  final int id;
  final int stageAssignmentId;//	رقم التكليف المرتبط بالمراجعة
  final String kind;//نوع المراجعة، مثل missing_requirements
  final String submission;//	النص أو الطلب المقدّم للمراجعة
  final DateTime submittedAt;//	وقت تقديم المراجعة
  final int? reviewedBy;//رقم المستخدم الذي راجع الطلب
  final String? decision;//القرار، مثل approved
  final String? reason;//	سبب القرار
  final DateTime? reviewedAt;//وقت اتخاذ القرار

  const ReviewModel({
    required this.id,
    required this.stageAssignmentId,
    required this.kind,
    required this.submission,
    required this.submittedAt,
    required this.reviewedBy,
    required this.decision,
    required this.reason,
    required this.reviewedAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as int,
      stageAssignmentId: json['stage_assignment_id'] as int,
      kind: json['kind'] as String,
      submission: json['submission'] as String,
      submittedAt: parseRequiredApiDate(
        json['submitted_at'],
        'submitted_at',
      ),
      reviewedBy: json['reviewed_by'] as int?,
      decision: json['decision'] as String?,
      reason: json['reason'] as String?,
      reviewedAt: parseApiDate(json['reviewed_at']),
    );
  }
}//هذا الموديل بيمثل طلب المراجعة أو القرار المرتبط بتكليف الموظف، مثل طلب استكمال وثائق ناقصة.
/*
ليش بعض الحقول nullable؟

لأن المراجعة ممكن تكون مقدّمة ولسه ما صدر القرار بشأنها؛ لذلك افترضنا أن reviewed_by وdecision وreviewed_at ممكن يرجعوا null. هذا افتراض مبني على دورة العمل، وليس مؤكداً من عينة JSON وحدها، ولازم نتحقق منه إذا توفر مثال لمراجعة معلّقة.




*/