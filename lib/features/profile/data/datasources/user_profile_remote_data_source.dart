import '../../../../core/network/api_client.dart';
import '../models/save_user_profile_request.dart';
import '../models/user_profile_model.dart';
import '../models/zip_code_address_model.dart';

class UserProfileRemoteDataSource {
  const UserProfileRemoteDataSource(this._client);

  static const _myProfilePath = 'usersprofile/me';

  final ApiClient _client;

  /// Lança `NotFoundException` enquanto o cadastro não existir.
  Future<UserProfileModel> getMyProfile() async {
    final data = await _client.get(_myProfilePath);
    return UserProfileModel.fromJson(data as Map<String, dynamic>);
  }

  Future<UserProfileModel> createProfile(SaveUserProfileRequest request) async {
    final data = await _client.post(_myProfilePath, data: request.toJson());
    return UserProfileModel.fromJson(data as Map<String, dynamic>);
  }

  Future<UserProfileModel> updateProfile(SaveUserProfileRequest request) async {
    final data = await _client.put(_myProfilePath, data: request.toJson());
    return UserProfileModel.fromJson(data as Map<String, dynamic>);
  }

  /// Lança `NotFoundException` quando o CEP não existe.
  Future<ZipCodeAddressModel> findAddress(String zipCode) async {
    final data = await _client.get('addresses/$zipCode');
    return ZipCodeAddressModel.fromJson(data as Map<String, dynamic>);
  }
}
