import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

/// Cadastra o usuário e já autentica, para que ele não precise
/// digitar as credenciais novamente.
class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthSession> call({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim();

    await _repository.register(name: name.trim(), email: normalizedEmail, password: password);

    return _repository.login(email: normalizedEmail, password: password);
  }
}
