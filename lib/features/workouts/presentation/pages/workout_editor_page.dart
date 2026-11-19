import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../../core/widgets/form_error_message.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../domain/entities/workout_draft.dart';
import '../cubits/workout_editor_cubit.dart';
import '../cubits/workout_editor_state.dart';
import '../widgets/editor_exercise_card.dart';
import '../widgets/exercise_catalog_sheet.dart';
import '../widgets/set_editor_sheet.dart';

/// Criação e edição de rotina. Ao salvar, fecha devolvendo `true`.
class WorkoutEditorPage extends StatefulWidget {
  const WorkoutEditorPage({super.key});

  @override
  State<WorkoutEditorPage> createState() => _WorkoutEditorPageState();
}

class _WorkoutEditorPageState extends State<WorkoutEditorPage> {
  static const _maxContentWidth = 560.0;

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  /// Preenche os campos com a rotina carregada (só na abertura).
  void _fillFields(WorkoutEditorState state) {
    _nameController.text = state.draft.name;
    _descriptionController.text = state.draft.description;
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Descartar alterações?'),
        content: const Text('As alterações desta rotina ainda não foram salvas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continuar editando'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );

    if ((discard ?? false) && mounted) {
      // `pop` ignora o `PopScope`, que só barra o "voltar" do sistema.
      Navigator.of(context).pop();
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<WorkoutEditorCubit>().save();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<WorkoutEditorCubit, WorkoutEditorState>(
          listenWhen: (previous, current) =>
              previous.status != current.status && current.status == WorkoutEditorStatus.ready,
          listener: (context, state) => _fillFields(state),
        ),
        BlocListener<WorkoutEditorCubit, WorkoutEditorState>(
          listenWhen: (previous, current) => !previous.isSaved && current.isSaved,
          listener: (context, state) => context.pop(true),
        ),
      ],
      child: BlocBuilder<WorkoutEditorCubit, WorkoutEditorState>(
        builder: (context, state) {
          final isReady = state.status == WorkoutEditorStatus.ready;

          return PopScope(
            canPop: !state.hasUnsavedChanges,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) {
                _confirmDiscard();
              }
            },
            child: Scaffold(
              body: SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                          child: Row(
                            children: [
                              CircleIconButton(
                                icon: Icons.chevron_left,
                                tooltip: 'Voltar',
                                size: 38,
                                // `maybePop` respeita o aviso de alterações não salvas.
                                onPressed: () => Navigator.of(context).maybePop(),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: isReady
                              ? _EditorContent(
                                  state: state,
                                  nameController: _nameController,
                                  descriptionController: _descriptionController,
                                )
                              : _LoadingOrError(state: state),
                        ),
                        if (isReady)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                            child: LoadingButton(
                              label: state.isEditing ? 'Salvar alterações' : 'Criar rotina',
                              isLoading: state.isSaving,
                              onPressed: _submit,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EditorContent extends StatelessWidget {
  const _EditorContent({
    required this.state,
    required this.nameController,
    required this.descriptionController,
  });

  final WorkoutEditorState state;
  final TextEditingController nameController;
  final TextEditingController descriptionController;

  Future<void> _pickExercises(BuildContext context) async {
    final cubit = context.read<WorkoutEditorCubit>();

    final exercises = await showExerciseCatalogSheet(
      context,
      catalog: state.catalog,
      alreadyAdded: state.selectedExerciseIds,
    );
    if (exercises != null) {
      cubit.addExercises(exercises);
    }
  }

  Future<void> _editSet(BuildContext context, WorkoutExerciseDraft exercise, int setIndex) async {
    final cubit = context.read<WorkoutEditorCubit>();

    final result = await showSetEditorSheet(
      context,
      exerciseName: exercise.name,
      setNumber: setIndex + 1,
      setCount: exercise.sets.length,
      initial: exercise.sets[setIndex],
    );
    if (result != null) {
      cubit.updateSet(exercise.localId, setIndex, result.set, applyToAll: result.applyToAll);
    }
  }

  String get _summary {
    final draft = state.draft;
    if (draft.exercises.isEmpty) {
      return 'Monte o treino com exercícios, séries e cargas.';
    }
    return [
      Formatters.plural(draft.exerciseCount, 'exercício', 'exercícios'),
      Formatters.plural(draft.setCount, 'série', 'séries'),
      '~${Formatters.duration(draft.estimatedDuration)}',
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WorkoutEditorCubit>();
    final textTheme = Theme.of(context).textTheme;
    final exercises = state.draft.exercises;
    final enabled = !state.isSaving;

    return ReorderableListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      buildDefaultDragHandles: false,
      onReorderItem: cubit.moveExercise,
      proxyDecorator: (child, index, animation) => Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: child,
      ),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            state.isEditing ? 'Editar rotina' : 'Nova rotina',
            style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(_summary, style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted)),
          const SizedBox(height: 24),
          AppTextField(
            controller: nameController,
            label: 'Nome',
            hintText: 'Ex.: Treino A',
            errorText: state.fieldError(WorkoutEditorCubit.nameField),
            onChanged: cubit.nameChanged,
            textInputAction: TextInputAction.next,
            enabled: enabled,
          ),
          const SizedBox(height: 20),
          AppTextField(
            controller: descriptionController,
            label: 'Descrição (opcional)',
            hintText: 'Ex.: Peito e tríceps',
            errorText: state.fieldError(WorkoutEditorCubit.descriptionField),
            onChanged: cubit.descriptionChanged,
            textInputAction: TextInputAction.done,
            enabled: enabled,
          ),
          if (state.saveError != null) ...[
            const SizedBox(height: 20),
            FormErrorMessage(state.saveError!),
          ],
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(child: Text('EXERCÍCIOS', style: AppTypography.label)),
              if (exercises.isNotEmpty) Text('${exercises.length}', style: AppTypography.label),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (exercises.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'Nenhum exercício ainda. Adicione na ordem em que você vai treinar.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              ),
            )
          else
            const Divider(),
          if (state.exercisesError != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                state.exercisesError!,
                style: textTheme.bodySmall?.copyWith(color: AppColors.error),
              ),
            ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: enabled ? () => _pickExercises(context) : null,
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Adicionar exercício'),
          ),
          if (exercises.length > 1) ...[
            const SizedBox(height: 12),
            Text(
              'Arraste pela alça para mudar a ordem dos exercícios.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
          ],
        ],
      ),
      children: [
        for (final (index, exercise) in exercises.indexed)
          Column(
            key: ValueKey(exercise.localId),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Divider(),
              EditorExerciseCard(
                exercise: exercise,
                index: index,
                enabled: enabled,
                onEditSet: (setIndex) => _editSet(context, exercise, setIndex),
                onAddSet: () => cubit.addSet(exercise.localId),
                onRemoveSet: (setIndex) => cubit.removeSet(exercise.localId, setIndex),
                onRemove: () => cubit.removeExercise(exercise.localId),
                onMoveUp: index == 0 ? null : () => cubit.moveExercise(index, index - 1),
                onMoveDown: index == exercises.length - 1
                    ? null
                    : () => cubit.moveExercise(index, index + 1),
              ),
            ],
          ),
      ],
    );
  }
}

class _LoadingOrError extends StatelessWidget {
  const _LoadingOrError({required this.state});

  final WorkoutEditorState state;

  @override
  Widget build(BuildContext context) {
    if (state.status != WorkoutEditorStatus.failure) {
      return const Center(
        child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Não foi possível abrir a rotina',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              state.errorMessage ?? '',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => context.read<WorkoutEditorCubit>().retry(),
              icon: const Icon(Icons.refresh, size: 20),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
