import 'package:dio/dio.dart';

typedef AccessTokenProvider = Future<String?> Function();

/// Anexa o JWT da sessão atual no header `Authorization` das requisições e
/// avisa quando a API recusa o token (expirado ou revogado).
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._accessTokenProvider, {required this.onUnauthorized});

  final AccessTokenProvider _accessTokenProvider;
  final void Function() onUnauthorized;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _accessTokenProvider();

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Só derruba a sessão se a requisição foi autenticada: um 401 no login
    // significa apenas credenciais inválidas.
    final wasAuthenticated = err.requestOptions.headers.containsKey('Authorization');

    if (err.response?.statusCode == 401 && wasAuthenticated) {
      onUnauthorized();
    }

    handler.next(err);
  }
}
