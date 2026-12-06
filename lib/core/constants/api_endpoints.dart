import 'dart:io';

/// Central API origin and route paths used by the mobile app.
class ApiEndpoints {
  ApiEndpoints._();

  static const String apiVersionPath = '/api/v1';
  static const String _configuredOrigin = String.fromEnvironment('API_ORIGIN');
  static const String _physicalAndroidOrigin = 'http://192.168.0.100:4101';

  /// Set with `--dart-define=API_ORIGIN=http://<host>:4101` for a physical phone.
  static String get origin {
    if (_configuredOrigin.isNotEmpty) return _configuredOrigin;
    return Platform.isAndroid
        ? _physicalAndroidOrigin
        : 'http://localhost:4101';
  }

  static String get baseUrl => '$origin$apiVersionPath';

  // Authentication
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String authVerifyOtp = '/auth/verify-otp';
  static const String authResendOtp = '/auth/resend-otp';
  static const String authRefreshToken = '/auth/refresh-token';
  static const String authLogout = '/auth/logout';
  static const String authForgotPassword = '/auth/forgot-password';
  static const String authResetPassword = '/auth/reset-password';

  // Storefront
  static const String bestSellingProducts =
      '/products?limit=40&sort=best-selling';
  static const String categories = '/categories';
  static const String brands = '/brands';
  static const String primaryBanners =
      '/banners?page=1&limit=10&type=PRIMARY&sortDirection=ASC';

  // Orders
  static const String orders = '/orders';
  static const String createOrder = '/orders';

  // Assistant
  static const String assistantChat = '/assistant/chat';
}
