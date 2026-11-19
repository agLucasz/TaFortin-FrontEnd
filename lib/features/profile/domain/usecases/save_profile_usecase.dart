import '../entities/profile_draft.dart';
import '../entities/user_profile.dart';
import '../repositories/user_profile_repository.dart';

/// Cria o cadastro na primeira vez ([isNew]) e atualiza nas seguintes.
class SaveProfileUseCase {
  const SaveProfileUseCase(this._repository);

  final UserProfileRepository _repository;

  Future<UserProfile> call(ProfileDraft draft, {required bool isNew}) {
    final trimmed = draft.copyWith(
      address: draft.address.trim(),
      neighborhood: draft.neighborhood.trim(),
      height: draft.height.trim(),
      weight: draft.weight.trim(),
    );

    return isNew ? _repository.createProfile(trimmed) : _repository.updateProfile(trimmed);
  }
}
