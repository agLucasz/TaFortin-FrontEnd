import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/core/network/api_error_mapper.dart';

DioException _responseError(int statusCode, Object? data) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: statusCode, data: data),
  );
}

void main() {
  group('ApiErrorMapper', () {
    test('400 vira ValidationException com os erros por campo', () {
      final exception = ApiErrorMapper.fromDioException(
        _responseError(400, {
          'title': 'Um ou mais erros de validação ocorreram.',
          'status': 400,
          'errors': {
            'Email': ['Já existe um usuário cadastrado com este email.'],
          },
        }),
      );

      expect(exception, isA<ValidationException>());
      expect((exception as ValidationException).errors, {
        'Email': ['Já existe um usuário cadastrado com este email.'],
      });
    });

    test('403 sem corpo (policy de plano) vira ForbiddenException', () {
      final exception = ApiErrorMapper.fromDioException(_responseError(403, ''));

      expect(exception, isA<ForbiddenException>());
      expect(exception.message, 'Este recurso não está disponível no seu plano.');
    });

    test('401 vira UnauthorizedException com o título da API', () {
      final exception = ApiErrorMapper.fromDioException(
        _responseError(401, {'title': 'Email ou senha inválidos.', 'status': 401}),
      );

      expect(exception, isA<UnauthorizedException>());
      expect(exception.message, 'Email ou senha inválidos.');
    });

    test('500 vira ServerException', () {
      final exception = ApiErrorMapper.fromDioException(_responseError(500, null));

      expect(exception, isA<ServerException>());
    });

    test('falha sem resposta vira NetworkException', () {
      final exception = ApiErrorMapper.fromDioException(
        DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionError,
        ),
      );

      expect(exception, isA<NetworkException>());
    });
  });
}
