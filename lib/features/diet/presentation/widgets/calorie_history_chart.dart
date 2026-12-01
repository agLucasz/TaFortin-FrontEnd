import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/nutrition_history.dart';

/// Calorias por dia em barras finas, com a meta como linha tracejada. Série
/// única: o título da seção a identifica (sem legenda). Tocar ou passar o
/// mouse numa barra mostra o dia e o valor.
class CalorieHistoryChart extends StatelessWidget {
  const CalorieHistoryChart({super.key, required this.days, this.target, this.height = 180});

  final List<NutritionHistoryDay> days;

  /// Meta diária em kcal; sem meta, não desenha a linha.
  final int? target;
  final double height;

  static const _weekdays = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];

  /// Topo da escala: o maior valor (ou a meta) com folga de 10%.
  double get _scaleMax {
    final max = days.fold<double>(
      0,
      (max, day) => day.consumed.calories > max ? day.consumed.calories : max,
    );
    final top = [max, (target ?? 0).toDouble()].reduce((a, b) => a > b ? a : b);
    return top <= 0 ? 1 : top * 1.1;
  }

  String _axisLabel(int index) {
    final date = days[index].date;
    if (days.length <= 7) {
      return _weekdays[date.weekday - 1];
    }
    // Períodos longos: só o primeiro, o do meio e o último dia.
    final isMarked = index == 0 || index == days.length - 1 || index == days.length ~/ 2;
    return isMarked ? '${date.day}/${date.month}' : '';
  }

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) {
      return const SizedBox.shrink();
    }

    final scaleMax = _scaleMax;
    final target = this.target;
    // Barras finas: espaço de 2 px entre elas nos períodos longos.
    final gap = days.length > 31 ? 1.0 : 2.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: Stack(
            children: [
              // Linha de base.
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Divider(height: 1, color: AppColors.borderStrong),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (index, day) in days.indexed)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: gap / 2),
                        child: _Bar(
                          day: day,
                          heightFactor: (day.consumed.calories / scaleMax).clamp(0, 1),
                          maxHeight: height,
                          isLast: index == days.length - 1,
                        ),
                      ),
                    ),
                ],
              ),
              if (target != null && target > 0)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: height * (target / scaleMax) - 1,
                  child: _TargetLine(label: 'Meta ${Formatters.integer(target.toDouble())}'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var index = 0; index < days.length; index++)
              Expanded(
                child: Text(
                  _axisLabel(index),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.visible,
                  softWrap: false,
                  style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.day,
    required this.heightFactor,
    required this.maxHeight,
    required this.isLast,
  });

  final NutritionHistoryDay day;
  final double heightFactor;
  final double maxHeight;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final label = day.isLogged
        ? '${Formatters.date(day.date)} · ${Formatters.calories(day.consumed.calories)}'
        : '${Formatters.date(day.date)} · sem registro';

    // Alvo de toque mais alto que a barra (a coluna inteira).
    return Tooltip(
      message: label,
      triggerMode: TooltipTriggerMode.tap,
      child: SizedBox(
        height: maxHeight,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: day.isLogged ? (maxHeight * heightFactor).clamp(2, maxHeight) : 0,
            decoration: BoxDecoration(
              color: isLast ? AppColors.textPrimary : AppColors.textSecondary,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
          ),
        ),
      ),
    );
  }
}

class _TargetLine extends StatelessWidget {
  const _TargetLine({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Row(
        children: [
          Expanded(
            child: CustomPaint(size: const Size.fromHeight(2), painter: _DashedLinePainter()),
          ),
          const SizedBox(width: 6),
          Text(label, style: AppTypography.caption.copyWith(color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  static const _dash = 4.0;
  static const _space = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textMuted
      ..strokeWidth = 1.5;

    for (var x = 0.0; x < size.width; x += _dash + _space) {
      canvas.drawLine(Offset(x, size.height / 2), Offset(x + _dash, size.height / 2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
