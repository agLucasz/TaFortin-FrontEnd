import 'package:dio/dio.dart';

import '../errors/app_exception.dart';

/// Converte as respostas de erro do `ExceptionHandlingMiddleware` da API
/// em [AppException].
abstract final class ApiErrorMapper {
  static AppException fromDioException(DioException exception) {
    final response = exception.response;

    if (response == null) {
      return const NetworkException();
    }

    final data = response.data;
    final title = data is Map ? data['title'] as String? : null;

    return switch (response.statusCode) {
      400 => ValidationException(
        title ?? 'Um ou mais erros de validação ocorreram.',
        errors: _parseErrors(data),
      ),
      401 => UnauthorizedException(title ?? 'Não autorizado.'),
      // As policies de plano (Premium) respondem 403 sem corpo.
      403 => title != null ? ForbiddenException(title) : const ForbiddenException(),
      404 => NotFoundException(title ?? 'Recurso não encontrado.'),
      _ => title != null ? ServerException(title) : const ServerException(),
    };
  }

  static Map<String, List<String>> _parseErrors(Object? data) {
    if (data is! Map || data['errors'] is! Map) {
      return const {};
    }

    final errors = data['errors'] as Map;

    return {
      for (final entry in errors.entries)
        entry.key.toString(): [for (final message in entry.value as List) message.toString()],
    };
  }
}
