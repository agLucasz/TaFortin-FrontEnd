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

  static bool isSameDay(DateTime a, DateTime b) {
    final localA = a.toLocal();
    final localB = b.toLocal();
    return localA.year == localB.year && localA.month == localB.month && localA.day == localB.day;
  }
}
