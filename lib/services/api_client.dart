// Sends JSON requests to the account API and attaches the signed-in bearer token.
import 'dart:async'; // Dart asynchronous tools such as Future, Timer, and unawaited work.
import 'dart:convert'; // JSON and text encoding/decoding for saved data and API messages.

import 'package:http/http.dart' as http; // HTTP networking for requests to public content feeds.

// Custom error type gives the UI a readable message when an API request fails.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

// Reusable HTTP layer: builds URLs, attaches JSON/token headers, and handles responses.
class ApiClient {
  ApiClient({http.Client? client})
    : _client = client ?? http.Client(),
      _buildBaseUrl = const String.fromEnvironment('API_BASE_URL');

  final http.Client _client;
  final String _buildBaseUrl;
  String? _runtimeBaseUrl;
  String? _token;

  String get _baseUrl => (_runtimeBaseUrl ?? _buildBaseUrl).trim();
  String get baseUrl => _baseUrl;
  bool get isConfigured => _baseUrl.isNotEmpty;

  void setToken(String? token) => _token = token;
  String? get token => _token;
  void setBaseUrl(String? value) => _runtimeBaseUrl = value;

  Future<Map<String, dynamic>> get(String path) => _send('GET', path);

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) => _send('POST', path, body: body);

  Future<Map<String, dynamic>> put(String path, {Map<String, dynamic>? body}) =>
      _send('PUT', path, body: body);

  Future<Map<String, dynamic>> delete(String path) => _send('DELETE', path);

  // One shared request method keeps GET/POST/PUT/DELETE error handling consistent.
  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    if (!isConfigured) {
      throw const ApiException(
        'Email sign-in is not connected yet. SciFiLens needs its account service to be deployed and configured first.',
      );
    }

    final uri = Uri.parse(_baseUrl).resolve(path);
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (_token != null) headers['Authorization'] = 'Bearer $_token';

    late final http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
          break;
        case 'POST':
          response = await _client
              .post(
                uri,
                headers: headers,
                body: body == null ? null : jsonEncode(body),
              )
              .timeout(const Duration(seconds: 15));
          break;
        case 'PUT':
          response = await _client
              .put(
                uri,
                headers: headers,
                body: body == null ? null : jsonEncode(body),
              )
              .timeout(const Duration(seconds: 15));
          break;
        case 'DELETE':
          response = await _client
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
          break;
        default:
          throw StateError('Unsupported HTTP method: $method');
      }
    } on http.ClientException catch (error) {
      throw ApiException('Could not reach account service: ${error.message}');
    } on TimeoutException {
      throw const ApiException(
        'The account service took too long to respond. Check the server URL and try again.',
      );
    }

    Map<String, dynamic> decoded;
    try {
      final value = jsonDecode(response.body);
      decoded = value is Map<String, dynamic> ? value : <String, dynamic>{};
    } on FormatException {
      throw ApiException(
        'Account service returned a non-JSON response (HTTP ${response.statusCode}). Check that this URL is your SciFiLens API.',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = decoded['message'] ?? decoded['detail'];
      final message = switch (detail) {
        String text => text,
        List<dynamic> values => jsonEncode(values),
        Map<dynamic, dynamic> values => jsonEncode(values),
        _ => 'Account service request failed (${response.statusCode}).',
      };
      throw ApiException(message, statusCode: response.statusCode);
    }
    return decoded;
  }
}
