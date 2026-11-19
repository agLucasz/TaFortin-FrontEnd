import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/auth_session.dart';
import 'auth_form_state.dart';

/// Base dos formulários de autenticação: controla o ciclo de submissão e
/// traduz as [AppException] em mensagens para a tela.
abstract class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit() : super(const AuthFormState());

  void clearFieldError(String field) {
    if (state.fieldError(field) != null) {
      emit(state.withoutFieldError(field));
    }
  }

  @protected
  Future<void> submitWith(Future<AuthSession> Function() action) async {
    if (state.isSubmitting) {
      return;
    }

    emit(const AuthFormState(status: AuthFormStatus.submitting));

    try {
      final session = await action();
      emit(AuthFormState(status: AuthFormStatus.success, session: session));
    } on ValidationException catch (exception) {
      final fieldErrors = {
        for (final entry in exception.errors.entries)
          entry.key.toLowerCase(): entry.value.join('\n'),
      };

      emit(
        AuthFormState(
          status: AuthFormStatus.failure,
          fieldErrors: fieldErrors,
          errorMessage: fieldErrors.isEmpty ? exception.message : null,
        ),
      );
    } on AppException catch (exception) {
      emit(AuthFormState(status: AuthFormStatus.failure, errorMessage: exception.message));
    } on Object {
      emit(
        const AuthFormState(
          status: AuthFormStatus.failure,
          errorMessage: 'Ocorreu um erro inesperado. Tente novamente.',
        ),
      );
    }
  }
}
