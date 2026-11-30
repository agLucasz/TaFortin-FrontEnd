import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/core/utils/date_utils.dart';
import 'package:tafortin/core/utils/formatters.dart';

void main() {
  group('AppDateUtils.parseApiDateTime', () {
    test('trata datas sem fuso como UTC', () {
      expect(
        AppDateUtils.parseApiDateTime('2026-10-30T12:00:00.123').toUtc(),
        DateTime.utc(2026, 10, 30, 12, 0, 0, 123),
      );
    });

    test('respeita o fuso quando informado', () {
      expect(
        AppDateUtils.parseApiDateTime('2026-10-30T12:00:00Z').toUtc(),
        DateTime.utc(2026, 10, 30, 12),
      );
      expect(
        AppDateUtils.parseApiDateTime('2026-10-30T09:00:00-03:00').toUtc(),
        DateTime.utc(2026, 10, 30, 12),
      );
    });
  });

  test('startOfWeek retorna a segunda-feira à meia-noite', () {
    expect(AppDateUtils.startOfWeek(DateTime(2026, 10, 30, 15)), DateTime(2026, 10, 26));
    expect(AppDateUtils.startOfWeek(DateTime(2026, 11, 1, 23)), DateTime(2026, 10, 26));
    expect(AppDateUtils.startOfWeek(DateTime(2026, 10, 26)), DateTime(2026, 10, 26));
  });

  test('AppDateUtils converte DateOnly e TimeOnly da API', () {
    expect(AppDateUtils.toApiDate(DateTime(2026, 3, 5, 23, 59)), '2026-03-05');
    expect(AppDateUtils.parseApiDate('2026-03-05'), DateTime(2026, 3, 5));
    expect(AppDateUtils.parseApiDate('2026-03-05T00:00:00'), DateTime(2026, 3, 5));
    expect(AppDateUtils.parseApiTime('07:30:00'), const Duration(hours: 7, minutes: 30));
    expect(AppDateUtils.toApiTime(const Duration(hours: 22, minutes: 5)), '22:05:00');
    expect(AppDateUtils.startOfDay(DateTime(2026, 11, 30, 15, 42)), DateTime(2026, 11, 30));
  });

  test('Formatters.duration', () {
    expect(Formatters.duration(const Duration(minutes: 52)), '52 min');
    expect(Formatters.duration(const Duration(hours: 1, minutes: 12)), '1h 12min');
    expect(Formatters.duration(const Duration(hours: 2)), '2h');
    expect(Formatters.duration(const Duration(seconds: 10)), '1 min');
  });
}
