abstract final class AppDateUtils {
  static final _timezoneSuffix = RegExp(r'(Z|[+-]\d{2}:?\d{2})$');

  /// A API grava datas em UTC, mas as que voltam do banco são serializadas
  /// sem o sufixo `Z`. Datas sem fuso são, portanto, interpretadas como UTC.
  static DateTime parseApiDateTime(String value) {
    final normalized = _timezoneSuffix.hasMatch(value) ? value : '${value}Z';
    return DateTime.parse(normalized).toLocal();
  }

  /// Segunda-feira 00:00 (horário local) da semana de [date].
  static DateTime startOfWeek(DateTime date) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day - (local.weekday - DateTime.monday));
  }

  /// Só a data local, no formato do `DateOnly` da API: `2026-11-30`.
  static String toApiDate(DateTime date) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${date.year}-${twoDigits(date.month)}-${twoDigits(date.day)}';
  }

  /// `DateOnly` da API (`2026-11-30`) como meia-noite local.
  static DateTime parseApiDate(String value) {
    final date = DateTime.parse(value.substring(0, 10));
    return DateTime(date.year, date.month, date.day);
  }

  /// `TimeOnly` da API (`07:30:00`) como tempo desde 00:00.
  static Duration parseApiTime(String value) {
    final parts = value.split(':');
    return Duration(
      hours: int.parse(parts[0]),
      minutes: parts.length > 1 ? int.parse(parts[1]) : 0,
    );
  }

  /// Tempo desde 00:00 no formato do `TimeOnly` da API: `07:30:00`.
  static String toApiTime(Duration time) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(time.inHours % 24)}:${twoDigits(time.inMinutes % 60)}:00';
  }

  /// Meia-noite local do dia de [date].
  static DateTime startOfDay(DateTime date) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  static bool isSameDay(DateTime a, DateTime b) {
    final localA = a.toLocal();
    final localB = b.toLocal();
    return localA.year == localB.year && localA.month == localB.month && localA.day == localB.day;
  }
}
