import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/network/api_constants.dart';

import 'package:msar1/core/models/reception/citizen_model.dart';
import 'package:msar1/core/models/reception/create_transaction_model.dart';
import 'package:msar1/core/models/reception/transaction_model.dart';
import 'package:msar1/core/models/reception/transaction_type_model.dart';
import '../citizen_search/citizen_search_service.dart';

import '../../department_service.dart';

export '../../department_service.dart' show DepartmentOption;
import '../transaction_read_service.dart';


class CreateTransactionService {
  const CreateTransactionService(this._api);

  final ApiClient _api;


  // البحث عن المواطن بالرقم الوطني
 Future<CitizenModel?> findCitizen(String nationalId) {
  return CitizenSearchService(_api).findCitizen(nationalId);
}

  // جلب أنواع المعاملات
 Future<List<TransactionTypeModel>> getTransactionTypes() async {
  final types =
      await TransactionReadService(_api).getTypes();

  return types
      .where((type) => type.isActive)
      .toList();
}

  // جلب الأقسام النشطة
 Future<List<DepartmentOption>> getDepartments() {
  return DepartmentService(_api).getDepartments(
    activeOnly: true,
  );
}

  // إنشاء المعاملة
  Future<TransactionModel> createTransaction(
    CreateTransactionModel request, {
    required String idempotencyKey,
  }) async {
    final response = await _api.post(
      ApiConstants.transactions,
      request.toJson(),
      idempotencyKey: idempotencyKey,
    );

    return TransactionModel.fromJson(
      response['data'] as Map<String, dynamic>,
    );
  }
}