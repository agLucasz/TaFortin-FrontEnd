import 'masks.dart';

abstract final class Formatters {
  /// `123.456.789-01`.
  static String cpf(String digits) => Masks.apply(digits, Masks.cpf);

  /// `(11) 98765-4321` ou `(11) 3456-7890`.
  static String phone(String digits) => Masks.phone(digits);

  /// `01310-100`.
  static String zipCode(String digits) => Masks.apply(digits, Masks.zipCode);

  /// `12/04/1995`.
  static String date(DateTime date) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(date.day)}/${twoDigits(date.month)}/${date.year}';
  }

  /// Uma casa decimal, com vírgula: `24,7`.
  static String decimal(double value) => value.toStringAsFixed(1).replaceAll('.', ',');

  /// `45 min`, `1h 12min`, `2h`.
  static String duration(Duration duration) {
    final totalMinutes = duration.inMinutes < 1 ? 1 : duration.inMinutes;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;

    if (hours == 0) {
      return '$minutes min';
    }
    return minutes == 0 ? '${hours}h' : '${hours}h ${minutes}min';
  }

  /// Cronômetro: `0:47`, `18:42`, `1:02:03`.
  static String clock(Duration duration) {
    final totalSeconds = duration.isNegative ? 0 : duration.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');

    return hours > 0
        ? '$hours:${minutes.toString().padLeft(2, '0')}:$seconds'
        : '$minutes:$seconds';
  }

  /// Tempo de descanso: `90s`, `2min`, `2min 30s`.
  static String rest(Duration duration) {
    final totalSeconds = duration.inSeconds;
    if (totalSeconds < 120) {
      return '${totalSeconds}s';
    }

    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return seconds == 0 ? '${minutes}min' : '${minutes}min ${seconds}s';
  }

  /// Peso com vírgula decimal e sem zeros à direita: `42,5`, `20`.
  static String weight(double value) {
    final text = value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    return text.replaceAll('.', ',');
  }

  /// Escolhe entre singular e plural: `plural(1, 'rotina', 'rotinas')`.
  static String plural(int count, String singular, String plural) {
    return '$count ${count == 1 ? singular : plural}';
  }
}
