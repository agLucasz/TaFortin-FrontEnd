import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/masks.dart';
import '../../domain/entities/profile_draft.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/profile_rules.dart';
import '../../domain/usecases/find_address_by_zip_code_usecase.dart';
import '../../domain/usecases/get_my_profile_usecase.dart';
import '../../domain/usecases/save_profile_usecase.dart';
import 'profile_editor_state.dart';

/// Cadastro completo do usuário: dados pessoais, corpo, objetivo, nível de
/// atividade e endereço. O CEP preenche cidade, estado, bairro e rua.
class ProfileEditorCubit extends Cubit<ProfileEditorState> {
  ProfileEditorCubit(
    this._getMyProfile,
    this._saveProfile,
    this._findAddress, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const ProfileEditorState());

  static const _loadErrorMessage = 'Não foi possível abrir seu cadastro.';

  final GetMyProfileUseCase _getMyProfile;
  final SaveProfileUseCase _saveProfile;
  final FindAddressByZipCodeUseCase _findAddress;
  final DateTime Function() _now;

  /// Rua preenchida pelo último CEP: só é trocada por outro CEP se o usuário
  /// não tiver mexido nela.
  String? _autofilledStreet;

  Future<void> load() async {
    emit(state.copyWith(status: ProfileEditorStatus.loading, errorMessage: () => null));

    try {
      final profile = await _getMyProfile();
      final draft = profile == null ? const ProfileDraft() : ProfileDraft.fromProfile(profile);

      emit(
        state.copyWith(
          status: ProfileEditorStatus.ready,
          isNew: profile == null,
          initialDraft: draft,
          draft: draft,
          zipCodeLookup: draft.hasCityAndState
              ? ZipCodeLookupStatus.found
              : ZipCodeLookupStatus.idle,
        ),
      );
    } on AppException catch (exception) {
      emit(
        state.copyWith(status: ProfileEditorStatus.failure, errorMessage: () => exception.message),
      );
    } on Object {
      emit(
        state.copyWith(status: ProfileEditorStatus.failure, errorMessage: () => _loadErrorMessage),
      );
    }
  }

  Future<void> retry() => load();

  void documentChanged(String value) {
    _change(ProfileField.document, state.draft.copyWith(document: Masks.digits(value)));
  }

  void phoneNumberChanged(String value) {
    _change(ProfileField.phoneNumber, state.draft.copyWith(phoneNumber: Masks.digits(value)));
  }

  void birthDateChanged(String value) {
    _change(ProfileField.birthDate, state.draft.copyWith(birthDate: Masks.digits(value)));
  }

  void heightChanged(String value) {
    _change(ProfileField.height, state.draft.copyWith(height: value));
  }

  void weightChanged(String value) {
    _change(ProfileField.weight, state.draft.copyWith(weight: value));
  }

  void addressChanged(String value) {
    _change(ProfileField.address, state.draft.copyWith(address: value));
  }

  void neighborhoodChanged(String value) {
    _change(ProfileField.neighborhood, state.draft.copyWith(neighborhood: value));
  }

  void genderSelected(Gender gender) {
    _change(ProfileField.gender, state.draft.copyWith(gender: gender));
  }

  void activityLevelSelected(ActivityLevel level) {
    _change(ProfileField.activityLevel, state.draft.copyWith(activityLevel: level));
  }

  void goalSelected(FitnessGoal goal) {
    _change(ProfileField.goal, state.draft.copyWith(goal: goal));
  }

  /// Ao completar os 8 dígitos, busca o endereço. Cidade e estado só valem
  /// para o CEP que os trouxe.
  Future<void> zipCodeChanged(String value) async {
    final zipCode = Masks.digits(value);
    if (zipCode == state.draft.zipCode) {
      return;
    }

    emit(
      state.copyWith(
        draft: state.draft.copyWith(zipCode: zipCode, city: '', state: ''),
        fieldErrors: _withoutError(ProfileField.zipCode),
        zipCodeLookup: ZipCodeLookupStatus.idle,
        zipCodeLookupError: () => null,
      ),
    );

    if (zipCode.length == Masks.zipCodeLength) {
      await _lookUpZipCode(zipCode);
    }
  }

  Future<void> retryZipCodeLookup() async {
    final zipCode = state.draft.zipCode;
    if (zipCode.length == Masks.zipCodeLength &&
        state.zipCodeLookup != ZipCodeLookupStatus.searching) {
      await _lookUpZipCode(zipCode);
    }
  }

  Future<void> save() async {
    if (state.isSaving || state.status != ProfileEditorStatus.ready) {
      return;
    }

    final fieldErrors = _validate(state.draft);
    if (fieldErrors.isNotEmpty) {
      emit(state.copyWith(fieldErrors: fieldErrors, saveError: () => null));
      return;
    }

    emit(state.copyWith(isSaving: true, fieldErrors: const {}, saveError: () => null));

    try {
      await _saveProfile(state.draft, isNew: state.isNew);
      emit(state.copyWith(isSaving: false, isSaved: true));
    } on ValidationException catch (exception) {
      _emitValidationErrors(exception);
    } on AppException catch (exception) {
      emit(state.copyWith(isSaving: false, saveError: () => exception.message));
    } on Object {
      emit(
        state.copyWith(
          isSaving: false,
          saveError: () => 'Ocorreu um erro inesperado. Tente novamente.',
        ),
      );
    }
  }

  Future<void> _lookUpZipCode(String zipCode) async {
    emit(
      state.copyWith(zipCodeLookup: ZipCodeLookupStatus.searching, zipCodeLookupError: () => null),
    );

    try {
      final address = await _findAddress(zipCode);
      // O usuário pode ter mudado o CEP enquanto a busca acontecia.
      if (isClosed || state.draft.zipCode != zipCode) {
        return;
      }

      if (address == null) {
        emit(
          state.copyWith(
            zipCodeLookup: ZipCodeLookupStatus.notFound,
            fieldErrors: {...state.fieldErrors, ProfileField.zipCode: _zipCodeNotFound},
          ),
        );
        return;
      }

      final draft = state.draft;
      final fillStreet =
          address.street.isNotEmpty &&
          (draft.address.trim().isEmpty || draft.address == _autofilledStreet);
      // A API recusa um bairro diferente do que o CEP indica.
      final fillNeighborhood = address.neighborhood.isNotEmpty;
      if (fillStreet) {
        _autofilledStreet = address.street;
      }

      final fieldErrors = Map.of(state.fieldErrors)..remove(ProfileField.zipCode);
      if (fillStreet) {
        fieldErrors.remove(ProfileField.address);
      }
      if (fillNeighborhood) {
        fieldErrors.remove(ProfileField.neighborhood);
      }

      emit(
        state.copyWith(
          draft: draft.copyWith(
            city: address.city,
            state: address.state,
            address: fillStreet ? address.street : null,
            neighborhood: fillNeighborhood ? address.neighborhood : null,
          ),
          fieldErrors: fieldErrors,
          zipCodeLookup: ZipCodeLookupStatus.found,
          autofillCount: fillStreet || fillNeighborhood
              ? state.autofillCount + 1
              : state.autofillCount,
        ),
      );
    } on AppException catch (exception) {
      if (isClosed || state.draft.zipCode != zipCode) {
        return;
      }
      emit(
        state.copyWith(
          zipCodeLookup: ZipCodeLookupStatus.failed,
          zipCodeLookupError: () => exception.message,
        ),
      );
    }
  }

  static const _zipCodeNotFound = 'CEP não encontrado.';

  Map<ProfileField, String> _validate(ProfileDraft draft) {
    return {
      ProfileField.document: ?ProfileRules.document(draft.document),
      ProfileField.phoneNumber: ?ProfileRules.phone(draft.phoneNumber),
      ProfileField.birthDate: ?ProfileRules.birthDate(
        draft.birthDate,
        draft.parsedBirthDate,
        today: _now(),
      ),
      ProfileField.gender: ?ProfileRules.choice(draft.gender),
      ProfileField.height: ?ProfileRules.height(draft.height),
      ProfileField.weight: ?ProfileRules.weight(draft.weight),
      ProfileField.goal: ?ProfileRules.choice(draft.goal),
      ProfileField.activityLevel: ?ProfileRules.choice(draft.activityLevel),
      ProfileField.zipCode: ?_zipCodeError(draft),
      ProfileField.address: ?ProfileRules.address(draft.address),
      ProfileField.neighborhood: ?ProfileRules.neighborhood(draft.neighborhood),
    };
  }

  String? _zipCodeError(ProfileDraft draft) {
    final formatError = ProfileRules.zipCode(draft.zipCode);
    if (formatError != null) {
      return formatError;
    }

    return switch (state.zipCodeLookup) {
      ZipCodeLookupStatus.searching => 'Aguarde a busca do CEP.',
      ZipCodeLookupStatus.notFound => _zipCodeNotFound,
      _ when !draft.hasCityAndState => 'Não foi possível confirmar o CEP. Busque de novo.',
      _ => null,
    };
  }

  /// Erros com campo vão para o campo; os demais (como "este usuário já
  /// possui um perfil") aparecem como mensagem geral.
  void _emitValidationErrors(ValidationException exception) {
    final fieldErrors = <ProfileField, String>{};
    final otherErrors = <String>[];

    for (final MapEntry(:key, :value) in exception.errors.entries) {
      final field = ProfileField.fromApiKey(key);
      if (field == null) {
        otherErrors.addAll(value);
      } else {
        fieldErrors[field] = [?fieldErrors[field], ...value].join('\n');
      }
    }

    final hasAnyError = fieldErrors.isNotEmpty || otherErrors.isNotEmpty;

    emit(
      state.copyWith(
        isSaving: false,
        fieldErrors: fieldErrors,
        saveError: () => hasAnyError
            ? (otherErrors.isEmpty ? null : otherErrors.toSet().join('\n'))
            : exception.message,
      ),
    );
  }

  void _change(ProfileField field, ProfileDraft draft) {
    emit(state.copyWith(draft: draft, fieldErrors: _withoutError(field)));
  }

  Map<ProfileField, String> _withoutError(ProfileField field) {
    if (!state.fieldErrors.containsKey(field)) {
      return state.fieldErrors;
    }
    return Map.of(state.fieldErrors)..remove(field);
  }
}
