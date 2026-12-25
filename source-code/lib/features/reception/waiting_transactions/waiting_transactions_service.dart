
import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/network/api_constants.dart';

import 'package:msar1/core/models/reception/citizen_model.dart';
import 'package:msar1/core/models/transaction_details/transaction_detail_model.dart';
import 'package:msar1/core/models/transaction_details/wait_period_model.dart';

import '../citizen_search/citizen_search_service.dart';
import '../../department_service.dart';
import '../transaction_read_service.dart';

extension WaitingDetail on TransactionDetailModel {
  WaitPeriodModel? get activeWait {
    for (final wait in waitPeriods) {
      if (wait.activeSlot == 1 && wait.endedAt == null) {
        return wait;
      }
    }
    return null;
  }

  String? get missingRequirements {
    final wait = activeWait;

    if (wait == null) return null;

    for (final review in reviews) {
      if (review.id == wait.stageReviewId &&
          review.kind == 'missing_requirements') {
        return review.submission;
      }
    }

    return null;
  }

  bool get canResume =>
      data.status == 'waiting_citizen' &&
      activeWait != null &&
      data.availableActions.contains('resume');
}

class WaitingRow {
  const WaitingRow({
    required this.detail,
    required this.citizenName,
    required this.departmentName,
  });

  final TransactionDetailModel detail;
  final String citizenName;
  final String departmentName;
}

typedef WaitingPage = ({
  List<WaitingRow> rows,
  int page,
  int lastPage,
});

class WaitingTransactionsService {
  const WaitingTransactionsService(this._api);

  final ApiClient _api;

 
Future<TransactionDetailModel> getDetail(int id) {
  return TransactionReadService(_api).getDetail(id);
}

Future<CitizenModel> _getCitizen(int id) {
  return TransactionReadService(_api).getCitizen(id);
}


  


  Future<WaitingPage> getWaitingTransactions({
    String search = '',
    int page = 1,
  }) async {
    final query = search.trim();

    final filters = <String, String>{
      'status': 'waiting_citizen',
      'page': '$page',
      'per_page': '10',
    };

    if (RegExp(r'^[0-9]{11}$').hasMatch(query)) {
      final citizen = await CitizenSearchService(_api)
          .findCitizen(query);

      if (citizen == null) {
        return (rows: <WaitingRow>[], page: 1, lastPage: 1);
      }

      filters['citizen_id'] = '${citizen.id}';
    } else if (query.isNotEmpty) {
      filters['search'] = query;
    }

   final response =
    await TransactionReadService(_api).getPage(filters);

final items = response.rows;

    final departments = items.isEmpty
        ? <DepartmentOption>[]
        : await DepartmentService(_api).getDepartments();

    final names = {
      for (final department in departments)
        department.id: department.name,
    };

    final citizens = <int, Future<CitizenModel>>{};

    final rows = await Future.wait(
      items.map((item) async {
       final detail = await getDetail(item.id);

        if (detail.data.status != 'waiting_citizen') {
          return null;
        }

        final citizenId = detail.data.citizenId;

        final citizen = await citizens.putIfAbsent(
          citizenId,
          () => _getCitizen(citizenId),
        );

        int? departmentId;

        for (final stage in detail.stages) {
          if (stage.id ==
              detail.activeWait?.transactionStageId) {
            departmentId = stage.departmentId;
            break;
          }
        }

        return WaitingRow(
          detail: detail,
          citizenName: citizen.fullName,
          departmentName:
              names[departmentId] ?? 'غير متاح',
        );
      }),
    );

   return (
  rows: rows.whereType<WaitingRow>().toList(),
  page: response.page,
  lastPage: response.lastPage,
);
  }

  Future<void> resume({
    required int id,
    required int version,
    required String reason,
    required String requestKey,
  }) async {
    await _api.post(
      ApiConstants.resumeTransaction(id),
      {
        'expected_version': version,
        'reason': reason,
      },
      idempotencyKey: requestKey,
    );
  }
}
