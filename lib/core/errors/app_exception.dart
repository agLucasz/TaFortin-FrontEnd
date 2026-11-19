/// Espelha as exceções de `TaFortin.Application.Common.Exceptions`,
/// traduzidas a partir das respostas HTTP da API.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

final class ValidationException extends AppException {
  const ValidationException(super.message, {this.errors = const {}});

  /// Erros por campo, com as chaves no formato da API (ex.: `Email`).
  final Map<String, List<String>> errors;
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException(super.message);
}

final class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

final class ServerException extends AppException {
  const ServerException([super.message = 'Ocorreu um erro interno no servidor.']);
}

final class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Não foi possível conectar ao servidor. Verifique sua conexão.',
  ]);
}
