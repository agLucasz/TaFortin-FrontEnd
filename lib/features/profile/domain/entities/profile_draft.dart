import 'package:equatable/equatable.dart';

import 'user_profile.dart';

/// Cadastro em edição, do jeito que está nos campos: documento, telefone, CEP
/// e data de nascimento (`ddmmaaaa`) só com dígitos; altura e peso como texto.
class ProfileDraft extends Equatable {
  const ProfileDraft({
    this.document = '',
    this.phoneNumber = '',
    this.birthDate = '',
    this.height = '',
    this.weight = '',
    this.zipCode = '',
    this.address = '',
    this.neighborhood = '',
    this.city = '',
    this.state = '',
    this.gender,
    this.activityLevel,
    this.goal,
  });

  factory ProfileDraft.fromProfile(UserProfile profile) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    final birthDate = profile.birthDate;

    return ProfileDraft(
      document: profile.document,
      phoneNumber: profile.phoneNumber,
      birthDate: '${twoDigits(birthDate.day)}${twoDigits(birthDate.month)}${birthDate.year}',
      height: '${profile.height}',
      weight: '${profile.weight}',
      zipCode: profile.zipCode,
      address: profile.address,
      neighborhood: profile.neighborhood,
      city: profile.city,
      state: profile.state,
      gender: profile.gender,
      activityLevel: profile.activityLevel,
      goal: profile.goal,
    );
  }

  final String document;
  final String phoneNumber;
  final String birthDate;
  final String height;
  final String weight;
  final String zipCode;
  final String address;
  final String neighborhood;

  /// Cidade e estado vêm da consulta do CEP: a API exige que batam com ele.
  final String city;
  final String state;
  final Gender? gender;
  final ActivityLevel? activityLevel;
  final FitnessGoal? goal;

  /// `null` enquanto a data estiver incompleta ou não existir (ex.: 31/02).
  DateTime? get parsedBirthDate {
    if (birthDate.length != 8) {
      return null;
    }

    final day = int.tryParse(birthDate.substring(0, 2));
    final month = int.tryParse(birthDate.substring(2, 4));
    final year = int.tryParse(birthDate.substring(4));
    if (day == null || month == null || year == null) {
      return null;
    }

    final date = DateTime(year, month, day);
    // O `DateTime` "rola" datas inválidas (31/02 vira 03/03).
    final exists = date.year == year && date.month == month && date.day == day;
    return exists ? date : null;
  }

  int? get parsedHeight => int.tryParse(height.trim());

  int? get parsedWeight => int.tryParse(weight.trim());

  bool get hasCityAndState => city.isNotEmpty && state.isNotEmpty;

  ProfileDraft copyWith({
    String? document,
    String? phoneNumber,
    String? birthDate,
    String? height,
    String? weight,
    String? zipCode,
    String? address,
    String? neighborhood,
    String? city,
    String? state,
    Gender? gender,
    ActivityLevel? activityLevel,
    FitnessGoal? goal,
  }) {
    return ProfileDraft(
      document: document ?? this.document,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      birthDate: birthDate ?? this.birthDate,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      zipCode: zipCode ?? this.zipCode,
      address: address ?? this.address,
      neighborhood: neighborhood ?? this.neighborhood,
      city: city ?? this.city,
      state: state ?? this.state,
      gender: gender ?? this.gender,
      activityLevel: activityLevel ?? this.activityLevel,
      goal: goal ?? this.goal,
    );
  }

  @override
  List<Object?> get props => [
    document,
    phoneNumber,
    birthDate,
    height,
    weight,
    zipCode,
    address,
    neighborhood,
    city,
    state,
    gender,
    activityLevel,
    goal,
  ];
}
