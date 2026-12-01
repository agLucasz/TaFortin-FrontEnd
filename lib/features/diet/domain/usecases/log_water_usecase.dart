import '../repositories/diet_repository.dart';

class LogWaterUseCase {
  const LogWaterUseCase(this._repository);

  final DietRepository _repository;

  /// [amount] em ml.
  Future<void> call({required DateTime date, required int amount}) {
    return _repository.logWater(date: date, amount: amount);
  }
}
