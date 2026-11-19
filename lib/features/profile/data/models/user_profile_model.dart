import '../../../../core/utils/masks.dart';
import '../../domain/entities/user_profile.dart';

/// `UserProfileDto` de `GET /api/usersprofile/me`.
class UserProfileModel {
  const UserProfileModel({
    required this.userProfileId,
    required this.document,
    required this.phoneNumber,
    required this.birthDate,
    required this.height,
    required this.currentWeight,
    required this.address,
    required this.neighborhood,
    required this.zipCode,
    required this.city,
    required this.state,
    this.gender,
    this.activityLevel,
    this.goal,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      userProfileId: json['userProfileId'] as int,
      document: json['document'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      birthDate: parseDate(json['birthDate'] as String),
      height: (json['height'] as num).toInt(),
      currentWeight: (json['currentWeight'] as num).toInt(),
      address: json['address'] as String? ?? '',
      neighborhood: json['neighborhood'] as String? ?? '',
      zipCode: json['zipCode'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      gender: json['gender'] as int?,
      activityLevel: json['activityLevel'] as int?,
      goal: json['goal'] as int?,
    );
  }

  /// A coluna é `date`, mas a API devolve `1995-04-12T00:00:00`. Usa só a
  /// parte da data, para o fuso não mudar o dia.
  static DateTime parseDate(String value) {
    final date = DateTime.parse(value.substring(0, 10));
    return DateTime(date.year, date.month, date.day);
  }

  final int userProfileId;
  final String document;
  final String phoneNumber;
  final DateTime birthDate;
  final int height;
  final int currentWeight;
  final String address;
  final String neighborhood;
  final String zipCode;
  final String city;
  final String state;
  final int? gender;
  final int? activityLevel;
  final int? goal;

  UserProfile toEntity() => UserProfile(
    id: userProfileId,
    // Perfis criados direto pela API podem ter máscara; o app trabalha só
    // com os dígitos.
    document: Masks.digits(document),
    phoneNumber: Masks.digits(phoneNumber),
    birthDate: birthDate,
    height: height,
    weight: currentWeight,
    zipCode: Masks.digits(zipCode),
    address: address,
    neighborhood: neighborhood,
    city: city,
    state: state,
    gender: Gender.fromApi(gender),
    activityLevel: ActivityLevel.fromApi(activityLevel),
    goal: FitnessGoal.fromApi(goal),
  );
}
