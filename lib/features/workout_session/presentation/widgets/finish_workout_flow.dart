import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/formatters.dart';
import '../cubits/active_workout_cubit.dart';

/// Finaliza a sessão, confirmando antes se ainda há exercícios pendentes.
/// A navegação de saída fica com a tela de treino atual, que observa
/// `isFinished`.
Future<void> confirmAndFinishWorkout(BuildContext context) async {
  final cubit = context.read<ActiveWorkoutCubit>();
  final details = cubit.state.details;
  if (details == null) {
    return;
  }

  final pending = details.totalCount - details.completedCount;
  if (pending > 0) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finalizar treino?'),
        content: Text(
          '${pending == 1 ? 'Ainda falta' : 'Ainda faltam'} '
          '${Formatters.plural(pending, 'exercício', 'exercícios')}. '
          'O que você já registrou fica salvo no histórico.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continuar treinando'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Finalizar'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }
  }

  await cubit.finish();
}
