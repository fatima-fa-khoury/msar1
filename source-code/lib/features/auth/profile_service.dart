
import 'package:msar1/core/network/api_client.dart';
import 'package:msar1/core/network/api_constants.dart';

class ProfileService {
  const ProfileService(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _api.get(ApiConstants.authMe);

    if (response is! Map<String, dynamic>) {
      throw const ApiException(
        'تعذّرت قراءة بيانات الحساب.',
      );
    }

    final user = response['user'];

    if (user is! Map<String, dynamic>) {
      throw const ApiException(
        'تعذّرت قراءة بيانات المستخدم.',
      );
    }

    return user;
  }
}
/*شو بيعمل الكود؟
- بيجلب بيانات المستخدم الحالي من authMe.
- بيستخدم الـApiClient الموجود عندك، واللي بيضيف التوكن تلقائياً إذا كانت الجلسة مهيأة.
- بيتحقق من شكل الاستجابة.
- بيرجع بيانات المستخدم للـProvider.*/