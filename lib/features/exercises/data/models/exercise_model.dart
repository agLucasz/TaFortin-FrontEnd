import '../../../../core/utils/html_text.dart';
import '../../domain/entities/exercise.dart';

/// `ExerciseDto` de `GET /api/exercises`.
class ExerciseModel {
  const ExerciseModel({
    required this.exerciseId,
    required this.name,
    required this.description,
    this.muscleGroup,
    this.gifUrl,
  });

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    final gifUrl = (json['gifUrl'] as String?)?.trim();

    return ExerciseModel(
      exerciseId: json['exerciseId'] as int,
      name: (json['name'] as String).trim(),
      // As descrições importadas do wger vêm em HTML.
      description: HtmlText.toPlainText(json['description'] as String? ?? ''),
      muscleGroup: json['muscleGroup'] as int?,
      gifUrl: gifUrl == null || gifUrl.isEmpty ? null : gifUrl,
    );
  }

  final int exerciseId;
  final String name;
  final String description;
  final int? muscleGroup;
  final String? gifUrl;

  Exercise toEntity() => Exercise(
    id: exerciseId,
    name: name,
    description: description,
    muscleGroup: MuscleGroup.fromValue(muscleGroup),
    gifUrl: gifUrl,
  );
}
