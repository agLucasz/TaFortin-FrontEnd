import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/food.dart';
import '../../domain/usecases/food_search_usecases.dart';
import '../../domain/usecases/search_external_foods_usecase.dart';
import 'food_quantity_form.dart';
import 'nutrient_text.dart';

/// Alimento escolhido, com a porção em gramas.
class FoodSelection {
  const FoodSelection({required this.food, required this.quantity});

  final Food food;
  final double quantity;
}

/// Busca de alimento: primeiro no catálogo do app; se não achar, no Open Food
/// Facts (produtos industrializados) ou cadastrando um alimento próprio. Ao
/// escolher, pede a porção. Devolve `null` se o usuário fechar sem escolher.
Future<FoodSelection?> showFoodSearchSheet(
  BuildContext context, {
  required String title,
  required FoodSearchUseCases search,
  String confirmLabel = 'Adicionar',
}) {
  return showModalBottomSheet<FoodSelection>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _FoodSearch(title: title, search: search, confirmLabel: confirmLabel),
  );
}

enum _Source { catalog, external }

class _FoodSearch extends StatefulWidget {
  const _FoodSearch({required this.title, required this.search, required this.confirmLabel});

  final String title;
  final FoodSearchUseCases search;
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

  _Source _source = _Source.catalog;
  List<Food>? _results;
  List<ExternalFood>? _externalResults;
  String? _error;

  /// Produto do Open Food Facts sendo importado.
  String? _importingBarcode;
  Food? _selected;

  String get _query => _searchController.text.trim();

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
    // O Open Food Facts limita as buscas: lá, só ao confirmar.
    if (_source == _Source.catalog) {
      _debounceTimer = Timer(_debounce, _runSearch);
    }
    setState(() {});
  }

  Future<void> _runSearch() async {
    final requestId = ++_requestId;
    final source = _source;
    setState(() => _error = null);

    try {
      if (source == _Source.catalog) {
        final results = await widget.search.search(_query);
        if (mounted && requestId == _requestId) {
          setState(() => _results = results);
        }
      } else {
        setState(() => _externalResults = null);
        final results = await widget.search.searchExternal(_query);
        if (mounted && requestId == _requestId) {
          setState(() => _externalResults = results);
        }
      }
    } on Object catch (exception) {
      if (mounted && requestId == _requestId) {
        setState(() {
          _results = source == _Source.catalog ? null : _results;
          _externalResults = const [];
          _error = exception is AppException
              ? exception.message
              : 'Não foi possível buscar os alimentos.';
        });
      }
    }
  }

  void _switchSource(_Source source) {
    if (source == _source) {
      return;
    }
    setState(() {
      _source = source;
      _error = null;
    });
    if (source == _Source.catalog || _query.length >= SearchExternalFoodsUseCase.minQueryLength) {
      _runSearch();
    } else {
      setState(() => _externalResults = const []);
    }
  }

  Future<void> _import(ExternalFood product) async {
    setState(() {
      _importingBarcode = product.barcode;
      _error = null;
    });

    try {
      final food = await widget.search.importExternal(product.barcode);
      if (mounted) {
        setState(() {
          _importingBarcode = null;
          _selected = food;
        });
      }
    } on Object catch (exception) {
      if (mounted) {
        setState(() {
          _importingBarcode = null;
          _error = exception is NotFoundException
              ? 'Esse produto não tem tabela nutricional no Open Food Facts.'
              : exception is AppException
              ? exception.message
              : 'Não foi possível importar o produto.';
        });
      }
    }
  }

  Future<void> _createFood() async {
    final food = await context.push<Food>(AppRoutes.newFood);
    if (food != null && mounted) {
      setState(() => _selected = food);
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
                  servings: selected.servings,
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

    final isExternal = _source == _Source.external;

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
                hintText: isExternal ? 'Nome do produto ou marca' : 'Buscar alimento',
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
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SegmentedButton<_Source>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: AppColors.primary,
                selectedForegroundColor: AppColors.onPrimary,
                foregroundColor: AppColors.textSecondary,
                side: const BorderSide(color: AppColors.border),
              ),
              segments: const [
                ButtonSegment(value: _Source.catalog, label: Text('Catálogo')),
                ButtonSegment(value: _Source.external, label: Text('Industrializados')),
              ],
              selected: {_source},
              onSelectionChanged: (selection) => _switchSource(selection.first),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: isExternal ? _buildExternalResults(context) : _buildResults(context)),
          const Divider(),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: TextButton.icon(
                onPressed: _createFood,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Não achou? Cadastre um alimento'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _message(BuildContext context, String text, {Widget? action}) {
    final textTheme = Theme.of(context).textTheme;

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

  static const _loading = Center(
    child: SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
  );

  Widget _buildResults(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final results = _results;

    if (_error != null && results == null) {
      return _message(
        context,
        _error!,
        action: OutlinedButton.icon(
          onPressed: _runSearch,
          icon: const Icon(Icons.refresh, size: 20),
          label: const Text('Tentar novamente'),
        ),
      );
    }

    if (results == null) {
      return _loading;
    }

    if (results.isEmpty) {
      return _message(
        context,
        _query.length >= SearchExternalFoodsUseCase.minQueryLength
            ? 'Nenhum alimento encontrado no catálogo. Se for um produto industrializado, '
                  'busque em "Industrializados".'
            : 'Nenhum alimento encontrado.',
        action: _query.length >= SearchExternalFoodsUseCase.minQueryLength
            ? OutlinedButton.icon(
                onPressed: () => _switchSource(_Source.external),
                icon: const Icon(Icons.qr_code_2, size: 20),
                label: const Text('Buscar em industrializados'),
              )
            : null,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final food = results[index];
        final details = [
          if (food.isCustom) 'Meu alimento',
          '${Formatters.calories(food.per100g.calories)} · ${NutrientText.macros(food.per100g)} em 100 g',
        ].join(' · ');

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
          title: Text(
            food.name,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(details, style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted)),
          trailing: const Icon(Icons.chevron_right, size: 20),
          onTap: () => setState(() => _selected = food),
        );
      },
    );
  }

  Widget _buildExternalResults(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final results = _externalResults;

    if (_query.length < SearchExternalFoodsUseCase.minQueryLength) {
      return _message(
        context,
        'Busque produtos industrializados vendidos no Brasil (iogurtes, biscoitos, '
        'bebidas...) na base colaborativa Open Food Facts. Digite ao menos 3 letras e '
        'toque em buscar.',
      );
    }

    if (results == null) {
      return _loading;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: Text(_error!, style: textTheme.bodySmall?.copyWith(color: AppColors.error)),
          ),
        Expanded(
          child: results.isEmpty
              ? _message(
                  context,
                  _error == null ? 'Nenhum produto encontrado.' : 'Tente outra busca.',
                  action: OutlinedButton.icon(
                    onPressed: _runSearch,
                    icon: const Icon(Icons.search, size: 20),
                    label: const Text('Buscar'),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final product = results[index];
                    final isImporting = _importingBarcode == product.barcode;

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
                      enabled: _importingBarcode == null || isImporting,
                      title: Text(
                        product.name,
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        [?product.brand, 'Open Food Facts'].join(' · '),
                        style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                      ),
                      trailing: isImporting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.chevron_right, size: 20),
                      onTap: _importingBarcode == null ? () => _import(product) : null,
                    );
                  },
                ),
        ),
      ],
    );
  }
}
