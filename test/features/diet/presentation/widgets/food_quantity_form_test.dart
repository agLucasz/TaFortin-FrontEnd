import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tafortin/features/diet/domain/entities/food.dart';
import 'package:tafortin/features/diet/domain/entities/nutrients.dart';
import 'package:tafortin/features/diet/presentation/widgets/food_quantity_form.dart';

const _paoFrances = Nutrients(calories: 300, protein: 8, carbohydrates: 58.6, fat: 3.1);

void main() {
  Future<List<double>> pumpForm(
    WidgetTester tester, {
    List<FoodServing> servings = const [],
    double? initialQuantity,
  }) async {
    final confirmed = <double>[];
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(useMaterial3: true),
        home: Scaffold(
          body: SingleChildScrollView(
            child: FoodQuantityForm(
              foodName: 'Pão francês',
              per100g: _paoFrances,
              servings: servings,
              initialQuantity: initialQuantity,
              confirmLabel: 'Adicionar',
              onConfirm: confirmed.add,
            ),
          ),
        ),
      ),
    );
    return confirmed;
  }

  testWidgets('com medida caseira começa em 1 unidade e confirma em gramas', (tester) async {
    final confirmed = await pumpForm(
      tester,
      servings: const [FoodServing(description: '1 unidade', quantity: 50)],
    );

    expect(find.text('150 kcal'), findsOneWidget);

    await tester.tap(find.text('2×'));
    await tester.pump();
    expect(find.text('300 kcal'), findsOneWidget);
    expect(find.text('= 100 g'), findsOneWidget);

    await tester.tap(find.text('Adicionar'));
    expect(confirmed, [100]);
  });

  testWidgets('trocar para gramas mantém a porção', (tester) async {
    final confirmed = await pumpForm(
      tester,
      servings: const [FoodServing(description: '1 unidade', quantity: 50)],
    );

    await tester.tap(find.text('3×'));
    await tester.pump();
    await tester.tap(find.text('Gramas'));
    await tester.pump();

    expect(find.widgetWithText(TextField, '150'), findsOneWidget);
    await tester.tap(find.text('Adicionar'));
    expect(confirmed, [150]);
  });

  testWidgets('edição começa em gramas e bloqueia porções acima de 5 kg', (tester) async {
    final confirmed = await pumpForm(tester, initialQuantity: 80);

    expect(find.widgetWithText(TextField, '80'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '6000');
    await tester.pump();

    expect(find.textContaining('No máximo'), findsOneWidget);
    await tester.tap(find.text('Adicionar'));
    expect(confirmed, isEmpty);
  });
}
