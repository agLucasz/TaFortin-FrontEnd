import '../entities/user_profile.dart';
import '../repositories/user_profile_repository.dart';

class GetMyProfileUseCase {
  const GetMyProfileUseCase(this._repository);

  final UserProfileRepository _repository;

  /// `null` enquanto o usuário não completar o cadastro.
  Future<UserProfile?> call() => _repository.getMyProfile();
}
