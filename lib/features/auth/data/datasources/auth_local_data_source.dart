import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/auth_response_model.dart';

/// Persiste a sessão no armazenamento seguro do dispositivo
/// (Keychain no iOS, Keystore no Android).
class AuthLocalDataSource {
  const AuthLocalDataSource(this._storage);

  static const _sessionKey = 'auth_session';

  final FlutterSecureStorage _storage;

  Future<void> saveSession(AuthResponseModel session) {
    return _storage.write(key: _sessionKey, value: jsonEncode(session.toJson()));
  }

  Future<AuthResponseModel?> getSession() async {
    final raw = await _storage.read(key: _sessionKey);

    if (raw == null) {
      return null;
    }

    try {
      return AuthResponseModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      // Sessão corrompida ou em formato antigo: descarta.
      await clearSession();
      return null;
    }
  }

  Future<void> clearSession() => _storage.delete(key: _sessionKey);
}
