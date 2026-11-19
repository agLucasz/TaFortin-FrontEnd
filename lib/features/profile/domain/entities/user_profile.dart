import 'package:equatable/equatable.dart';

/// Espelha `TaFortin.Domain.Enums.Gender` (a API serializa enums como número).
enum Gender {
  male(1, 'Masculino'),
  female(2, 'Feminino'),
  other(3, 'Outro');

  const Gender(this.apiValue, this.label);

  final int apiValue;
  final String label;

  static Gender? fromApi(int? value) => values.where((item) => item.apiValue == value).firstOrNull;
}

/// Espelha `TaFortin.Domain.Enums.ActivityLevel`.
enum ActivityLevel {
  sedentary(1, 'Sedentário', 'Pouco ou nenhum exercício na semana.'),
  lightlyActive(2, 'Levemente ativo', 'Exercício leve de 1 a 3 vezes por semana.'),
  moderatelyActive(3, 'Moderadamente ativo', 'Exercício moderado de 3 a 5 vezes por semana.'),
  veryActive(4, 'Muito ativo', 'Exercício intenso de 6 a 7 vezes por semana.'),
  extraActive(5, 'Extremamente ativo', 'Treino pesado todo dia ou trabalho físico.');

  const ActivityLevel(this.apiValue, this.label, this.description);

  final int apiValue;
  final String label;
  final String description;

  static ActivityLevel? fromApi(int? value) {
    return values.where((item) => item.apiValue == value).firstOrNull;
  }
}

/// Espelha `TaFortin.Domain.Enums.Goal`. Chamado de "objetivo" para não
/// confundir com as metas da aba Metas.
enum FitnessGoal {
  loseWeight(1, 'Perder peso'),
  gainMuscle(2, 'Ganhar massa'),
  maintain(3, 'Manter o peso'),
  improveFitness(4, 'Melhorar o condicionamento');

  const FitnessGoal(this.apiValue, this.label);

  final int apiValue;
  final String label;

  static FitnessGoal? fromApi(int? value) {
    return values.where((item) => item.apiValue == value).firstOrNull;
  }
}

/// Cadastro completo do usuário (`UserProfileDto`). Documento, telefone e CEP
/// guardam só os dígitos.
class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.document,
    required this.phoneNumber,
    required this.birthDate,
    required this.height,
    required this.weight,
    required this.zipCode,
    required this.address,
    required this.neighborhood,
    required this.city,
    required this.state,
    required this.gender,
    required this.activityLevel,
    required this.goal,
  });

  final int id;
  final String document;
  final String phoneNumber;

  /// Só a data (sem horário nem fuso).
  final DateTime birthDate;

  /// Em centímetros.
  final int height;

  /// Em quilos.
  final int weight;
  final String zipCode;
  final String address;
  final String neighborhood;
  final String city;
  final String state;
  final Gender? gender;
  final ActivityLevel? activityLevel;
  final FitnessGoal? goal;

  int ageAt(DateTime today) {
    final hadBirthday =
        today.month > birthDate.month ||
        (today.month == birthDate.month && today.day >= birthDate.day);
    return today.year - birthDate.year - (hadBirthday ? 0 : 1);
  }

  /// Índice de massa corporal (kg/m²).
  double get bmi {
    final meters = height / 100;
    return weight / (meters * meters);
  }

  @override
  List<Object?> get props => [
    id,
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
