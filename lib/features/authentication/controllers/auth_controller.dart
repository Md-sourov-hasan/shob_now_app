import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/app_snackbar.dart';
import 'package:shob_now_app/core/constants/api_endpoints.dart';
import 'package:shob_now_app/core/services/api_client.dart';

class AuthController extends GetxController {
  final ApiClient _api = ApiClient();
  final FlutterSecureStorage _secureStorage = FlutterSecureStorage();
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

  static const String _refreshTokenKey = 'shobnow.auth.refresh_token';

  Future<bool> restoreSession() async {
    if (isLoading.value) return false;
    isLoading.value = true;
    _log('Session restore started.');
    try {
      final savedRefreshToken = await _secureStorage.read(
        key: _refreshTokenKey,
      );
      if (savedRefreshToken == null || savedRefreshToken.isEmpty) {
        _log('No saved refresh token; route to login.');
        return false;
      }

      final result = await _api.post(ApiEndpoints.authRefreshToken, {
        'refreshToken': savedRefreshToken,
      }, showApiErrors: false);
      final data = _data(result, 'session refresh');
      final nextAccessToken = data['accessToken']?.toString() ?? '';
      final rotatedRefreshToken = data['_refreshToken']?.toString() ?? '';
      if (nextAccessToken.isEmpty || rotatedRefreshToken.isEmpty) {
        throw const ApiException(
          'The server did not return a complete refreshed session.',
        );
      }

      await _secureStorage.write(
        key: _refreshTokenKey,
        value: rotatedRefreshToken,
      );
      _applyUser(data['user']);
      accessToken.value = nextAccessToken;
      _log('Refresh succeeded; rotated refresh token saved securely.');
      return true;
    } catch (error, stackTrace) {
      if (error is ApiException && error.statusCode == 401) {
        await _secureStorage.delete(key: _refreshTokenKey);
        _clearSession();
        _log('Saved refresh token was rejected; local session removed.');
      } else {
        _log('Session restore failed: $error\n$stackTrace');
        if (error is ApiException) AppSnackbar.showApiError(error.message);
      }
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) => _runAuthRequest('login', () async {
    final normalizedEmail = email.trim().toLowerCase();
    final result = await _api.post(ApiEndpoints.authLogin, {
      'email': normalizedEmail,
      'password': password,
    }, showApiErrors: false);
    final data = _data(result, 'login');
    final responseEmail = data['email']?.toString().trim().toLowerCase();
    pendingEmail.value = responseEmail?.isNotEmpty == true
        ? responseEmail!
        : normalizedEmail;
    final requiresVerification =
        data['requiresVerification'] == true ||
        data['nextStep']?.toString() == 'VERIFY_EMAIL';
    challengeId.value = requiresVerification
        ? ''
        : data['challengeId']?.toString() ?? '';
    otpType.value = requiresVerification ? 'ACCOUNT_VERIFY' : 'LOGIN';
    _log(
      'Login accepted; OTP step=${otpType.value}, challenge=${challengeId.value.isNotEmpty ? 'present' : 'not required'}',
    );
  });

  Future<String?> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) => _runAuthRequest('register', () async {
    final normalizedEmail = email.trim().toLowerCase();
    final result = await _api.post(ApiEndpoints.authRegister, {
      'name': name.trim(),
      'email': normalizedEmail,
      if (phone.trim().isNotEmpty) 'phoneNumber': phone.trim(),
      'password': password,
      'confirmPassword': password,
    }, showApiErrors: false);
    final data = _data(result, 'registration');
    pendingEmail.value = normalizedEmail;
    challengeId.value = '';
    otpType.value = 'ACCOUNT_VERIFY';
    final registeredName = data['name']?.toString();
    if (registeredName != null && registeredName.isNotEmpty) {
      userName.value = registeredName;
    }
    _log(
      'Registration accepted; account verification OTP sent for ${_safeEmail(normalizedEmail)}',
    );
  });

  Future<String?> verifyCode(
    String code,
  ) => _runAuthRequest('verify-otp', () async {
    final result = await _api.post(ApiEndpoints.authVerifyOtp, {
      'email': pendingEmail.value,
      'code': code.trim(),
      'type': otpType.value,
      if (otpType.value == 'LOGIN' && challengeId.value.isNotEmpty)
        'challengeId': challengeId.value,
    }, showApiErrors: false);
    final data = _data(result, 'OTP verification');
    if (otpType.value == 'PASSWORD_RESET') {
      _passwordResetToken = data['resetToken']?.toString() ?? '';
      if (_passwordResetToken.isEmpty) {
        throw const ApiException(
          'The verification succeeded, but the reset session was missing.',
        );
      }
      _log('Password reset OTP verified; reset token received (value hidden).');
      return;
    }

    if (otpType.value == 'ACCOUNT_VERIFY') {
      _applyUser(data['user']);
      _log(
        'Account email verified; return user to sign-in. No session persisted.',
      );
      return;
    }

    final token = data['accessToken']?.toString() ?? '';
    final refreshToken = data['_refreshToken']?.toString() ?? '';
    if (token.isEmpty) {
      throw const ApiException(
        'Verification succeeded but the server did not provide a sign-in session.',
      );
    }
    if (refreshToken.isEmpty) {
      throw const ApiException(
        'The server did not provide a refresh session. Please try signing in again.',
      );
    }
    await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);
    accessToken.value = token;
    _applyUser(data['user']);
    _log('OTP verified; refresh token stored securely. Access token hidden.');
  });

  Future<String?> resendCode() => _runAuthRequest('resend-otp', () async {
    await _api.post(ApiEndpoints.authResendOtp, {
      'email': pendingEmail.value,
      'type': otpType.value,
      if (otpType.value == 'LOGIN' && challengeId.value.isNotEmpty)
        'challengeId': challengeId.value,
    }, showApiErrors: false);
    _log(
      'OTP resend accepted for ${_safeEmail(pendingEmail.value)} (${otpType.value}).',
    );
  });

  Future<String?> requestPasswordReset(String email) =>
      _runAuthRequest('forgot-password', () async {
        pendingEmail.value = email.trim().toLowerCase();
        challengeId.value = '';
        otpType.value = 'PASSWORD_RESET';
        _passwordResetToken = '';
        await _api.post(ApiEndpoints.authForgotPassword, {
          'email': pendingEmail.value,
        }, showApiErrors: false);
        _log(
          'Password reset OTP requested for ${_safeEmail(pendingEmail.value)}.',
        );
      });

  Future<String?> resetPassword(String newPassword) =>
      _runAuthRequest('reset-password', () async {
        if (_passwordResetToken.isEmpty) {
          throw const ApiException(
            'Verify the password reset code before choosing a new password.',
          );
        }
        await _api.post(ApiEndpoints.authResetPassword, {
          'resetToken': _passwordResetToken,
          'newPassword': newPassword,
        }, showApiErrors: false);
        _passwordResetToken = '';
        otpType.value = 'LOGIN';
        _log('Password reset completed for ${_safeEmail(pendingEmail.value)}.');
      });

  Future<String?> signOut() async {
    final currentToken = accessToken.value;
    if (currentToken.isNotEmpty) {
      final error = await _runAuthRequest('logout', () async {
        await _api.post(
          ApiEndpoints.authLogout,
          const {},
          token: currentToken,
          showApiErrors: false,
        );
      });
      await _secureStorage.delete(key: _refreshTokenKey);
      _clearSession();
      return error;
    }
    await _secureStorage.delete(key: _refreshTokenKey);
    _clearSession();
    return null;
  }

  Map _data(dynamic result, String operation) {
    final data = result is Map ? result['data'] : null;
    if (data is! Map) {
      throw ApiException(
        'The server returned an incomplete $operation response.',
      );
    }
    return data;
  }

  Future<String?> _runAuthRequest(
    String operation,
    Future<void> Function() action,
  ) async {
    if (isLoading.value) {
      const message = 'Please wait for the current request to finish.';
      AppSnackbar.showApiError(message);
      return message;
    }
    isLoading.value = true;
    _log('$operation started.');
    try {
      await action();
      _log('$operation completed successfully.');
      return null;
    } catch (error, stackTrace) {
      final message = error.toString().replaceFirst('Exception: ', '');
      _log('$operation failed: $message\n$stackTrace');
      AppSnackbar.showApiError(message);
      return message;
    } finally {
      isLoading.value = false;
    }
  }

  String _safeEmail(String email) {
    final parts = email.split('@');
    return parts.length == 2 && parts.first.isNotEmpty
        ? '${parts.first[0]}***@${parts.last}'
        : '<email hidden>';
  }

  void _applyUser(dynamic user) {
    if (user is Map) {
      userName.value = (user['name'] ?? user['firstName'] ?? '').toString();
      userEmail.value = (user['email'] ?? pendingEmail.value).toString();
    } else {
      userName.value = pendingEmail.value.split('@').first;
      userEmail.value = pendingEmail.value;
    }
  }

  void _log(String message) {
    if (kDebugMode) developer.log(message, name: 'ShobNow.Auth');
  }

  void _clearSession() {
    accessToken.value = '';
    userName.value = '';
    userEmail.value = '';
    pendingEmail.value = '';
    challengeId.value = '';
    otpType.value = 'LOGIN';
    _passwordResetToken = '';
    _log('Local auth session cleared.');
  }

  @override
  void onClose() {
    _api.close();
    super.onClose();
  }
}
