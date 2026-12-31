import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthServiceException implements Exception {
  const AuthServiceException(this.message);

  final String message;
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
  });

  final int id;
  final String name;
  final String email;
}

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.expiresAt,
    required this.user,
  });

  final String accessToken;
  final DateTime expiresAt;
  final AuthUser user;
}

class AuthService {
  const AuthService();

  static const _apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String address,
    required String password,
  }) async {
    final response = await _post('/api/auth/register', {
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'password': password,
    });
    _requireStatus(response, 201);
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _post('/api/auth/login', {
      'email': email,
      'password': password,
    });
    _requireStatus(response, 200);

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const AuthServiceException(
          'The authentication service returned an invalid response.',
        );
      }
      final rawUser = decoded['user'];
      final accessToken = decoded['access_token'];
      final expiresAt = decoded['expires_at'];
      if (rawUser is! Map<String, dynamic> ||
          accessToken is! String ||
          expiresAt is! String ||
          rawUser['id'] is! int ||
          rawUser['name'] is! String ||
          rawUser['email'] is! String) {
        throw const AuthServiceException(
          'The authentication service returned an invalid response.',
        );
      }
      return AuthSession(
        accessToken: accessToken,
        expiresAt: DateTime.parse(expiresAt),
        user: AuthUser(
          id: rawUser['id'] as int,
          name: rawUser['name'] as String,
          email: rawUser['email'] as String,
        ),
      );
    } on FormatException {
      throw const AuthServiceException(
        'The authentication service returned an invalid response.',
      );
    }
  }

  Future<void> logout(String accessToken) async {
    final response = await _post(
      '/api/auth/logout',
      const {},
      accessToken: accessToken,
    );
    _requireStatus(response, 204);
  }

  Future<void> requestPasswordReset(String email) async {
    final response = await _post('/api/auth/forgot-password', {
      'email': email,
    });
    _requireStatus(response, 202);
  }

  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    final response = await _post('/api/auth/reset-password', {
      'token': token,
      'password': password,
    });
    _requireStatus(response, 204);
  }

  Future<http.Response> _post(
    String path,
    Object body, {
    String? accessToken,
  }) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (accessToken != null) {
      headers['Authorization'] = 'Bearer $accessToken';
    }

    try {
      return await http
          .post(
            Uri.parse(_apiBaseUrl).resolve(path),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
    } on http.ClientException {
      throw const AuthServiceException(
        'Could not connect to RESOLVEA. Check that the service is running.',
      );
    } on TimeoutException {
      throw const AuthServiceException(
        'The authentication service took too long to respond. Try again.',
      );
    } on FormatException {
      throw const AuthServiceException(
        'The configured API address is invalid.',
      );
    }
  }

  void _requireStatus(http.Response response, int expectedStatus) {
    if (response.statusCode == expectedStatus) {
      return;
    }
    if (response.statusCode == 401) {
      if (expectedStatus != 200) {
        throw const AuthServiceException(
          'This session is no longer active. Sign in again.',
        );
      }
      throw const AuthServiceException('Email or password is incorrect.');
    }
    if (response.statusCode == 400) {
      throw const AuthServiceException(
        'The reset link is invalid or has expired. Request a new one.',
      );
    }
    if (response.statusCode == 409) {
      throw const AuthServiceException(
        'An account with this email already exists.',
      );
    }
    if (response.statusCode == 503) {
      throw const AuthServiceException(
        'Password recovery is not configured. '
        'Contact the service administrator.',
      );
    }
    if (response.statusCode == 422) {
      throw const AuthServiceException(
        'Please review your details and try again.',
      );
    }
    if (response.statusCode >= 500) {
      throw const AuthServiceException(
        'The authentication service is temporarily unavailable.',
      );
    }

    throw AuthServiceException(
      'The request failed with status ${response.statusCode}.',
    );
  }
}
