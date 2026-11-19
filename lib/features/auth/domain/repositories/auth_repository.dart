import '../entities/auth_session.dart';

abstract interface class AuthRepository {
  Future<AuthSession> login({required String email, required String password});

  Future<void> register({required String name, required String email, required String password});

  /// Retorna a sessão salva no dispositivo, ou `null` se não houver
  /// sessão ou se ela já expirou.
  Future<AuthSession?> getCurrentSession();

  Future<void> logout();
}
