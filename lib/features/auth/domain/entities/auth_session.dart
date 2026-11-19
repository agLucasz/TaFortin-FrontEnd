import 'package:equatable/equatable.dart';

class AuthSession extends Equatable {
  const AuthSession({
    required this.accessToken,
    required this.expiresAt,
    required this.userId,
    required this.name,
    required this.email,
    required this.plan,
  });

  final String accessToken;
  final DateTime expiresAt;
  final int userId;
  final String name;
  final String email;
  final String plan;

  bool get isExpired => !DateTime.now().toUtc().isBefore(expiresAt.toUtc());

  @override
  List<Object?> get props => [accessToken, expiresAt, userId, name, email, plan];
}
