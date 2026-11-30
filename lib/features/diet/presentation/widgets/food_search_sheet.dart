import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/food.dart';
import 'food_quantity_form.dart';
import 'nutrient_text.dart';

/// Alimento escolhido no catálogo, com a porção em gramas.
class FoodSelection {
  const FoodSelection({required this.food, required this.quantity});

  final Food food;
  final double quantity;
}

/// Busca no catálogo de alimentos e, ao tocar em um, pede a porção.
/// Devolve `null` se o usuário fechar sem escolher.
Future<FoodSelection?> showFoodSearchSheet(
  BuildContext context, {
  required String title,
  required Future<List<Food>> Function(String query) search,
  String confirmLabel = 'Adicionar',
}) {
  return showModalBottomSheet<FoodSelection>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _FoodSearch(title: title, search: search, confirmLabel: confirmLabel),
  );
}

class _FoodSearch extends StatefulWidget {
  const _FoodSearch({required this.title, required this.search, required this.confirmLabel});

  final String title;
  final Future<List<Food>> Function(String query) search;
  final String confirmLabel;

  @override
  State<_FoodSearch> createState() => _FoodSearchState();
}

class _FoodSearchState extends State<_FoodSearch> {
  static const _debounce = Duration(milliseconds: 300);

  final _searchController = TextEditingController();
  Timer? _debounceTimer;

  /// Descarta respostas de buscas que já foram substituídas.
  int _requestId = 0;

  List<Food>? _results;
  String? _error;
  Food? _selected;

  @override
  void initState() {
    super.initState();
    _runSearch();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String _) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounce, _runSearch);
    setState(() {});
  }

  Future<void> _runSearch() async {
    final requestId = ++_requestId;
    setState(() => _error = null);

    try {
      final results = await widget.search(_searchController.text);
      if (mounted && requestId == _requestId) {
        setState(() => _results = results);
      }
    } on Object catch (exception) {
      if (mounted && requestId == _requestId) {
        setState(() {
          _results = null;
          _error = exception is AppException
              ? exception.message
              : 'Não foi possível buscar os alimentos.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final selected = _selected;

    if (selected != null) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + media.viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => setState(() => _selected = null),
                    icon: const Icon(Icons.chevron_left, size: 20),
                    label: const Text('Voltar à busca'),
                  ),
                ),
                const SizedBox(height: 8),
                FoodQuantityForm(
                  foodName: selected.name,
                  per100g: selected.per100g,
                  confirmLabel: widget.confirmLabel,
                  onConfirm: (quantity) =>
                      Navigator.of(context).pop(FoodSelection(food: selected, quantity: quantity)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: media.size.height * 0.9 - media.viewInsets.bottom,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: Text(widget.title.toUpperCase(), style: AppTypography.label),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: TextField(
              controller: _searchController,
              onChanged: _onQueryChanged,
              autofocus: true,
              style: AppTypography.input,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) {
                _debounceTimer?.cancel();
                _runSearch();
              },
              decoration: InputDecoration(
                hintText: 'Buscar alimento',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpar busca',
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          _onQueryChanged('');
                        },
                      ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _buildResults(context)),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final results = _results;

    Widget message(String text, {Widget? action}) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                text,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              ),
              if (action != null) ...[const SizedBox(height: 16), action],
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return message(
        _error!,
        action: OutlinedButton.icon(
          onPressed: _runSearch,
          icon: const Icon(Icons.refresh, size: 20),
          label: const Text('Tentar novamente'),
        ),
      );
    }

    if (results == null) {
      return const Center(
        child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (results.isEmpty) {
      return message('Nenhum alimento encontrado.');
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final food = results[index];

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
          title: Text(
            food.name,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            '${Formatters.calories(food.per100g.calories)} · ${NutrientText.macros(food.per100g)} '
            'em 100 g',
            style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
          trailing: const Icon(Icons.chevron_right, size: 20),
          onTap: () => setState(() => _selected = food),
        );
      },
    );
  }
}
