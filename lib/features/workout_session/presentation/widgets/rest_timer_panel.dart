import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_progress_bar.dart';
import '../../../../core/widgets/ticking_builder.dart';
import '../../domain/entities/rest_timer.dart';

/// Descanso entre séries. Sem descanso ativo, mostra o tempo planejado.
class RestTimerPanel extends StatefulWidget {
  const RestTimerPanel({super.key, required this.rest, required this.plannedRest});

  final RestTimer? rest;
  final Duration plannedRest;

  @override
  State<RestTimerPanel> createState() => _RestTimerPanelState();
}

class _RestTimerPanelState extends State<RestTimerPanel> {
  /// Descanso que já avisou o fim, para vibrar uma vez só.
  RestTimer? _notified;

  void _notifyWhenOver(RestTimer rest, DateTime now) {
    if (rest.isOver(now) && _notified != rest) {
      _notified = rest;
      HapticFeedback.heavyImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rest = widget.rest;

    if (rest == null) {
      return _Layout(
        label: 'DESCANSO',
        value: Formatters.clock(widget.plannedRest),
        progress: 0,
        dimmed: true,
      );
    }

    return TickingBuilder(
      interval: const Duration(milliseconds: 250),
      builder: (context, now) {
        _notifyWhenOver(rest, now);
        final isOver = rest.isOver(now);

        return _Layout(
          label: isOver
              ? 'DESCANSO CONCLUÍDO'
              : rest.isPaused
              ? 'DESCANSO · PAUSADO'
              : 'DESCANSO',
          value: Formatters.clock(rest.remaining(now) + const Duration(milliseconds: 999)),
          progress: rest.remainingFraction(now),
          dimmed: isOver,
        );
      },
    );
  }
}

class _Layout extends StatelessWidget {
  const _Layout({
    required this.label,
    required this.value,
    required this.progress,
    required this.dimmed,
  });

  final String label;
  final String value;
  final double progress;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label, $value',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(label, style: AppTypography.caption.copyWith(color: AppColors.textMuted)),
              const Spacer(),
              Text(
                value,
                style: AppTypography.label.copyWith(
                  letterSpacing: 0.5,
                  fontSize: 12,
                  color: dimmed ? AppColors.textMuted : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppProgressBar(value: progress),
        ],
      ),
    );
  }
}
