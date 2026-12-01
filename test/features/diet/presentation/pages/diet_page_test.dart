import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/features/diet/domain/entities/daily_nutrition.dart';
import 'package:tafortin/features/diet/domain/entities/meal_plan.dart';
import 'package:tafortin/features/diet/domain/entities/meal_type.dart';
import 'package:tafortin/features/diet/domain/entities/nutrients.dart';
import 'package:tafortin/features/diet/domain/entities/nutrition_targets.dart';
import 'package:tafortin/features/diet/presentation/cubits/diet_cubit.dart';
import 'package:tafortin/features/diet/presentation/cubits/diet_state.dart';
import 'package:tafortin/features/diet/presentation/pages/diet_page.dart';

class _MockDietCubit extends MockCubit<DietState> implements DietCubit {}

final _today = DateTime(2026, 11, 30);

const _lunch = DailyMeal(
  mealType: MealType.lunch,
  time: Duration(hours: 12, minutes: 30),
  plannedItems: [
    MealPlanItem(
      id: 3,
      foodId: 1,
      foodName: 'Arroz branco cozido',
      quantity: 200,
      nutrients: Nutrients(calories: 256, protein: 5, carbohydrates: 56.2, fat: 0.4),
    ),
  ],
  plannedNutrients: Nutrients(calories: 256, protein: 5, carbohydrates: 56.2, fat: 0.4),
);

final _breakfast = DailyMeal(
  mealType: MealType.breakfast,
  logs: [
    FoodLog(
      id: 1,
      foodId: 8,
      foodName: 'Pão francês',
      mealType: MealType.breakfast,
      quantity: 50,
      date: _today,
      nutrients: const Nutrients(calories: 150, protein: 4, carbohydrates: 29.3, fat: 1.6),
    ),
  ],
  consumedNutrients: const Nutrients(calories: 150, protein: 4, carbohydrates: 29.3, fat: 1.6),
);

DietState _state({bool hasMealPlan = true}) => DietState(
  date: _today,
  today: _today,
  status: DietStatus.success,
  daily: DailyNutrition(
    date: _today,
    hasMealPlan: hasMealPlan,
    targets: const NutritionTargets(
      calories: 3010,
      protein: 160,
      carbohydrates: 404,
      fat: 84,
      water: 2800,
    ),
    consumed: const Nutrients(calories: 150, protein: 4, carbohydrates: 29.3, fat: 1.6),
    water: const DailyWater(consumed: 500, target: 2800, logs: [WaterLog(id: 1, amount: 500)]),
    meals: [_breakfast, if (hasMealPlan) _lunch],
  ),
);

void main() {
  late _MockDietCubit cubit;

  setUp(() {
    cubit = _MockDietCubit();
    when(() => cubit.logWater(any())).thenAnswer((_) async => true);
    when(() => cubit.undoLastWater()).thenAnswer((_) async => true);
    when(() => cubit.load()).thenAnswer((_) async {});
  });

  setUpAll(() => registerFallbackValue(_lunch));

  Future<void> pumpPage(WidgetTester tester, DietState state) async {
    when(() => cubit.state).thenReturn(state);
    tester.view
      ..physicalSize = const Size(1080, 4000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(useMaterial3: true),
        home: BlocProvider<DietCubit>.value(value: cubit, child: const DietPage()),
      ),
    );
  }

  testWidgets('mostra metas, água e as refeições do dia', (tester) async {
    await pumpPage(tester, _state());

    expect(find.text('Hoje'), findsOneWidget);
    expect(find.text('de 3.010 kcal'), findsOneWidget);
    expect(find.text('Restam 2.860'), findsOneWidget);
    expect(find.text('500 ml de 2,8 L', findRichText: true), findsOneWidget);
    expect(find.text('Café da manhã'), findsOneWidget);
    expect(find.text('Pão francês'), findsOneWidget);
    expect(find.text('Almoço'), findsOneWidget);
    expect(find.text('200 g · 256 kcal · planejado'), findsOneWidget);
    // Com plano, não oferece criar outro.
    expect(find.text('Monte seu plano alimentar'), findsNothing);
  });

  testWidgets('registra água e a refeição como planejada', (tester) async {
    when(() => cubit.logPlannedMeal(any())).thenAnswer((_) async => true);
    await pumpPage(tester, _state());

    await tester.tap(find.text('+300'));
    verify(() => cubit.logWater(300)).called(1);

    await tester.tap(find.text('Desfazer 500 ml'));
    verify(() => cubit.undoLastWater()).called(1);

    await tester.tap(find.text('Comi como planejado'));
    verify(() => cubit.logPlannedMeal(_lunch)).called(1);
  });

  testWidgets('sem plano convida a montar um', (tester) async {
    await pumpPage(tester, _state(hasMealPlan: false));

    expect(find.text('Monte seu plano alimentar'), findsOneWidget);
    expect(find.text('Criar plano'), findsOneWidget);
  });
}
