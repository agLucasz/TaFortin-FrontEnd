import '../../../../core/network/api_client.dart';
import '../models/auth_response_model.dart';
import '../models/login_request.dart';
import '../models/register_request.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._client);

  final ApiClient _client;

  Future<AuthResponseModel> login(LoginRequest request) async {
    final data = await _client.post('auth/login', data: request.toJson());
    return AuthResponseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> register(RegisterRequest request) async {
    await _client.post('users', data: request.toJson());
  }
}
