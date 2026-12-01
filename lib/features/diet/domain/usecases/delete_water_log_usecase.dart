import '../repositories/diet_repository.dart';

class DeleteWaterLogUseCase {
  const DeleteWaterLogUseCase(this._repository);

  final DietRepository _repository;

  Future<void> call(int waterLogId) => _repository.deleteWaterLog(waterLogId);
}
