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

  test('Formatters.duration', () {
    expect(Formatters.duration(const Duration(minutes: 52)), '52 min');
    expect(Formatters.duration(const Duration(hours: 1, minutes: 12)), '1h 12min');
    expect(Formatters.duration(const Duration(hours: 2)), '2h');
    expect(Formatters.duration(const Duration(seconds: 10)), '1 min');
  });
}
