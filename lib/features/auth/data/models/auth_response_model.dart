import '../../domain/entities/auth_session.dart';

/// Resposta de `POST /api/auth/login` (`AuthResponseDto`).
class AuthResponseModel {
  const AuthResponseModel({
    required this.accessToken,
    required this.expiresAt,
    required this.userId,
    required this.name,
    required this.email,
    required this.plan,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      accessToken: json['accessToken'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      userId: json['userId'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      plan: json['plan'] as String,
    );
  }

  final String accessToken;
  final DateTime expiresAt;
  final int userId;
  final String name;
  final String email;
  final String plan;

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'expiresAt': expiresAt.toUtc().toIso8601String(),
    'userId': userId,
    'name': name,
    'email': email,
    'plan': plan,
  };

  AuthSession toEntity() => AuthSession(
    accessToken: accessToken,
    expiresAt: expiresAt,
    userId: userId,
    name: name,
    email: email,
    plan: plan,
  );
}
