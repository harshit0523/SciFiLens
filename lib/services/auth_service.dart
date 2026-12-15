// Handles account registration, email/Google login, profile updates, and saved sessions.
import 'dart:convert'; // JSON and text encoding/decoding for saved data and API messages.

import 'package:flutter/foundation.dart'; // Flutter diagnostics and build-mode information.
import 'package:flutter_secure_storage/flutter_secure_storage.dart'; // Encrypted device storage for the login session token.
import 'package:google_sign_in/google_sign_in.dart'; // Google account sign-in UI and identity-token retrieval.
import 'package:shared_preferences/shared_preferences.dart'; // Small local settings and cached values stored on the device.

import 'api_client.dart'; // HTTP client used to send account requests to the backend.

// Small model containing the signed-in user details shown in the profile.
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

// Coordinates app sign-in with the API and stores the returned session securely.
class AuthService {
  static const _baseUrlKey = 'scifilens.account_api_base_url';
  static const _sessionTokenKey = 'scifilens.session_token';
  static const _sessionUserKey = 'scifilens.session_user';
  static const _secureStorage = FlutterSecureStorage();
  static const _googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );
  static Future<void>? _googleInitialization;

  AuthService(this._api);

  final ApiClient _api;
  AuthUser? _currentUser;

  AuthUser? get currentUser => _currentUser;
  bool get isConfigured => _api.isConfigured;
  bool get isGoogleConfigured => _googleServerClientId.isNotEmpty;
  String get configuredBaseUrl => _api.baseUrl;

  Future<void> loadSavedConfiguration() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_baseUrlKey);
    if (saved != null && saved.isNotEmpty) _api.setBaseUrl(saved);
  }

  /// Restores a still-valid session from encrypted device storage.
  // On app start, load the saved token and restore the user if that token has not expired.
  Future<void> restoreSession() async {
    await loadSavedConfiguration();
    try {
      final token = await _secureStorage.read(key: _sessionTokenKey);
      final userJson = await _secureStorage.read(key: _sessionUserKey);
      if (token == null || userJson == null || !_isTokenValid(token)) {
        await _clearSavedSession();
        return;
      }
      final decoded = jsonDecode(userJson);
      if (decoded is! Map<String, dynamic>) {
        await _clearSavedSession();
        return;
      }
      _api.setToken(token);
      _currentUser = AuthUser.fromJson(decoded);
    } catch (_) {
      // A damaged or unavailable local session should leave guest browsing usable.
      _api.setToken(null);
      _currentUser = null;
    }
  }

  bool _isTokenValid(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return false;
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      final expiresAt = payload is Map<String, dynamic> ? payload['exp'] : null;
      return expiresAt is num &&
          DateTime.now().millisecondsSinceEpoch ~/ 1000 < expiresAt;
    } on Object {
      return false;
    }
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

  // Sends new account details to the backend; the backend validates and creates the account.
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

  // Sends email/password to the backend and receives a signed-in session.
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

  // Google authenticates the person first; the API verifies its identity token and creates a session.
  Future<AuthUser> loginWithGoogle() async {
    if (!isConfigured) {
      throw const ApiException(
        'Connect the SciFiLens account server before using Google sign-in.',
      );
    }
    if (_googleServerClientId.isEmpty) {
      throw const ApiException(
        'Google sign-in is not configured for this build yet. A Google web OAuth client ID is required.',
      );
    }
    _googleInitialization ??= GoogleSignIn.instance.initialize(
      serverClientId: _googleServerClientId,
    );
    await _googleInitialization;
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw const ApiException(
        'Google did not return an identity token. Check the Android OAuth setup and try again.',
      );
    }
    final result = await _api.post(
      '/v1/auth/google',
      body: {'idToken': idToken},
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
    await _saveCurrentSession();
    return _currentUser!;
  }

  // Reads the API response, updates in-memory login state, and saves the session on the phone.
  Future<AuthUser> _acceptSession(Map<String, dynamic> result) async {
    final token = result['accessToken'] as String?;
    final user = result['user'];
    if (token == null || user is! Map<String, dynamic>) {
      throw const ApiException(
        'Account service response is missing session data.',
      );
    }
    _api.setToken(token);
    _currentUser = AuthUser.fromJson(user);
    await _saveCurrentSession();
    return _currentUser!;
  }

  // Secure Storage encrypts the session data so the user can remain signed in between launches.
  Future<void> _saveCurrentSession() async {
    final user = _currentUser;
    final token = _api.token;
    if (user == null || token == null) return;
    await _secureStorage.write(key: _sessionTokenKey, value: token);
    await _secureStorage.write(
      key: _sessionUserKey,
      value: jsonEncode({
        'id': user.id,
        'email': user.email,
        'displayName': user.displayName,
      }),
    );
  }

  Future<void> _clearSavedSession() async {
    await _secureStorage.delete(key: _sessionTokenKey);
    await _secureStorage.delete(key: _sessionUserKey);
  }

  Future<void> logout() async {
    _api.setToken(null);
    _currentUser = null;
    await _clearSavedSession();
  }
}
