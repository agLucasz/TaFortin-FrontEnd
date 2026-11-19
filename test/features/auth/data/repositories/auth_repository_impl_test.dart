import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:tafortin/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:tafortin/features/auth/data/models/auth_response_model.dart';
import 'package:tafortin/features/auth/data/models/login_request.dart';
import 'package:tafortin/features/auth/data/repositories/auth_repository_impl.dart';

class _MockRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class _MockLocalDataSource extends Mock implements AuthLocalDataSource {}

AuthResponseModel _response({required DateTime expiresAt}) => AuthResponseModel(
  accessToken: 'token',
  expiresAt: expiresAt,
  userId: 1,
  name: 'Lucas',
  email: 'lucas@email.com',
  plan: 'Free',
);

void main() {
  late _MockRemoteDataSource remote;
  late _MockLocalDataSource local;
  late AuthRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(const LoginRequest(email: '', password: ''));
    registerFallbackValue(_response(expiresAt: DateTime.now()));
  });

  setUp(() {
    remote = _MockRemoteDataSource();
    local = _MockLocalDataSource();
    repository = AuthRepositoryImpl(remote, local);
  });

  test('login salva a sessão retornada pela API', () async {
    final response = _response(expiresAt: DateTime.now().add(const Duration(hours: 1)));
    when(() => remote.login(any())).thenAnswer((_) async => response);
    when(() => local.saveSession(any())).thenAnswer((_) async {});

    final session = await repository.login(email: 'lucas@email.com', password: 'Senha@123');

    expect(session, response.toEntity());
    verify(() => local.saveSession(response)).called(1);
  });

  test('getCurrentSession retorna a sessão válida', () async {
    final response = _response(expiresAt: DateTime.now().add(const Duration(hours: 1)));
    when(() => local.getSession()).thenAnswer((_) async => response);

    expect(await repository.getCurrentSession(), response.toEntity());
  });

  test('getCurrentSession descarta sessão expirada', () async {
    when(() => local.getSession()).thenAnswer(
      (_) async => _response(expiresAt: DateTime.now().subtract(const Duration(minutes: 1))),
    );
    when(() => local.clearSession()).thenAnswer((_) async {});

    expect(await repository.getCurrentSession(), isNull);
    verify(() => local.clearSession()).called(1);
  });
}
