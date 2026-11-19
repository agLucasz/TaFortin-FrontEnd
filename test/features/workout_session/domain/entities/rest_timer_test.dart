import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/features/workout_session/domain/entities/rest_timer.dart';

void main() {
  final start = DateTime(2026, 10, 30, 18);
  final timer = RestTimer(total: const Duration(seconds: 90), startedAt: start);

  test('conta o tempo restante e para no zero', () {
    expect(timer.remaining(start.add(const Duration(seconds: 43))), const Duration(seconds: 47));
    expect(timer.remainingFraction(start.add(const Duration(seconds: 45))), 0.5);
    expect(timer.remaining(start.add(const Duration(minutes: 5))), Duration.zero);
    expect(timer.isOver(start.add(const Duration(seconds: 90))), isTrue);
  });

  test('pausar congela o restante e retomar continua de onde parou', () {
    final paused = timer.pause(start.add(const Duration(seconds: 30)));

    expect(paused.isPaused, isTrue);
    expect(paused.remaining(start.add(const Duration(minutes: 10))), const Duration(seconds: 60));

    final resumedAt = start.add(const Duration(minutes: 10));
    final resumed = paused.resume(resumedAt);

    expect(resumed.isPaused, isFalse);
    expect(
      resumed.remaining(resumedAt.add(const Duration(seconds: 15))),
      const Duration(seconds: 45),
    );
  });
}
