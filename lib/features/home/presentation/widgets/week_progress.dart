import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Faixa da semana (S T Q Q S S D): dias com treino preenchidos e o dia de
/// hoje tracejado enquanto ainda não houver treino.
class WeekProgress extends StatelessWidget {
  const WeekProgress({
    super.key,
    required this.trainedWeekdays,
    required this.goal,
    required this.today,
  });

  final Set<int> trainedWeekdays;
  final int goal;
  final DateTime today;

  static const _letters = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
  static const _names = ['segunda', 'terça', 'quarta', 'quinta', 'sexta', 'sábado', 'domingo'];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trainedNames = [
      for (var day = DateTime.monday; day <= DateTime.sunday; day++)
        if (trainedWeekdays.contains(day)) _names[day - 1],
    ];

    return Semantics(
      label:
          'Semana: ${trainedWeekdays.length} de $goal treinos.'
          '${trainedNames.isEmpty ? '' : ' Treinou: ${trainedNames.join(', ')}.'}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('SEMANA', style: AppTypography.label),
              const Spacer(),
              Text(
                '${trainedWeekdays.length} de $goal',
                style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var day = DateTime.monday; day <= DateTime.sunday; day++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: _DayCell(
                      letter: _letters[day - 1],
                      trained: trainedWeekdays.contains(day),
                      isToday: day == today.weekday,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.letter, required this.trained, required this.isToday});

  final String letter;
  final bool trained;
  final bool isToday;

  static const _radius = 10.0;

  @override
  Widget build(BuildContext context) {
    final Widget box;
    if (trained) {
      box = Container(
        decoration: BoxDecoration(
          color: AppColors.textPrimary.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(_radius),
        ),
      );
    } else if (isToday) {
      box = CustomPaint(painter: _DashedBorderPainter(radius: _radius));
    } else {
      box = Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(_radius),
        ),
      );
    }

    return Column(
      children: [
        AspectRatio(aspectRatio: 1, child: box),
        const SizedBox(height: 8),
        Text(
          letter,
          style: AppTypography.caption.copyWith(
            color: isToday ? AppColors.textPrimary : AppColors.textDisabled,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.radius});

  final double radius;

  static const _dash = 4.0;
  static const _gap = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textSecondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final rect = (Offset.zero & size).deflate(paint.strokeWidth / 2);
    final path = Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));

    for (final PathMetric metric in path.computeMetrics()) {
      for (var distance = 0.0; distance < metric.length; distance += _dash + _gap) {
        canvas.drawPath(metric.extractPath(distance, distance + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => oldDelegate.radius != radius;
}
