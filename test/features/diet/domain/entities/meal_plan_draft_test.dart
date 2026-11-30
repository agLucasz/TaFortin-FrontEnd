import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/features/diet/domain/entities/meal_plan.dart';
import 'package:tafortin/features/diet/domain/entities/meal_plan_draft.dart';
import 'package:tafortin/features/diet/domain/entities/meal_type.dart';
import 'package:tafortin/features/diet/domain/entities/nutrients.dart';
import 'package:tafortin/features/diet/domain/entities/nutrition_targets.dart';

void main() {
  test('converte o plano em rascunho recalculando os valores por 100 g', () {
    const plan = MealPlan(
      id: 1,
      name: 'Dieta',
      targets: NutritionTargets(calories: 2500, protein: 150, carbohydrates: 300, fat: 70),
      meals: [
        PlannedMeal(
          id: 1,
          mealType: MealType.lunch,
          time: Duration(hours: 12),
          items: [
            MealPlanItem(
              id: 1,
              foodId: 18,
              foodName: 'Peito de frango grelhado',
              quantity: 150,
              nutrients: Nutrients(calories: 238.5, protein: 48, carbohydrates: 0, fat: 3.75),
            ),
          ],
        ),
      ],
    );

    final draft = MealPlanDraft.fromPlan(plan);
    final item = draft.meals.single.items.single;

    expect(draft.name, 'Dieta');
    expect(draft.targets, plan.targets);
    expect(item.per100g, const Nutrients(calories: 159, protein: 32, carbohydrates: 0, fat: 2.5));

    final doubled = item.withQuantity(300);
    expect(doubled.nutrients.calories, closeTo(477, 0.001));
    expect(doubled.nutrients.protein, closeTo(96, 0.001));
  });

  test('mantém as refeições na ordem do dia e lista as que faltam', () {
    final draft = const MealPlanDraft().copyWith(
      meals: const [
        MealDraft(mealType: MealType.dinner),
        MealDraft(mealType: MealType.breakfast),
      ],
    );

    expect(draft.meals.map((meal) => meal.mealType), [MealType.breakfast, MealType.dinner]);
    expect(draft.availableMealTypes, [
      MealType.morningSnack,
      MealType.lunch,
      MealType.afternoonSnack,
      MealType.supper,
    ]);
  });

  test('limita a porção ao máximo aceito pela API', () {
    const item = MealItemDraft(
      foodId: 1,
      foodName: 'Arroz',
      quantity: 100,
      per100g: Nutrients.zero,
    );

    expect(item.withQuantity(99999).quantity, MealItemDraft.maxQuantity);
  });
}
