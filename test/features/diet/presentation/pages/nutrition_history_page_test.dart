import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/features/diet/domain/entities/nutrients.dart';
import 'package:tafortin/features/diet/domain/entities/nutrition_history.dart';
import 'package:tafortin/features/diet/domain/entities/nutrition_targets.dart';
import 'package:tafortin/features/diet/presentation/cubits/nutrition_history_cubit.dart';
import 'package:tafortin/features/diet/presentation/cubits/nutrition_history_state.dart';
import 'package:tafortin/features/diet/presentation/pages/nutrition_history_page.dart';
import 'package:tafortin/features/diet/presentation/widgets/calorie_history_chart.dart';

class _MockHistoryCubit extends MockCubit<NutritionHistoryState> implements NutritionHistoryCubit {}

final _history = NutritionHistory(
  from: DateTime(2026, 11, 24),
  to: DateTime(2026, 11, 30),
  targets: const NutritionTargets(
    calories: 3010,
    protein: 160,
    carbohydrates: 404,
    fat: 84,
    water: 2800,
  ),
  days: [
    for (var day = 24; day <= 30; day++)
      NutritionHistoryDay(
        date: DateTime(2026, 11, day),
        consumed: day >= 29
            ? Nutrients(calories: day == 29 ? 2900 : 3100, protein: 150)
            : Nutrients.zero,
        logCount: day >= 29 ? 4 : 0,
        water: day == 30 ? 2000 : 0,
      ),
  ],
  average: const Nutrients(calories: 3000, protein: 150),
  averageWater: 2000,
  loggedDays: 2,
  daysWithinCalorieTarget: 2,
);

void main() {
  late _MockHistoryCubit cubit;

  setUp(() => cubit = _MockHistoryCubit());

  Future<void> pumpPage(WidgetTester tester, NutritionHistoryState state) async {
    when(() => cubit.state).thenReturn(state);
    tester.view
      ..physicalSize = const Size(1080, 4000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(useMaterial3: true),
        home: BlocProvider<NutritionHistoryCubit>.value(
          value: cubit,
          child: const NutritionHistoryPage(),
        ),
      ),
    );
  }

  testWidgets('mostra médias, gráfico e a lista de dias', (tester) async {
    await pumpPage(
      tester,
      NutritionHistoryState(status: NutritionHistoryStatus.success, history: _history),
    );

    expect(find.text('3.000 kcal'), findsOneWidget);
    expect(find.text('2 de 2'), findsOneWidget);
    expect(find.text('2.000 ml'), findsOneWidget);
    expect(find.text('meta 2.800 ml'), findsOneWidget);
    expect(find.byType(CalorieHistoryChart), findsOneWidget);
    expect(find.text('Meta 3.010'), findsOneWidget);
    expect(find.text('3.100 kcal'), findsOneWidget);
    expect(find.text('Sem registro'), findsNWidgets(5));
  });

  testWidgets('troca o período', (tester) async {
    await pumpPage(
      tester,
      NutritionHistoryState(status: NutritionHistoryStatus.success, history: _history),
    );

    await tester.tap(find.text('30 dias'));
    verify(() => cubit.rangeChanged(HistoryRange.month)).called(1);
  });
}
