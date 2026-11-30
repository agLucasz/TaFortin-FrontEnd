import '../repositories/diet_repository.dart';

/// Emite sempre que o plano alimentar é criado, alterado ou excluído.
class WatchDietChangesUseCase {
  const WatchDietChangesUseCase(this._repository);

  final DietRepository _repository;

  Stream<void> call() => _repository.changes;
}
