import 'dart:async';

import 'package:flutter/foundation.dart';

import 'auth_service.dart';

class AuthController extends ChangeNotifier {
  AuthController({AuthService service = const AuthService()})
      : _service = service;

  final AuthService _service;
  AuthSession? _session;
  Timer? _sessionTimer;

  bool get isAuthenticated =>
      _session != null && _session!.expiresAt.isAfter(DateTime.now());
  AuthUser? get user => _session?.user;

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final session = await _service.login(email: email, password: password);
    if (!session.expiresAt.isAfter(DateTime.now())) {
      throw const AuthServiceException(
        'The authentication session has already expired. Sign in again.',
      );
    }
    _sessionTimer?.cancel();
    _session = session;
    _sessionTimer = Timer(
      session.expiresAt.difference(DateTime.now()),
      () {
        _session = null;
        notifyListeners();
      },
    );
    notifyListeners();
  }

  Future<void> logout() async {
    final session = _session;
    if (session == null) {
      return;
    }
    try {
      await _service.logout(session.accessToken);
    } finally {
      _sessionTimer?.cancel();
      _sessionTimer = null;
      _session = null;
      notifyListeners();
    }
  }

  Future<void> requestPasswordReset(String email) {
    return _service.requestPasswordReset(email);
  }

  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    await _service.resetPassword(token: token, password: password);
    _sessionTimer?.cancel();
    _sessionTimer = null;
    _session = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    super.dispose();
  }
}
