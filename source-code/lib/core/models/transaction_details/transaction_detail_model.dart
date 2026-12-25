
import 'stage_model.dart';
import 'assignment_model.dart';
import 'review_model.dart';
import 'wait_period_model.dart';
import 'closure_model.dart';
import '../reception/transaction_row_model.dart';
import 'event_page_model.dart';
import 'closure_request_model.dart';

class TransactionDetailModel {
  final TransactionRowModel data;
  final List<StageModel> stages;
  final List<AssignmentModel> assignments;
  final List<ReviewModel> reviews;
  final List<WaitPeriodModel> waitPeriods;
  final List<ClosureModel> closures;

  // نحافظ على بيانات الصفحة كاملة، بما فيها معلومات الترقيم.
 final EventPageModel events;

  final List<ClosureRequestModel> closureRequests;
final ClosureRequestModel? pendingClosureRequest;

  const TransactionDetailModel({
    required this.data,
    required this.stages,
    required this.assignments,
    required this.reviews,
    required this.waitPeriods,
    required this.closures,
    required this.events,
    required this.closureRequests,
    required this.pendingClosureRequest,
  });

StageModel? get currentStage {  //مشان اقدر عرف المرحلة الحالية مباشرة
  for (final stage in stages) {
    if (stage.activeSlot == 1) {
      return stage;
    }
  }
  return null;
}

AssignmentModel? get currentAssignment {//مشان جيب التكليف النشط المرتبط بالمرحلة الحالية
  final stage = currentStage;

  if (stage == null) return null;

  for (final assignment in assignments) {
    if (assignment.transactionStageId == stage.id &&
        assignment.activeSlot == 1) {
      return assignment;
    }
  }

  return null;
}

bool canPerform(String action) {
  return data.availableActions.contains(action);
}

  factory TransactionDetailModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return TransactionDetailModel(
     data: TransactionRowModel.fromJson(
        Map<String, dynamic>.from(json['data'] as Map),
      ),

      stages: (json['stages'] as List)
          .map(
            (item) => StageModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),

      assignments: (json['assignments'] as List)
          .map(
            (item) => AssignmentModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),

      reviews: (json['reviews'] as List)
          .map(
            (item) => ReviewModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),

      waitPeriods: (json['wait_periods'] as List)
          .map(
            (item) => WaitPeriodModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),

      closures: (json['closures'] as List)
          .map(
            (item) => ClosureModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),

     events: EventPageModel.fromJson(
  Map<String, dynamic>.from(json['events'] as Map),
),
   closureRequests: (json['closure_requests'] as List)
    .map(
      (item) => ClosureRequestModel.fromJson(
        Map<String, dynamic>.from(item as Map),
      ),
    )
    .toList(),

pendingClosureRequest:
    json['pending_closure_request'] == null
        ? null
        : ClosureRequestModel.fromJson(
            Map<String, dynamic>.from(
              json['pending_closure_request'] as Map,
            ),
          ),  
    );
  }
}
