import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/login_request.dart';
import '../models/register_request.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remoteDataSource, this._localDataSource);

  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  @override
  Future<AuthSession> login({required String email, required String password}) async {
    final response = await _remoteDataSource.login(LoginRequest(email: email, password: password));

    await _localDataSource.saveSession(response);

    return response.toEntity();
  }

  @override
  Future<void> register({required String name, required String email, required String password}) {
    return _remoteDataSource.register(
      RegisterRequest(name: name, email: email, password: password),
    );
  }

  @override
  Future<AuthSession?> getCurrentSession() async {
    final session = (await _localDataSource.getSession())?.toEntity();

    if (session == null) {
      return null;
    }

    if (session.isExpired) {
      await _localDataSource.clearSession();
      return null;
    }

    return session;
  }

  @override
  Future<void> logout() => _localDataSource.clearSession();
}
