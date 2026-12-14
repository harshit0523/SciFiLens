import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.displayName,
  });

  final String id;
  final String email;
  final String displayName;

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as String,
    email: json['email'] as String,
    displayName: json['displayName'] as String? ?? 'Explorer',
  );
}

class AuthService {
  static const _baseUrlKey = 'scifilens.account_api_base_url';

  AuthService(this._api);

  final ApiClient _api;
  AuthUser? _currentUser;

  AuthUser? get currentUser => _currentUser;
  bool get isConfigured => _api.isConfigured;
  String get configuredBaseUrl => _api.baseUrl;

  Future<void> loadSavedConfiguration() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_baseUrlKey);
    if (saved != null && saved.isNotEmpty) _api.setBaseUrl(saved);
  }

  Future<void> configureBaseUrl(String value) async {
    final uri = Uri.tryParse(value.trim());
    final validScheme =
        uri?.scheme == 'https' || (kDebugMode && uri?.scheme == 'http');
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty || !validScheme) {
      throw const ApiException(
        'Enter a complete HTTPS API URL. HTTP is allowed only in debug builds.',
      );
    }
    if (uri.userInfo.isNotEmpty ||
        uri.query.isNotEmpty ||
        uri.fragment.isNotEmpty) {
      throw const ApiException(
        'Enter only the API server address, without a username, query, or fragment.',
      );
    }
    if (uri.path.isNotEmpty && uri.path != '/') {
      throw const ApiException(
        'Enter the server origin only, such as https://your-api.example, without an API path.',
      );
    }
    final baseUrl = uri
        .replace(path: '/', query: null, fragment: null)
        .toString();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_baseUrlKey, baseUrl);
    _api.setBaseUrl(baseUrl);
  }

  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final result = await _api.post(
      '/v1/auth/register',
      body: {
        'displayName': name.trim(),
        'email': email.trim(),
        'password': password,
      },
    );
    return _acceptSession(result);
  }

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final result = await _api.post(
      '/v1/auth/login',
      body: {'email': email.trim(), 'password': password},
    );
    return _acceptSession(result);
  }

  Future<AuthUser> updateDisplayName(String displayName) async {
    final result = await _api.put(
      '/v1/profile',
      body: {'displayName': displayName.trim()},
    );
    final user = result['user'];
    if (user is! Map<String, dynamic>) {
      throw const ApiException(
        'Account service response is missing profile data.',
      );
    }
    _currentUser = AuthUser.fromJson(user);
    return _currentUser!;
  }

  AuthUser _acceptSession(Map<String, dynamic> result) {
    final token = result['accessToken'] as String?;
    final user = result['user'];
    if (token == null || user is! Map<String, dynamic>) {
      throw const ApiException(
        'Account service response is missing session data.',
      );
    }
    _api.setToken(token);
    _currentUser = AuthUser.fromJson(user);
    return _currentUser!;
  }

  void logout() {
    _api.setToken(null);
    _currentUser = null;
  }
}
