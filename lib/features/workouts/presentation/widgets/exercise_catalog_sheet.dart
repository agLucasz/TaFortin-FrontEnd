import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/search_text.dart';
import '../../../../core/widgets/choice_pill.dart';
import '../../../exercises/domain/entities/exercise.dart';
import '../../../workout_session/presentation/widgets/exercise_check.dart';

/// Catálogo de exercícios com busca e filtro por grupo muscular. Permite
/// escolher vários de uma vez e devolve-os na ordem em que foram tocados.
Future<List<Exercise>?> showExerciseCatalogSheet(
  BuildContext context, {
  required List<Exercise> catalog,
  required Set<int> alreadyAdded,
}) {
  return showModalBottomSheet<List<Exercise>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _ExerciseCatalog(catalog: catalog, alreadyAdded: alreadyAdded),
  );
}

class _ExerciseCatalog extends StatefulWidget {
  const _ExerciseCatalog({required this.catalog, required this.alreadyAdded});

  final List<Exercise> catalog;
  final Set<int> alreadyAdded;

  @override
  State<_ExerciseCatalog> createState() => _ExerciseCatalogState();
}

class _ExerciseCatalogState extends State<_ExerciseCatalog> {
  final _searchController = TextEditingController();
  String _query = '';
  MuscleGroup? _group;

  /// Na ordem em que foram selecionados.
  final _selected = <Exercise>[];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Exercise> get _filtered => [
    for (final exercise in widget.catalog)
      if ((_group == null || exercise.muscleGroup == _group) &&
          (_query.isEmpty || SearchText.matches(exercise.name, _query)))
        exercise,
  ];

  void _toggle(Exercise exercise) {
    setState(() {
      if (!_selected.remove(exercise)) {
        _selected.add(exercise);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filtered = _filtered;
    final media = MediaQuery.of(context);

    return SizedBox(
      height: media.size.height * 0.9 - media.viewInsets.bottom,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: Text('ADICIONAR EXERCÍCIOS', style: AppTypography.label),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              style: AppTypography.input,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Buscar exercício',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpar busca',
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() {
                          _searchController.clear();
                          _query = '';
                        }),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                ChoicePill(
                  label: 'Todos',
                  selected: _group == null,
                  onTap: () => setState(() => _group = null),
                ),
                for (final group in MuscleGroup.values) ...[
                  const SizedBox(width: 8),
                  ChoicePill(
                    label: group.label,
                    selected: _group == group,
                    onTap: () => setState(() => _group = _group == group ? null : group),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        widget.catalog.isEmpty
                            ? 'O catálogo de exercícios ainda está vazio.'
                            : 'Nenhum exercício encontrado.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 8),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final exercise = filtered[index];
                      final isSelected = _selected.contains(exercise);
                      final details = [
                        if (exercise.muscleGroup != null) exercise.muscleGroup!.label,
                        if (widget.alreadyAdded.contains(exercise.id)) 'Já está na rotina',
                      ].join(' · ');

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
                        leading: ExerciseCheck(isDone: isSelected, isStarted: false),
                        title: Text(
                          exercise.name,
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        subtitle: details.isEmpty
                            ? null
                            : Text(
                                details,
                                style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                              ),
                        onTap: () => _toggle(exercise),
                      );
                    },
                  ),
          ),
          const Divider(),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
              child: FilledButton(
                onPressed: _selected.isEmpty
                    ? null
                    : () => Navigator.of(context).pop(List<Exercise>.of(_selected)),
                child: Text(
                  _selected.isEmpty
                      ? 'Selecione os exercícios'
                      : 'Adicionar ${Formatters.plural(_selected.length, 'exercício', 'exercícios')}',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
