import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shob_now_app/core/common/widgets/app_snackbar.dart';
import 'package:shob_now_app/core/constants/api_endpoints.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient()
    : _httpClient = HttpClient()
        ..connectionTimeout = const Duration(seconds: 8);

  final HttpClient _httpClient;

  String get apiBase => ApiEndpoints.baseUrl;

  Future<dynamic> get(
    String path, {
    String? token,
    bool showApiErrors = true,
  }) => _send('GET', path, token: token, showApiErrors: showApiErrors);

  Future<dynamic> post(
    String path,
    Map<String, dynamic> payload, {
    String? token,
    bool showApiErrors = true,
  }) => _send(
    'POST',
    path,
    payload: payload,
    token: token,
    showApiErrors: showApiErrors,
  );

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? payload,
    String? token,
    required bool showApiErrors,
  }) async {
    final uri = Uri.parse('$apiBase$path');
    final requestId = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final stopwatch = Stopwatch()..start();
    _log('[$requestId] -> $method $uri${_payloadSummary(payload)}');

    try {
      final HttpClientRequest request = method == 'GET'
          ? await _httpClient.getUrl(uri)
          : await _httpClient.postUrl(uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set('X-Client-Request-Id', requestId);
      if (payload != null) {
        request.headers.contentType = ContentType.json;
        request.write(jsonEncode(payload));
      }
      if (token != null && token.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }

      final response = await request.close().timeout(
        const Duration(seconds: 20),
      );
      final body = await response.transform(utf8.decoder).join();
      dynamic result;
      if (body.isEmpty) {
        result = <String, dynamic>{};
      } else {
        try {
          result = jsonDecode(body);
        } on FormatException {
          _log(
            '[$requestId] <- ${response.statusCode} invalid JSON (${body.length} chars)',
          );
          const error = ApiException(
            'The server returned an unreadable response. Please try again.',
          );
          if (showApiErrors) AppSnackbar.showApiError(error.message);
          throw ApiException(error.message, statusCode: response.statusCode);
        }
      }

      final refreshCookies = response.cookies.where(
        (cookie) => cookie.name == 'sn_refresh',
      );
      if (refreshCookies.isNotEmpty && result is Map && result['data'] is Map) {
        final refreshCookie = refreshCookies.first;
        result['data'] = Map<String, dynamic>.from(result['data'] as Map)
          ..['_refreshToken'] = refreshCookie.value;
      }

      final elapsed = stopwatch.elapsedMilliseconds;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final error = _errorFrom(result, response.statusCode);
        if (showApiErrors) AppSnackbar.showApiError(error.message);
        _log(
          '[$requestId] <- ${response.statusCode} ${elapsed}ms error=${error.code ?? 'HTTP_ERROR'} message="${error.message}"',
        );
        throw error;
      }

      _log(
        '[$requestId] <- ${response.statusCode} ${elapsed}ms ${_responseSummary(result)}',
      );
      return result;
    } on ApiException {
      rethrow;
    } on SocketException catch (error) {
      _log(
        '[$requestId] !! network error after ${stopwatch.elapsedMilliseconds}ms: ${error.message}',
      );
      const apiError = ApiException(
        'Could not reach ShobNow. Check the server address and your connection.',
      );
      if (showApiErrors) AppSnackbar.showApiError(apiError.message);
      throw apiError;
    } on TimeoutException {
      _log(
        '[$requestId] !! request timed out after ${stopwatch.elapsedMilliseconds}ms',
      );
      const apiError = ApiException('The request timed out. Please try again.');
      if (showApiErrors) AppSnackbar.showApiError(apiError.message);
      throw apiError;
    } on HttpException catch (error) {
      _log('[$requestId] !! HTTP transport error: ${error.message}');
      const apiError = ApiException(
        'Could not complete the request. Please try again.',
      );
      if (showApiErrors) AppSnackbar.showApiError(apiError.message);
      throw apiError;
    } catch (error, stackTrace) {
      _log('[$requestId] !! unexpected error: $error\n$stackTrace');
      if (showApiErrors) AppSnackbar.showApiError(error.toString());
      rethrow;
    }
  }

  ApiException _errorFrom(dynamic result, int statusCode) {
    if (result is Map) {
      final rawMessage = result['message'];
      final message = rawMessage is List
          ? rawMessage.map((item) => item.toString()).join('\n')
          : rawMessage?.toString();
      return ApiException(
        message?.isNotEmpty == true
            ? message!
            : 'Request failed ($statusCode).',
        statusCode: statusCode,
        code: result['code']?.toString() ?? result['error']?.toString(),
      );
    }
    return ApiException(
      'Request failed ($statusCode).',
      statusCode: statusCode,
    );
  }

  String _payloadSummary(Map<String, dynamic>? payload) {
    if (payload == null) return '';
    final fields = payload.keys
        .map((key) {
          final value = payload[key];
          if (const {
            'password',
            'confirmPassword',
            'newPassword',
            'resetToken',
            'code',
            'challengeId',
            'refreshToken',
          }.contains(key)) {
            return '$key=<redacted>';
          }
          if (key == 'email' && value is String)
            return '$key=${_maskEmail(value)}';
          if (key.toLowerCase().contains('phone') && value is String)
            return '$key=${_maskPhone(value)}';
          return '$key=$value';
        })
        .join(', ');
    return ' payload={$fields}';
  }

  String _responseSummary(dynamic result) {
    if (result is! Map) return 'response=${result.runtimeType}';
    final data = result['data'];
    final dataFields = data is Map
        ? data.keys.join(',')
        : data == null
        ? 'null'
        : data.runtimeType.toString();
    return 'success=${result['success']} message="${result['message'] ?? ''}" dataFields=[$dataFields]';
  }

  String _maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2 || parts.first.isEmpty) return '<redacted>';
    final local = parts.first;
    return '${local.substring(0, 1)}***@${parts.last}';
  }

  String _maskPhone(String phone) => phone.length < 4
      ? '<redacted>'
      : '${List.filled(phone.length - 3, '*').join()}${phone.substring(phone.length - 3)}';

  void _log(String message) {
    if (kDebugMode) developer.log(message, name: 'ShobNow.Api');
  }

  String? resolveImage(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '${ApiEndpoints.origin}/${path.startsWith('/') ? path.substring(1) : path}';
  }

  void close() => _httpClient.close(force: true);
}
