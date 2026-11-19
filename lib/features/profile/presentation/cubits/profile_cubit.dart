import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/usecases/get_my_profile_usecase.dart';
import '../../domain/usecases/watch_profile_changes_usecase.dart';
import 'profile_state.dart';

/// Resumo do cadastro na aba Perfil. Recarrega sozinho quando o cadastro é
/// criado ou alterado.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._getMyProfile, WatchProfileChangesUseCase watchChanges)
    : super(const ProfileState()) {
    _changesSubscription = watchChanges().listen((_) => load());
  }

  final GetMyProfileUseCase _getMyProfile;
  late final StreamSubscription<void> _changesSubscription;

  Future<void> load() async {
    if (state.isLoading) {
      return;
    }

    emit(state.copyWith(status: ProfileStatus.loading, errorMessage: () => null));

    try {
      final profile = await _getMyProfile();
      emit(state.copyWith(status: ProfileStatus.success, hasLoaded: true, profile: () => profile));
    } on AppException catch (exception) {
      emit(state.copyWith(status: ProfileStatus.failure, errorMessage: () => exception.message));
    } on Object {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: () => 'Não foi possível carregar seu cadastro.',
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _changesSubscription.cancel();
    return super.close();
  }
}
