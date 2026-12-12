import 'package:get/get.dart';

/// In-memory demo authentication. Credentials and codes are not sent anywhere.
class AuthController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxString accessToken = ''.obs;
  final RxString userName = ''.obs;
  final RxString userEmail = ''.obs;
  final RxString pendingEmail = ''.obs;
  final RxString challengeId = ''.obs;
  final RxString otpType = 'LOGIN'.obs;
  String _passwordResetToken = '';

  bool get isSignedIn => accessToken.value.isNotEmpty;
  bool get hasVerifiedPasswordResetCode => _passwordResetToken.isNotEmpty;

  Future<bool> restoreSession() async => isSignedIn;

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    try {
      pendingEmail.value = email.trim().toLowerCase();
      userEmail.value = pendingEmail.value;
      userName.value = pendingEmail.value.split('@').first;
      accessToken.value = 'static-demo-session';
      otpType.value = 'LOGIN';
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    isLoading.value = true;
    try {
      pendingEmail.value = email.trim().toLowerCase();
      userEmail.value = pendingEmail.value;
      userName.value = name.trim();
      accessToken.value = 'static-demo-session';
      otpType.value = 'LOGIN';
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> verifyCode(String code) async {
    isLoading.value = true;
    try {
      if (otpType.value == 'PASSWORD_RESET') {
        _passwordResetToken = 'static-demo-reset';
      } else if (otpType.value == 'ACCOUNT_VERIFY') {
        userName.value = userName.value.isEmpty
            ? pendingEmail.value.split('@').first
            : userName.value;
        userEmail.value = pendingEmail.value;
      } else {
        userEmail.value = pendingEmail.value;
        userName.value = pendingEmail.value.split('@').first;
        accessToken.value = 'static-demo-session';
      }
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> resendCode() async => null;

  Future<String?> requestPasswordReset(String email) async {
    pendingEmail.value = email.trim().toLowerCase();
    otpType.value = 'PASSWORD_RESET';
    _passwordResetToken = '';
    return null;
  }

  Future<String?> resetPassword(String newPassword) async {
    if (_passwordResetToken.isEmpty)
      return 'Enter the demo verification code first.';
    _passwordResetToken = '';
    otpType.value = 'LOGIN';
    return null;
  }

  Future<String?> signOut() async {
    _clearSession();
    return null;
  }

  void _clearSession() {
    accessToken.value = '';
    userName.value = '';
    userEmail.value = '';
    pendingEmail.value = '';
    challengeId.value = '';
    otpType.value = 'LOGIN';
    _passwordResetToken = '';
  }
}
