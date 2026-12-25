//Service مشترك لقراءة المعاملات
import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/network/api_constants.dart';

import 'package:msar1/core/models/reception/citizen_model.dart';
import 'package:msar1/core/models/reception/transaction_row_model.dart';
import 'package:msar1/core/models/reception/transaction_type_model.dart';
import 'package:msar1/core/models/transaction_details/transaction_detail_model.dart';

class TransactionReadService {
  const TransactionReadService(this._api);

  final ApiClient _api;

  // جلب تفاصيل المعاملة
  Future<TransactionDetailModel> getDetail(int id) async {
    final response = await _api.get(
      ApiConstants.transactionDetails(id),
    );

    return TransactionDetailModel.fromJson(
      response as Map<String, dynamic>,
    );
  }

  // جلب بيانات المواطن
  Future<CitizenModel> getCitizen(int id) async {
    final response = await _api.get(
      ApiConstants.citizenDetails(id),
    );

    return CitizenModel.fromJson(
      response['data'] as Map<String, dynamic>,
    );
  }

  // جلب أنواع المعاملات
  Future<List<TransactionTypeModel>> getTypes() async {
    final response = await _api.getCached(
      ApiConstants.transactionTypes,
    );

    return (response['data'] as List)
        .cast<Map<String, dynamic>>()
        .map(TransactionTypeModel.fromJson)
        .toList();
  }

  // جلب قائمة المعاملات مع الفلاتر
  Future<({
    List<TransactionRowModel> rows,
    int page,
    int lastPage,
  })> getPage(Map<String, String> filters) async {
    final response = await _api.get(
      ApiConstants.transactions,
      queryParameters: filters,
    );

    return (
      rows: (response['data'] as List)
          .cast<Map<String, dynamic>>()
          .map(TransactionRowModel.fromJson)
          .toList(),
      page: response['current_page'] as int,
      lastPage: response['last_page'] as int,
    );
  }
}//هاد السيرفيس مسؤول عن القراءة فقط، ورح نقدر نستخدمه لاحقاً بواجهات رئيس القسم والموظف كمان
