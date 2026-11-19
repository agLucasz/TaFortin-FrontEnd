import 'package:dio/dio.dart';

import 'api_error_mapper.dart';

/// Wrapper sobre o [Dio] que garante que toda falha HTTP chegue às camadas
/// superiores como uma `AppException`.
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) {
    return _send(() => _dio.get<dynamic>(path, queryParameters: queryParameters));
  }

  Future<dynamic> post(String path, {Object? data}) {
    return _send(() => _dio.post<dynamic>(path, data: data));
  }

  Future<dynamic> put(String path, {Object? data}) {
    return _send(() => _dio.put<dynamic>(path, data: data));
  }

  Future<dynamic> delete(String path) {
    return _send(() => _dio.delete<dynamic>(path));
  }

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      return response.data;
    } on DioException catch (exception) {
      throw ApiErrorMapper.fromDioException(exception);
    }
  }
}
