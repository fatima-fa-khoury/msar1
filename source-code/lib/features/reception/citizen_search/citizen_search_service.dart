
import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/network/api_constants.dart';
import 'package:msar1/core/models/reception/citizen_model.dart';
import 'package:msar1/core/models/reception/citizen_input_model.dart';

class CitizenSearchService {
  const CitizenSearchService(this._api);

  final ApiClient _api;

  // البحث عن مواطن بالرقم الوطني
  Future<CitizenModel?> findCitizen(String nationalId) async {
    final response = await _api.post(
      ApiConstants.citizenSearch,
      {'national_id': nationalId.trim()},
    );

    final citizens = response['data'] as List;

    if (citizens.isEmpty) return null;

    return CitizenModel.fromJson(
      citizens.first as Map<String, dynamic>,
    );
  }

  // تسجيل مواطن جديد
  Future<CitizenModel> registerCitizen(
    CitizenInputModel citizen,
  ) async {
    final response = await _api.post(
      ApiConstants.citizens,
      citizen.toJson(),
    );

    return CitizenModel.fromJson(
      response['data'] as Map<String, dynamic>,
    );
  }
}
