import 'dart:convert';
import 'dart:io';

class ApiClient {
  ApiClient() : _httpClient = HttpClient()..connectionTimeout = const Duration(seconds: 5);

  final HttpClient _httpClient;

  String get origin {
    const configuredOrigin = String.fromEnvironment('API_ORIGIN');
    if (configuredOrigin.isNotEmpty) return configuredOrigin;
    return Platform.isAndroid ? 'http://10.0.2.2:4101' : 'http://localhost:4101';
  }
  String get apiBase => '$origin/api/v1';

  Future<dynamic> get(String path, {String? token}) async {
    final request = await _httpClient.getUrl(Uri.parse('$apiBase$path'));
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (token != null && token.isNotEmpty) request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    final response = await request.close().timeout(const Duration(seconds: 8));
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException('Request failed (${response.statusCode})', uri: Uri.parse('$apiBase$path'));
    }
    return jsonDecode(body);
  }

  Future<dynamic> post(String path, Map<String, dynamic> payload, {String? token}) async {
    final request = await _httpClient.postUrl(Uri.parse('$apiBase$path'));
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.contentType = ContentType.json;
    if (token != null && token.isNotEmpty) request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    request.write(jsonEncode(payload));
    final response = await request.close().timeout(const Duration(seconds: 12));
    final body = await response.transform(utf8.decoder).join();
    final result = body.isEmpty ? <String, dynamic>{} : jsonDecode(body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = result is Map ? result['message'] : null;
      throw HttpException(message?.toString() ?? 'Request failed (${response.statusCode})', uri: Uri.parse('$apiBase$path'));
    }
    return result;
  }

  String? resolveImage(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '$origin/${path.startsWith('/') ? path.substring(1) : path}';
  }

  void close() => _httpClient.close(force: true);
}
