import 'package:get/get.dart';
import 'package:shob_now_app/core/services/api_client.dart';

class AuthController extends GetxController {
  final ApiClient _api = ApiClient();
  final RxBool isLoading = false.obs;
  final RxString accessToken = ''.obs;
  final RxString userName = ''.obs;
  final RxString pendingEmail = ''.obs;
  final RxString challengeId = ''.obs;
  final RxString otpType = 'LOGIN'.obs;

  bool get isSignedIn => accessToken.value.isNotEmpty;

  Future<String?> login({required String email, required String password}) async {
    isLoading.value = true;
    try {
      final result = await _api.post('/auth/login', {'email': email, 'password': password});
      final data = result is Map ? result['data'] : null;
      if (data is Map) {
        pendingEmail.value = email.trim();
        challengeId.value = '${data['challengeId'] ?? ''}';
        otpType.value = data['requiresVerification'] == true ? 'ACCOUNT_VERIFY' : 'LOGIN';
        final user = data['user'];
        if (user is Map) userName.value = '${user['name'] ?? user['firstName'] ?? email.split('@').first}';
      }
      if (data is! Map) return 'We could not confirm your sign-in. Please try again.';
      return null;
    } catch (error) {
      return error.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> register({required String name, required String email, required String phone, required String password}) async {
    isLoading.value = true;
    try {
      await _api.post('/auth/register', {'name': name, 'email': email, 'phoneNumber': phone, 'password': password, 'confirmPassword': password});
      pendingEmail.value = email.trim();
      challengeId.value = '';
      otpType.value = 'ACCOUNT_VERIFY';
      return null;
    } catch (error) {
      return error.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> verifyCode(String code) async {
    isLoading.value = true;
    try {
      final result = await _api.post('/auth/verify-otp', {
        'email': pendingEmail.value,
        'code': code,
        'type': otpType.value,
        if (challengeId.value.isNotEmpty) 'challengeId': challengeId.value,
      });
      final data = result is Map ? result['data'] : null;
      if (data is Map && data['accessToken'] != null) {
        accessToken.value = '${data['accessToken']}';
        final user = data['user'];
        userName.value = user is Map ? '${user['name'] ?? pendingEmail.value.split('@').first}' : pendingEmail.value.split('@').first;
      }
      return null;
    } catch (error) {
      return error.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  void signOut() {
    accessToken.value = '';
    userName.value = '';
  }
}
