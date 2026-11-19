import 'package:equatable/equatable.dart';

/// Contagem regressiva do descanso entre séries. Guarda instantes em vez de
/// decrementar a cada segundo, então sobrevive a reconstruções da tela.
class RestTimer extends Equatable {
  const RestTimer({required this.total, required this.startedAt, this.pausedRemaining});

  final Duration total;
  final DateTime startedAt;

  /// Tempo restante no momento da pausa; `null` quando está correndo.
  final Duration? pausedRemaining;

  bool get isPaused => pausedRemaining != null;

  Duration remaining(DateTime now) {
    final paused = pausedRemaining;
    if (paused != null) {
      return paused;
    }

    final left = total - now.difference(startedAt);
    return left.isNegative ? Duration.zero : left;
  }

  bool isOver(DateTime now) => remaining(now) == Duration.zero;

  /// Fração restante, de 1 (começando) a 0 (acabou).
  double remainingFraction(DateTime now) {
    if (total <= Duration.zero) {
      return 0;
    }
    return remaining(now).inMilliseconds / total.inMilliseconds;
  }

  RestTimer pause(DateTime now) {
    return isPaused
        ? this
        : RestTimer(total: total, startedAt: startedAt, pausedRemaining: remaining(now));
  }

  RestTimer resume(DateTime now) {
    final paused = pausedRemaining;
    if (paused == null) {
      return this;
    }
    // Recalcula o início para que o restante continue de onde parou.
    return RestTimer(total: total, startedAt: now.subtract(total - paused));
  }

  @override
  List<Object?> get props => [total, startedAt, pausedRemaining];
}
