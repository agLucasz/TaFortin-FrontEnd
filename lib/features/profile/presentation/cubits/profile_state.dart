import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/user_profile.dart';

enum ProfileStatus { initial, loading, success, failure }

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.hasLoaded = false,
    this.profile,
    this.errorMessage,
  });

  final ProfileStatus status;

  /// Já carregou ao menos uma vez; o [profile] é mantido durante
  /// recarregamentos e falhas para não esvaziar a tela.
  final bool hasLoaded;

  /// `null` enquanto o usuário não completar o cadastro.
  final UserProfile? profile;

  /// Falha ao carregar o cadastro.
  final String? errorMessage;

  bool get isLoading => status == ProfileStatus.loading;

  bool get isIncomplete => hasLoaded && profile == null;

  ProfileState copyWith({
    ProfileStatus? status,
    bool? hasLoaded,
    ValueGetter<UserProfile?>? profile,
    ValueGetter<String?>? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      profile: profile == null ? this.profile : profile(),
      errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
    );
  }

  @override
  List<Object?> get props => [status, hasLoaded, profile, errorMessage];
}
