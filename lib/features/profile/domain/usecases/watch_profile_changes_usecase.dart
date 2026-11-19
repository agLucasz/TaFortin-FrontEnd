import '../repositories/user_profile_repository.dart';

/// Emite sempre que o cadastro é criado ou alterado.
class WatchProfileChangesUseCase {
  const WatchProfileChangesUseCase(this._repository);

  final UserProfileRepository _repository;

  Stream<void> call() => _repository.changes;
}
