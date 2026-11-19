import 'package:equatable/equatable.dart';

import '../../domain/entities/auth_session.dart';

enum AuthFormStatus { initial, submitting, success, failure }

class AuthFormState extends Equatable {
  const AuthFormState({
    this.status = AuthFormStatus.initial,
    this.session,
    this.errorMessage,
    this.fieldErrors = const {},
  });

  final AuthFormStatus status;
  final AuthSession? session;

  /// Erro geral do formulário (credenciais inválidas, sem conexão etc.).
  final String? errorMessage;

  /// Erros de validação da API por campo, com chave em minúsculas.
  final Map<String, String> fieldErrors;

  bool get isSubmitting => status == AuthFormStatus.submitting;

  String? fieldError(String field) => fieldErrors[field.toLowerCase()];

  AuthFormState withoutFieldError(String field) {
    return AuthFormState(
      status: status,
      session: session,
      errorMessage: errorMessage,
      fieldErrors: Map.of(fieldErrors)..remove(field.toLowerCase()),
    );
  }

  @override
  List<Object?> get props => [status, session, errorMessage, fieldErrors];
}
