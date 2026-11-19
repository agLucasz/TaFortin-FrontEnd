import '../../domain/entities/profile_draft.dart';

/// Corpo de `POST /api/usersprofile/me` e `PUT /api/usersprofile/me`
/// (`CreateUserProfileCommand` / `UpdateUserProfileCommand`). O usuário vem
/// do token. O rascunho já deve ter passado pela validação.
class SaveUserProfileRequest {
  const SaveUserProfileRequest(this.draft);

  final ProfileDraft draft;

  Map<String, dynamic> toJson() {
    final birthDate = draft.parsedBirthDate!;
    String twoDigits(int value) => value.toString().padLeft(2, '0');

    return {
      'document': draft.document,
      'phoneNumber': draft.phoneNumber,
      'birthDate': '${birthDate.year}-${twoDigits(birthDate.month)}-${twoDigits(birthDate.day)}',
      'height': draft.parsedHeight,
      'currentWeight': draft.parsedWeight,
      'address': draft.address.trim(),
      'neighborhood': draft.neighborhood.trim(),
      'zipCode': draft.zipCode,
      'city': draft.city,
      'state': draft.state,
      // A API serializa enums como número.
      'gender': draft.gender?.apiValue,
      'activityLevel': draft.activityLevel?.apiValue,
      'goal': draft.goal?.apiValue,
    };
  }
}
