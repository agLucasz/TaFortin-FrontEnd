import 'package:equatable/equatable.dart';

/// Espelha `TaFortin.Domain.Enums.MuscleGroup`.
enum MuscleGroup {
  abs(1, 'Abdômen'),
  arms(2, 'Braços'),
  back(3, 'Costas'),
  calves(4, 'Panturrilha'),
  chest(5, 'Peito'),
  legs(6, 'Pernas'),
  shoulders(7, 'Ombros'),
  cardio(8, 'Cardio');

  const MuscleGroup(this.value, this.label);

  final int value;
  final String label;

  static MuscleGroup? fromValue(int? value) {
    return values.where((group) => group.value == value).firstOrNull;
  }
}

/// Exercício do catálogo (sincronizado do wger pela API).
class Exercise extends Equatable {
  const Exercise({
    required this.id,
    required this.name,
    this.description = '',
    this.muscleGroup,
    this.gifUrl,
  });

  final int id;
  final String name;

  /// Instruções em texto puro.
  final String description;
  final MuscleGroup? muscleGroup;
  final String? gifUrl;

  bool get hasInstructions => description.isNotEmpty || gifUrl != null;

  @override
  List<Object?> get props => [id, name, description, muscleGroup, gifUrl];
}
