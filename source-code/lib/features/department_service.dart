import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/network/api_constants.dart';

typedef DepartmentOption = ({int id, String name});

class DepartmentService {
  const DepartmentService(this._api);

  final ApiClient _api;

  Future<List<DepartmentOption>> getDepartments({
    bool activeOnly = false,
  }) async {
    final response = await _api.getCached(
      ApiConstants.departments,
      queryParameters: activeOnly
          ? {'is_active': '1'}
          : null,
    );

    return (response['data'] as List).map((json) {
      return (
        id: json['id'] as int,
        name: json['name'] as String,
      );
    }).toList();
  }
}