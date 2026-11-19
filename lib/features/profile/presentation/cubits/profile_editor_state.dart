import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/profile_draft.dart';

enum ProfileEditorStatus { loading, ready, failure }

enum ZipCodeLookupStatus { idle, searching, found, notFound, failed }

/// Campos do formulário, com as chaves que a API usa nos erros de validação.
enum ProfileField {
  document({'document'}),
  phoneNumber({'phonenumber'}),
  birthDate({'birthdate'}),
  height({'height'}),
  weight({'currentweight'}),
  // Cidade e estado vêm do CEP; os erros deles aparecem no CEP.
  zipCode({'zipcode', 'city', 'state'}),
  address({'address'}),
  neighborhood({'neighborhood'}),
  gender({'gender'}),
  activityLevel({'activitylevel'}),
  goal({'goal'});

  const ProfileField(this.apiKeys);

  final Set<String> apiKeys;

  static ProfileField? fromApiKey(String key) {
    final normalized = key.toLowerCase();
    return values.where((field) => field.apiKeys.contains(normalized)).firstOrNull;
  }
}

class ProfileEditorState extends Equatable {
  const ProfileEditorState({
    this.status = ProfileEditorStatus.loading,
    this.isNew = true,
    this.initialDraft = const ProfileDraft(),
    this.draft = const ProfileDraft(),
    this.errorMessage,
    this.isSaving = false,
    this.isSaved = false,
    this.fieldErrors = const {},
    this.saveError,
    this.zipCodeLookup = ZipCodeLookupStatus.idle,
    this.zipCodeLookupError,
    this.autofillCount = 0,
  });

  final ProfileEditorStatus status;

  /// O usuário ainda não tem cadastro: salvar cria em vez de atualizar.
  final bool isNew;

  /// Rascunho como foi carregado, para saber se há alterações não salvas.
  final ProfileDraft initialDraft;
  final ProfileDraft draft;

  /// Falha ao abrir o editor.
  final String? errorMessage;
  final bool isSaving;
  final bool isSaved;

  /// Erros por campo, da validação local ou da API.
  final Map<ProfileField, String> fieldErrors;

  /// Falha ao salvar que não pertence a um campo.
  final String? saveError;

  final ZipCodeLookupStatus zipCodeLookup;

  /// Falha de rede ou do ViaCEP ao buscar o CEP.
  final String? zipCodeLookupError;

  /// Aumenta quando o CEP preenche endereço ou bairro, para a tela atualizar
  /// os campos de texto.
  final int autofillCount;

  bool get hasUnsavedChanges => !isSaved && draft != initialDraft;

  String? fieldError(ProfileField field) => fieldErrors[field];

  ProfileEditorState copyWith({
    ProfileEditorStatus? status,
    bool? isNew,
    ProfileDraft? initialDraft,
    ProfileDraft? draft,
    ValueGetter<String?>? errorMessage,
    bool? isSaving,
    bool? isSaved,
    Map<ProfileField, String>? fieldErrors,
    ValueGetter<String?>? saveError,
    ZipCodeLookupStatus? zipCodeLookup,
    ValueGetter<String?>? zipCodeLookupError,
    int? autofillCount,
  }) {
    return ProfileEditorState(
      status: status ?? this.status,
      isNew: isNew ?? this.isNew,
      initialDraft: initialDraft ?? this.initialDraft,
      draft: draft ?? this.draft,
      errorMessage: errorMessage == null ? this.errorMessage : errorMessage(),
      isSaving: isSaving ?? this.isSaving,
      isSaved: isSaved ?? this.isSaved,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      saveError: saveError == null ? this.saveError : saveError(),
      zipCodeLookup: zipCodeLookup ?? this.zipCodeLookup,
      zipCodeLookupError: zipCodeLookupError == null
          ? this.zipCodeLookupError
          : zipCodeLookupError(),
      autofillCount: autofillCount ?? this.autofillCount,
    );
  }

  @override
  List<Object?> get props => [
    status,
    isNew,
    initialDraft,
    draft,
    errorMessage,
    isSaving,
    isSaved,
    fieldErrors,
    saveError,
    zipCodeLookup,
    zipCodeLookupError,
    autofillCount,
  ];
}
