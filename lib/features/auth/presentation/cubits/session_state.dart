import 'package:equatable/equatable.dart';

import '../../domain/entities/auth_session.dart';

enum SessionStatus { unknown, authenticated, unauthenticated }

class SessionState extends Equatable {
  const SessionState._(this.status, [this.session]);

  const SessionState.unknown() : this._(SessionStatus.unknown);

  const SessionState.authenticated(AuthSession session)
    : this._(SessionStatus.authenticated, session);

  const SessionState.unauthenticated() : this._(SessionStatus.unauthenticated);

  final SessionStatus status;
  final AuthSession? session;

  @override
  List<Object?> get props => [status, session];
}
