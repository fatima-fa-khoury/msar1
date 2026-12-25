
import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/network/api_constants.dart';

import 'package:msar1/core/models/reception/transaction_row_model.dart';
import 'package:msar1/core/models/transaction_details/transaction_detail_model.dart';

import '../transaction_read_service.dart';

typedef CompletedRow = ({
  TransactionRowModel transaction,
  String citizenName,
  String typeName,
});

typedef CompletedPage = ({
  List<CompletedRow> rows,
  int page,
  int lastPage,
});

extension DeliveryState on TransactionRowModel {
  bool get isDelivered => deliveredAt != null;

  bool get canDeliver =>
      status == 'completed' &&
      !isDelivered &&
      availableActions.contains('deliver');
}

class CompletedTransactionsService {
  const CompletedTransactionsService(this._api);

  final ApiClient _api;

  TransactionReadService get _reader =>
      TransactionReadService(_api);

  Future<TransactionDetailModel> getDetail(int id) {
    return _reader.getDetail(id);
  }

  Future<CompletedPage> search({
    required String query,
    int page = 1,
  }) async {
    final result = await _reader.getPage({
      'status': 'completed',
      'search': query.trim(),
      'page': '$page',
      'per_page': '10',
    });

    if (result.rows.isEmpty) {
      return (
        rows: <CompletedRow>[],
        page: result.page,
        lastPage: result.lastPage,
      );
    }

    final types = await _reader.getTypes();

    final typeNames = {
      for (final type in types) type.id: type.name,
    };

    final citizens = <int, Future<String>>{};

    final rows = await Future.wait(
      result.rows.map((transaction) async {
        final citizenName = await citizens.putIfAbsent(
          transaction.citizenId,
          () => _citizenName(transaction.citizenId),
        );

        return (
          transaction: transaction,
          citizenName: citizenName,
          typeName: typeNames[transaction.transactionTypeId]
              ?? 'نوع غير متاح',
        );
      }),
    );

    return (
      rows: rows,
      page: result.page,
      lastPage: result.lastPage,
    );
  }

  Future<String> _citizenName(int id) async {
    try {
      final citizen = await _reader.getCitizen(id);
      return citizen.fullName;
    } on ApiException catch (e) {
      if (e.statusCode == 403 || e.statusCode == 404) {
        return 'بيانات المواطن غير متاحة';
      }
      rethrow;
    }
  }

  Future<void> deliver({
    required int id,
    required int version,
    required String requestKey,
  }) async {
    await _api.post(
      ApiConstants.deliverTransaction(id),
      {'expected_version': version},
      idempotencyKey: requestKey,
    );
  }
}
