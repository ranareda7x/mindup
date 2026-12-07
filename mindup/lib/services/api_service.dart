import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/app_constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

/// Thin JSON-over-HTTP client. Knows nothing about specific endpoints.
class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Uri _uri(String path) {
    if (AppConfig.baseUrl.isEmpty) {
      throw const ApiException(
          'The API base URL is not configured (MINDUP_BASE_URL).');
    }
    if (path.isEmpty) {
      throw const ApiException(
          'This API endpoint is not configured yet (see MINDUP_EP_* settings).');
    }
    final base = AppConfig.baseUrl.endsWith('/')
        ? AppConfig.baseUrl.substring(0, AppConfig.baseUrl.length - 1)
        : AppConfig.baseUrl;
    final p = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$base$p');
  }

  Future<dynamic> postJson(String path, Map<String, dynamic> body) async {
    final uri = _uri(path);
    http.Response res;
    try {
      res = await _client
          .post(
            uri,
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(AppConfig.requestTimeout);
    } on TimeoutException {
      throw const ApiException(
          'The request timed out. Please check your connection and try again.');
    } on http.ClientException catch (e) {
      throw ApiException('Network error: ${e.message}');
    } catch (_) {
      throw const ApiException(
          'Could not reach the server. Please check your connection.');
    }

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw ApiException('The server returned an error (${res.statusCode}).',
          res.statusCode);
    }
    if (res.body.trim().isEmpty) {
      throw const ApiException('The server returned an empty response.');
    }
    try {
      return jsonDecode(utf8.decode(res.bodyBytes));
    } on FormatException {
      throw const ApiException('The server returned an invalid response.');
    }
  }
}
