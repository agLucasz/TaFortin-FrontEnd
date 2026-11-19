import '../entities/zip_code_address.dart';
import '../repositories/user_profile_repository.dart';

class FindAddressByZipCodeUseCase {
  const FindAddressByZipCodeUseCase(this._repository);

  final UserProfileRepository _repository;

  /// `null` quando o CEP não existe.
  Future<ZipCodeAddress?> call(String zipCode) => _repository.findAddress(zipCode);
}
