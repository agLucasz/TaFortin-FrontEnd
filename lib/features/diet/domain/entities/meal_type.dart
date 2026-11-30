/// Espelha `TaFortin.Domain.Enums.MealType` (a API serializa enums como
/// número). A ordem dos valores é a ordem das refeições no dia.
enum MealType {
  breakfast(1, 'Café da manhã', Duration(hours: 7)),
  morningSnack(2, 'Lanche da manhã', Duration(hours: 10)),
  lunch(3, 'Almoço', Duration(hours: 12, minutes: 30)),
  afternoonSnack(4, 'Lanche da tarde', Duration(hours: 16)),
  dinner(5, 'Jantar', Duration(hours: 19, minutes: 30)),
  supper(6, 'Ceia', Duration(hours: 22));

  const MealType(this.apiValue, this.label, this.defaultTime);

  final int apiValue;
  final String label;

  /// Horário sugerido ao adicionar a refeição no plano.
  final Duration defaultTime;

  static MealType? fromApi(int? value) =>
      values.where((item) => item.apiValue == value).firstOrNull;
}
