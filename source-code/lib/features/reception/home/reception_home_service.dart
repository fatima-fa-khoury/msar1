
import '../../../core/network/api_constants.dart';
import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/models/reception/reception_home_data.dart';

class ReceptionHomeService {
  ReceptionHomeService(this._client);

  final ApiClient _client;

  Future<ReceptionHomeData> getHomeData() async {
    var user = _client.currentUser;

    if (user == null) {
      final response = await _client.get(
        ApiConstants.authMe,
      );

      final data = response['user'];

      if (data is! Map<String, dynamic>) {
        throw const ApiException(
          'تعذّر قراءة بيانات المستخدم.',
        );
      }

      user = data;
      _client.setCurrentUser(user);
    }

    final roles = List<String>.from(user['roles']);

    return ReceptionHomeData(
      employeeName: user['name'],
      roleName: roles.contains('receptionist')
          ? 'موظف النافذة الواحدة'
          : 'مستخدم النظام',
      officeName: user['department']?['name'] ?? '',
      sessionTitle: 'حالة الحساب',
      sessionDescription: user['is_active'] == true
          ? 'الحساب نشط'
          : 'الحساب غير نشط',
    );
  }
}


 /*import '../../../core/network/api_constants.dart';
import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/models/reception/reception_home_data.dart';


class ReceptionHomeService {
  ReceptionHomeService(this._client);

  final ApiClient _client;

  Future<ReceptionHomeData> getHomeData() async {
    final response = await _client.get(ApiConstants.authMe);

    final user = response['user'];

    final roles = List<String>.from(user['roles']);

    return ReceptionHomeData(
      employeeName: user['name'],
      roleName: roles.contains('receptionist')
          ? 'موظف النافذة الواحدة'
          : 'مستخدم النظام',
      officeName: user['department']?['name'] ?? '',
      sessionTitle: 'حالة الحساب',
      sessionDescription: user['is_active'] == true
          ? 'الحساب نشط'
          : 'الحساب غير نشط',
    );
  }
}*/




