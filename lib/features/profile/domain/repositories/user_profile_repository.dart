import '../entities/profile_draft.dart';
import '../entities/user_profile.dart';
import '../entities/zip_code_address.dart';

abstract interface class UserProfileRepository {
  /// Avisa quando o cadastro é criado ou alterado, para a aba Perfil se
  /// atualizar.
  Stream<void> get changes;

  /// Cadastro do usuário logado; `null` enquanto ele não completar.
  Future<UserProfile?> getMyProfile();

  Future<UserProfile> createProfile(ProfileDraft draft);

  Future<UserProfile> updateProfile(ProfileDraft draft);

  /// `null` quando o CEP não existe.
  Future<ZipCodeAddress?> findAddress(String zipCode);
}
