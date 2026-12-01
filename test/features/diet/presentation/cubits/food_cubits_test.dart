import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/features/diet/domain/entities/food.dart';
import 'package:tafortin/features/diet/domain/entities/food_draft.dart';
import 'package:tafortin/features/diet/domain/entities/nutrients.dart';
import 'package:tafortin/features/diet/domain/usecases/delete_food_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/get_my_foods_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/save_food_usecase.dart';
import 'package:tafortin/features/diet/domain/usecases/watch_diet_changes_usecase.dart';
import 'package:tafortin/features/diet/presentation/cubits/food_editor_cubit.dart';
import 'package:tafortin/features/diet/presentation/cubits/my_foods_cubit.dart';
import 'package:tafortin/features/diet/presentation/cubits/my_foods_state.dart';

class _MockGetMyFoods extends Mock implements GetMyFoodsUseCase {}

class _MockDeleteFood extends Mock implements DeleteFoodUseCase {}

class _MockSaveFood extends Mock implements SaveFoodUseCase {}

class _MockWatchChanges extends Mock implements WatchDietChangesUseCase {}

const _pao = Food(
  id: 59,
  name: 'Pão de fermentação natural',
  per100g: Nutrients(calories: 260, protein: 9, carbohydrates: 50, fat: 2),
  source: FoodSource.user,
  isCustom: true,
  servings: [FoodServing(id: 63, description: '1 fatia', quantity: 40)],
);

void main() {
  setUpAll(() => registerFallbackValue(const FoodDraft()));

  group('MyFoodsCubit', () {
    late _MockGetMyFoods getMyFoods;
    late _MockDeleteFood deleteFood;
    late _MockWatchChanges watchChanges;
    late StreamController<void> changes;

    setUp(() {
      getMyFoods = _MockGetMyFoods();
      deleteFood = _MockDeleteFood();
      watchChanges = _MockWatchChanges();
      changes = StreamController<void>.broadcast();

      when(() => watchChanges()).thenAnswer((_) => changes.stream);
      when(() => getMyFoods()).thenAnswer((_) async => [_pao]);
    });

    tearDown(() => changes.close());

    test('carrega e recarrega quando um alimento muda em outra tela', () async {
      final cubit = MyFoodsCubit(getMyFoods, deleteFood, watchChanges);
      await cubit.load();
      expect(cubit.state.foods, [_pao]);

      when(() => getMyFoods()).thenAnswer((_) async => []);
      changes.add(null);
      await pumpEventQueue();

      expect(cubit.state.foods, isEmpty);
      await cubit.close();
    });

    test('exclui e mostra a falha sem tirar da lista', () async {
      when(() => deleteFood(59)).thenThrow(const NotFoundException('Não encontrado.'));
      final cubit = MyFoodsCubit(getMyFoods, deleteFood, watchChanges);
      await cubit.load();

      expect(await cubit.delete(_pao), isFalse);
      expect(cubit.state.actionError, 'Não encontrado.');
      expect(cubit.state.foods, [_pao]);
      expect(cubit.state.status, MyFoodsStatus.success);

      when(() => deleteFood(59)).thenAnswer((_) async {});
      expect(await cubit.delete(_pao), isTrue);
      expect(cubit.state.foods, isEmpty);
      await cubit.close();
    });
  });

  group('FoodEditorCubit', () {
    late _MockSaveFood saveFood;

    setUp(() {
      saveFood = _MockSaveFood();
      when(() => saveFood(any(), foodId: any(named: 'foodId'))).thenAnswer((_) async => _pao);
    });

    test('abre a edição com os valores e as medidas do alimento', () {
      final cubit = FoodEditorCubit(saveFood)..start(food: _pao);

      expect(cubit.state.isEditing, isTrue);
      expect(cubit.state.draft.calories, 260);
      expect(cubit.state.draft.servings.single.description, '1 fatia');
      expect(cubit.state.hasUnsavedChanges, isFalse);
    });

    test('valida nome, calorias e a soma dos macros antes de chamar a API', () async {
      final cubit = FoodEditorCubit(saveFood)
        ..start()
        ..nutrientChanged(FoodEditorCubit.caloriesField, '1000')
        ..nutrientChanged(FoodEditorCubit.proteinField, '60')
        ..nutrientChanged(FoodEditorCubit.carbohydratesField, '50,5');

      await cubit.save();

      expect(cubit.state.fieldError(FoodEditorCubit.nameField), isNotNull);
      expect(cubit.state.fieldError(FoodEditorCubit.caloriesField), isNotNull);
      expect(cubit.state.fieldError(FoodEditorCubit.nutrientsField), isNotNull);
      expect(cubit.state.draft.carbohydrates, 50.5);
      verifyNever(() => saveFood(any(), foodId: any(named: 'foodId')));
    });

    test('medida sem gramas é recusada; linha vazia é ignorada', () async {
      final cubit = FoodEditorCubit(saveFood)
        ..start()
        ..nameChanged('Bolo de cenoura')
        ..nutrientChanged(FoodEditorCubit.caloriesField, '350')
        ..addServing()
        ..addServing()
        ..servingChanged(0, description: '1 fatia');

      await cubit.save();
      expect(cubit.state.fieldError(FoodEditorCubit.servingsField), contains('1 fatia'));

      cubit.servingChanged(0, quantity: '60');
      await cubit.save();

      expect(cubit.state.isSaved, isTrue);
      expect(cubit.state.savedFood, _pao);
      final draft = verify(() => saveFood(captureAny(), foodId: null)).captured.single as FoodDraft;
      expect(draft.servings.first.quantity, 60);
    });

    test('remove a medida certa mesmo no meio da lista', () {
      final cubit = FoodEditorCubit(saveFood)
        ..start()
        ..addServing()
        ..addServing()
        ..addServing()
        ..servingChanged(0, description: 'a')
        ..servingChanged(1, description: 'b')
        ..servingChanged(2, description: 'c')
        ..removeServing(1);

      expect(cubit.state.draft.servings.map((serving) => serving.description), ['a', 'c']);
      expect(cubit.state.draft.servings.map((serving) => serving.localId), [0, 2]);
    });

    test('erros da API vão para os campos', () async {
      when(() => saveFood(any(), foodId: any(named: 'foodId'))).thenThrow(
        const ValidationException(
          'Um ou mais erros de validação ocorreram.',
          errors: {
            'Nutrients': ['Proteína, carboidratos e gorduras somam mais de 100 g a cada 100 g.'],
            'Servings[0].Description': ['Descreva a medida caseira (ex.: 1 fatia).'],
          },
        ),
      );
      final cubit = FoodEditorCubit(saveFood)
        ..start()
        ..nameChanged('Pasta');

      await cubit.save();

      expect(cubit.state.fieldError(FoodEditorCubit.nutrientsField), isNotNull);
      expect(cubit.state.fieldError(FoodEditorCubit.servingsField), isNotNull);
      expect(cubit.state.saveError, isNull);
      expect(cubit.state.isSaving, isFalse);
    });
  });
}
