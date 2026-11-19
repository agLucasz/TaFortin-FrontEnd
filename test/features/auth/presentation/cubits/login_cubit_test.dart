import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/features/auth/domain/entities/auth_session.dart';
import 'package:tafortin/features/auth/domain/usecases/login_usecase.dart';
import 'package:tafortin/features/auth/presentation/cubits/auth_form_state.dart';
import 'package:tafortin/features/auth/presentation/cubits/login_cubit.dart';

class _MockLoginUseCase extends Mock implements LoginUseCase {}

final _session = AuthSession(
  accessToken: 'token',
  expiresAt: DateTime.utc(2030),
  userId: 1,
  name: 'Lucas',
  email: 'lucas@email.com',
  plan: 'Free',
);

void main() {
  late _MockLoginUseCase login;

  setUp(() => login = _MockLoginUseCase());

  void stubLogin(Future<AuthSession> Function() answer) {
    when(
      () => login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) => answer());
  }

  blocTest<LoginCubit, AuthFormState>(
    'emite sucesso com a sessão quando o login funciona',
    build: () {
      stubLogin(() async => _session);
      return LoginCubit(login);
    },
    act: (cubit) => cubit.submit(email: 'lucas@email.com', password: 'Senha@123'),
    expect: () => [
      const AuthFormState(status: AuthFormStatus.submitting),
      AuthFormState(status: AuthFormStatus.success, session: _session),
    ],
  );

  blocTest<LoginCubit, AuthFormState>(
    'emite a mensagem da API quando as credenciais são inválidas',
    build: () {
      stubLogin(() => throw const UnauthorizedException('Email ou senha inválidos.'));
      return LoginCubit(login);
    },
    act: (cubit) => cubit.submit(email: 'lucas@email.com', password: 'errada'),
    expect: () => [
      const AuthFormState(status: AuthFormStatus.submitting),
      const AuthFormState(
        status: AuthFormStatus.failure,
        errorMessage: 'Email ou senha inválidos.',
      ),
    ],
  );

  void stubValidationError() {
    stubLogin(
      () => throw const ValidationException(
        'Um ou mais erros de validação ocorreram.',
        errors: {
          'Email': ['Email inválido.'],
        },
      ),
    );
  }

  blocTest<LoginCubit, AuthFormState>(
    'mapeia erros de validação da API para os campos',
    build: () {
      stubValidationError();
      return LoginCubit(login);
    },
    act: (cubit) => cubit.submit(email: 'x', password: 'y'),
    verify: (cubit) {
      expect(cubit.state.status, AuthFormStatus.failure);
      expect(cubit.state.fieldError('email'), 'Email inválido.');
      expect(cubit.state.errorMessage, isNull);
    },
  );

  blocTest<LoginCubit, AuthFormState>(
    'limpa o erro do campo quando o usuário edita',
    build: () {
      stubValidationError();
      return LoginCubit(login);
    },
    act: (cubit) async {
      await cubit.submit(email: 'x', password: 'y');
      cubit.clearFieldError('email');
    },
    verify: (cubit) => expect(cubit.state.fieldError('email'), isNull),
  );
}
