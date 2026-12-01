import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../domain/entities/food.dart';
import '../cubits/my_foods_cubit.dart';
import '../cubits/my_foods_state.dart';
import '../widgets/nutrient_text.dart';

enum _FoodAction { edit, delete }

/// Alimentos cadastrados pelo usuário, com criação, edição e exclusão.
class MyFoodsPage extends StatelessWidget {
  const MyFoodsPage({super.key});

  static const _maxContentWidth = 560.0;

  /// Abre o cadastro (novo ou edição) e confirma ao voltar. A lista se
  /// atualiza sozinha pelo aviso de alteração do repositório.
  static Future<void> _openEditor(BuildContext context, {Food? food}) async {
    final messenger = ScaffoldMessenger.of(context);

    final saved = food == null
        ? await context.push<Food>(AppRoutes.newFood)
        : await context.push<Food>(AppRoutes.editFoodPath(food.id), extra: food);

    if (saved != null) {
      _showSnackBar(messenger, food == null ? 'Alimento cadastrado.' : 'Alimento atualizado.');
    }
  }

  static Future<void> _confirmDelete(BuildContext context, Food food) async {
    final cubit = context.read<MyFoodsCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir alimento?'),
        content: Text(
          '"${food.name}" sai da busca. Planos e registros que já usam esse alimento '
          'continuam com ele.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed == true && await cubit.delete(food)) {
      _showSnackBar(messenger, 'Alimento excluído.');
    }
  }

  static void _showSnackBar(ScaffoldMessengerState messenger, String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocListener<MyFoodsCubit, MyFoodsState>(
          listenWhen: (previous, current) =>
              previous.actionError != current.actionError && current.actionError != null,
          listener: (context, state) =>
              _showSnackBar(ScaffoldMessenger.of(context), state.actionError!),
          child: BlocBuilder<MyFoodsCubit, MyFoodsState>(
            builder: (context, state) {
              final foods = state.foods;
              final textTheme = Theme.of(context).textTheme;

              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                  child: RefreshIndicator(
                    color: AppColors.textPrimary,
                    backgroundColor: AppColors.surfaceElevated,
                    onRefresh: () => context.read<MyFoodsCubit>().load(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        Row(
                          children: [
                            CircleIconButton(
                              icon: Icons.chevron_left,
                              tooltip: 'Voltar',
                              size: 38,
                              onPressed: () => Navigator.of(context).maybePop(),
                            ),
                            const Spacer(),
                            CircleIconButton(
                              icon: Icons.add,
                              tooltip: 'Cadastrar alimento',
                              onPressed: () => _openEditor(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Meus alimentos',
                          style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Receitas e produtos que não estão no catálogo. Só você vê.',
                          style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 20),
                        if (foods == null)
                          _LoadingOrError(state: state)
                        else if (foods.isEmpty)
                          _EmptyState(onCreate: () => _openEditor(context))
                        else ...[
                          for (final food in foods) ...[
                            const Divider(),
                            _FoodTile(
                              food: food,
                              isDeleting: state.deletingId == food.id,
                              onEdit: () => _openEditor(context, food: food),
                              onDelete: () => _confirmDelete(context, food),
                            ),
                          ],
                          const Divider(),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FoodTile extends StatelessWidget {
  const _FoodTile({
    required this.food,
    required this.isDeleting,
    required this.onEdit,
    required this.onDelete,
  });

  final Food food;
  final bool isDeleting;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final servings = food.servings.map((serving) => serving.description).join(', ');

    return InkWell(
      onTap: isDeleting ? null : onEdit,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${Formatters.calories(food.per100g.calories)} · ${NutrientText.macros(food.per100g)} em 100 g',
                    style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                  ),
                  if (servings.isNotEmpty)
                    Text(
                      servings,
                      style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                    ),
                ],
              ),
            ),
            SizedBox.square(
              dimension: 40,
              child: isDeleting
                  ? const Center(
                      child: SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : PopupMenuButton<_FoodAction>(
                      tooltip: 'Opções do alimento',
                      icon: const Icon(Icons.more_vert, size: 20),
                      color: AppColors.surfaceElevated,
                      onSelected: (action) => switch (action) {
                        _FoodAction.edit => onEdit(),
                        _FoodAction.delete => onDelete(),
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: _FoodAction.edit, child: Text('Editar')),
                        PopupMenuItem(
                          value: _FoodAction.delete,
                          child: Text(
                            'Excluir',
                            style: textTheme.bodyLarge?.copyWith(color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: [
          const Icon(Icons.egg_alt_outlined, size: 40, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            'Nenhum alimento cadastrado',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Cadastre receitas da casa ou produtos com a tabela nutricional do rótulo para '
            'usar no plano e no diário.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add, size: 22),
            label: const Text('Cadastrar alimento'),
          ),
        ],
      ),
    );
  }
}

class _LoadingOrError extends StatelessWidget {
  const _LoadingOrError({required this.state});

  final MyFoodsState state;

  @override
  Widget build(BuildContext context) {
    if (state.status != MyFoodsStatus.failure) {
      return const Padding(
        padding: EdgeInsets.only(top: 96),
        child: Center(
          child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }

    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 64),
      child: Column(
        children: [
          Text(
            'Não foi possível carregar seus alimentos',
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
            onPressed: () => context.read<MyFoodsCubit>().load(),
            icon: const Icon(Icons.refresh, size: 20),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}
