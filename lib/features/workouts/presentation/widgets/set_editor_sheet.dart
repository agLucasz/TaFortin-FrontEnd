import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../workout_session/presentation/widgets/square_icon_button.dart';
import '../../domain/entities/workout_draft.dart';

class SetEditResult {
  const SetEditResult({required this.set, required this.applyToAll});

  final WorkoutSetDraft set;

  /// Aplica os mesmos valores a todas as séries do exercício.
  final bool applyToAll;
}

/// Ajuste de repetições, peso e descanso de uma série planejada.
/// Devolve `null` se o usuário fechar sem salvar.
Future<SetEditResult?> showSetEditorSheet(
  BuildContext context, {
  required String exerciseName,
  required int setNumber,
  required int setCount,
  required WorkoutSetDraft initial,
}) {
  return showModalBottomSheet<SetEditResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _SetEditor(
      exerciseName: exerciseName,
      setNumber: setNumber,
      setCount: setCount,
      initial: initial,
    ),
  );
}

class _SetEditor extends StatefulWidget {
  const _SetEditor({
    required this.exerciseName,
    required this.setNumber,
    required this.setCount,
    required this.initial,
  });

  final String exerciseName;
  final int setNumber;
  final int setCount;
  final WorkoutSetDraft initial;

  @override
  State<_SetEditor> createState() => _SetEditorState();
}

class _SetEditorState extends State<_SetEditor> {
  /// Até 999 com duas casas, aceitando vírgula ou ponto.
  static final _weightPattern = RegExp(r'^\d{0,3}([.,]\d{0,2})?$');

  late WorkoutSetDraft _set = widget.initial;
  late final _weightController = TextEditingController(
    text: Formatters.weight(widget.initial.targetWeight),
  );
  bool _applyToAll = false;

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  void _update(WorkoutSetDraft set, {bool syncWeightText = false}) {
    setState(() => _set = set);
    if (syncWeightText) {
      _weightController.text = Formatters.weight(set.targetWeight);
    }
  }

  void _onWeightTyped(String text) {
    final value = double.tryParse(text.replaceAll(',', '.')) ?? 0;
    setState(() => _set = _set.copyWith(targetWeight: value));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final valueStyle = textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'SÉRIE ${widget.setNumber}',
                textAlign: TextAlign.center,
                style: AppTypography.label,
              ),
              const SizedBox(height: 6),
              Text(
                widget.exerciseName,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 24),
              _StepperRow(
                label: 'Repetições',
                onDecrease: _set.reps <= 1
                    ? null
                    : () => _update(_set.copyWith(reps: _set.reps - 1)),
                onIncrease: _set.reps >= WorkoutSetDraft.maxReps
                    ? null
                    : () => _update(_set.copyWith(reps: _set.reps + 1)),
                child: Text('${_set.reps}', textAlign: TextAlign.center, style: valueStyle),
              ),
              const SizedBox(height: 12),
              _StepperRow(
                label: 'Peso',
                onDecrease: _set.targetWeight <= 0
                    ? null
                    : () => _update(
                        _set.copyWith(targetWeight: _set.targetWeight - WorkoutSetDraft.weightStep),
                        syncWeightText: true,
                      ),
                onIncrease: _set.targetWeight >= WorkoutSetDraft.maxWeight
                    ? null
                    : () => _update(
                        _set.copyWith(targetWeight: _set.targetWeight + WorkoutSetDraft.weightStep),
                        syncWeightText: true,
                      ),
                child: TextField(
                  controller: _weightController,
                  onChanged: _onWeightTyped,
                  textAlign: TextAlign.center,
                  style: valueStyle,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    TextInputFormatter.withFunction(
                      (oldValue, newValue) =>
                          _weightPattern.hasMatch(newValue.text) ? newValue : oldValue,
                    ),
                  ],
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    suffixText: 'kg',
                    suffixStyle: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _StepperRow(
                label: 'Descanso',
                onDecrease: _set.restDuration <= Duration.zero
                    ? null
                    : () => _update(
                        _set.copyWith(restDuration: _set.restDuration - WorkoutSetDraft.restStep),
                      ),
                onIncrease: _set.restDuration >= WorkoutSetDraft.maxRest
                    ? null
                    : () => _update(
                        _set.copyWith(restDuration: _set.restDuration + WorkoutSetDraft.restStep),
                      ),
                child: Text(
                  Formatters.rest(_set.restDuration),
                  textAlign: TextAlign.center,
                  style: valueStyle,
                ),
              ),
              if (widget.setCount > 1) ...[
                const SizedBox(height: 12),
                CheckboxListTile(
                  value: _applyToAll,
                  onChanged: (value) => setState(() => _applyToAll = value ?? false),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text('Aplicar às ${widget.setCount} séries', style: textTheme.bodyMedium),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () =>
                    Navigator.of(context).pop(SetEditResult(set: _set, applyToAll: _applyToAll)),
                child: const Text('Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.onDecrease,
    required this.onIncrease,
    required this.child,
  });

  final String label;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label.toUpperCase(), style: AppTypography.label)),
        SquareIconButton(
          icon: Icons.remove,
          tooltip: 'Diminuir ${label.toLowerCase()}',
          size: 48,
          onPressed: onDecrease,
        ),
        SizedBox(
          width: 112,
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: child),
        ),
        SquareIconButton(
          icon: Icons.add,
          tooltip: 'Aumentar ${label.toLowerCase()}',
          size: 48,
          onPressed: onIncrease,
        ),
      ],
    );
  }
}
