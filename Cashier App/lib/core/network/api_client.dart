import 'dart:convert';
import 'dart:io';

import 'api_config.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();
  final HttpClient _httpClient = HttpClient();

  String? accessToken;
  String? refreshToken;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
  }) {
    return _send('GET', path, query: query);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Object? body,
    Map<String, String>? query,
    Map<String, String>? headers,
  }) {
    return _send(
      'POST',
      path,
      query: query,
      body: body,
      headers: headers,
    );
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Object? body,
  }) {
    return _send('PUT', path, body: body);
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Object? body,
  }) {
    return _send('DELETE', path, body: body);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    Map<String, String>? headers,
  }) async {
    final baseUri = Uri.parse('${ApiConfig.baseUrl}$path');
    final uri = query == null ? baseUri : baseUri.replace(queryParameters: query);
    final request = await _httpClient.openUrl(method, uri);
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.contentType = ContentType.json;
    if (accessToken != null && accessToken!.isNotEmpty) {
      request.headers
          .set(HttpHeaders.authorizationHeader, 'Bearer $accessToken');
    }
    headers?.forEach(request.headers.set);
    if (body != null) {
      final bytes = utf8.encode(jsonEncode(body));
      request.contentLength = bytes.length;
      request.add(bytes);
    }

    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    Map<String, dynamic> decoded = {};
    Object? decodedBody;
    if (responseBody.isNotEmpty) {
      try {
        decodedBody = jsonDecode(responseBody);
      } on FormatException {
        if (response.statusCode >= 200 && response.statusCode < 300) rethrow;
        decodedBody = responseBody;
      }
      if (decodedBody is Map<String, dynamic>) {
        decoded = decodedBody;
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final fallbackMessage = decodedBody is String
          ? decodedBody.trim()
          : decodedBody is List
              ? decodedBody.join('\n')
              : decoded.isEmpty
                  ? responseBody.trim().isEmpty
                      ? '$method $path returned HTTP ${response.statusCode}'
                      : responseBody.trim()
                  : '';
      throw ApiException.fromResponse(
        response.statusCode,
        decoded,
        fallbackMessage: fallbackMessage,
        details: {
          ...decoded,
          'request': {'method': method, 'path': path},
          if (responseBody.isNotEmpty) 'responseBody': responseBody,
        },
      );
    }

    return decoded;
  }

  void clearSession() {
    accessToken = null;
    refreshToken = null;
  }
}
