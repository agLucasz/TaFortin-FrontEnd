import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/auth_session.dart';
import '../../domain/usecases/get_current_session_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import 'session_state.dart';

/// Estado global de autenticação do app. O router observa este cubit
/// para decidir quais rotas o usuário pode acessar.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._getCurrentSession, this._logout) : super(const SessionState.unknown());

  final GetCurrentSessionUseCase _getCurrentSession;
  final LogoutUseCase _logout;

  Future<void> restore() async {
    try {
      final session = await _getCurrentSession();
      emit(
        session == null
            ? const SessionState.unauthenticated()
            : SessionState.authenticated(session),
      );
    } on Object {
      emit(const SessionState.unauthenticated());
    }
  }

  void authenticated(AuthSession session) => emit(SessionState.authenticated(session));

  Future<void> logout() async {
    await _logout();
    emit(const SessionState.unauthenticated());
  }
}
