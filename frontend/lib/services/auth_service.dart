import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class RegistrationException implements Exception {
  const RegistrationException(this.message);

  final String message;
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
    final uri = Uri.parse(_apiBaseUrl).resolve('/api/auth/register');
    final http.Response response;

    try {
      response = await http
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name,
              'email': email,
              'phone': phone,
              'address': address,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 15));
    } on http.ClientException {
      throw const RegistrationException(
        'Could not connect to RESOLVEA. Check that the service is running.',
      );
    } on TimeoutException {
      throw const RegistrationException(
        'The registration service took too long to respond. Try again.',
      );
    }

    if (response.statusCode == 201) {
      return;
    }
    if (response.statusCode == 409) {
      throw const RegistrationException(
        'An account with this email already exists.',
      );
    }
    if (response.statusCode == 422) {
      throw const RegistrationException(
        'Please review your details and try again.',
      );
    }
    if (response.statusCode >= 500) {
      throw const RegistrationException(
        'The registration service is temporarily unavailable.',
      );
    }

    throw RegistrationException(
      'Registration failed with status ${response.statusCode}.',
    );
  }
}
