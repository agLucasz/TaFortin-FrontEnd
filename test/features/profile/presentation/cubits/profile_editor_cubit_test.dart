import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/features/profile/domain/entities/profile_draft.dart';
import 'package:tafortin/features/profile/domain/entities/user_profile.dart';
import 'package:tafortin/features/profile/domain/entities/zip_code_address.dart';
import 'package:tafortin/features/profile/domain/usecases/find_address_by_zip_code_usecase.dart';
import 'package:tafortin/features/profile/domain/usecases/get_my_profile_usecase.dart';
import 'package:tafortin/features/profile/domain/usecases/save_profile_usecase.dart';
import 'package:tafortin/features/profile/presentation/cubits/profile_editor_cubit.dart';
import 'package:tafortin/features/profile/presentation/cubits/profile_editor_state.dart';

class _MockGetMyProfile extends Mock implements GetMyProfileUseCase {}

class _MockSaveProfile extends Mock implements SaveProfileUseCase {}

class _MockFindAddress extends Mock implements FindAddressByZipCodeUseCase {}

const _paulista = ZipCodeAddress(
  zipCode: '01310100',
  street: 'Avenida Paulista',
  neighborhood: 'Bela Vista',
  city: 'São Paulo',
  state: 'SP',
);

final _profile = UserProfile(
  id: 3,
  document: '52998224725',
  phoneNumber: '11987654321',
  birthDate: DateTime(1995, 4, 12),
  height: 178,
  weight: 82,
  zipCode: '01310100',
  address: 'Avenida Paulista, 1000',
  neighborhood: 'Bela Vista',
  city: 'São Paulo',
  state: 'SP',
  gender: Gender.male,
  activityLevel: ActivityLevel.moderatelyActive,
  goal: FitnessGoal.gainMuscle,
);

void main() {
  late _MockGetMyProfile getMyProfile;
  late _MockSaveProfile saveProfile;
  late _MockFindAddress findAddress;

  setUpAll(() => registerFallbackValue(const ProfileDraft()));

  setUp(() {
    getMyProfile = _MockGetMyProfile();
    saveProfile = _MockSaveProfile();
    findAddress = _MockFindAddress();

    when(() => getMyProfile()).thenAnswer((_) async => null);
    when(() => findAddress('01310100')).thenAnswer((_) async => _paulista);
    when(() => saveProfile(any(), isNew: any(named: 'isNew'))).thenAnswer((_) async => _profile);
  });

  ProfileEditorCubit build() {
    return ProfileEditorCubit(
      getMyProfile,
      saveProfile,
      findAddress,
      now: () => DateTime(2026, 11, 2),
    );
  }

  Future<ProfileEditorCubit> loaded() async {
    final cubit = build();
    await cubit.load();
    return cubit;
  }

  /// Preenche tudo, menos o CEP.
  void fillValidFields(ProfileEditorCubit cubit) {
    cubit
      ..documentChanged('529.982.247-25')
      ..phoneNumberChanged('(11) 98765-4321')
      ..birthDateChanged('12/04/1995')
      ..genderSelected(Gender.female)
      ..heightChanged('165')
      ..weightChanged('60')
      ..goalSelected(FitnessGoal.loseWeight)
      ..activityLevelSelected(ActivityLevel.lightlyActive);
  }

  test('sem cadastro, abre um formulário vazio para criar', () async {
    final cubit = await loaded();

    expect(cubit.state.status, ProfileEditorStatus.ready);
    expect(cubit.state.isNew, isTrue);
    expect(cubit.state.draft, const ProfileDraft());
    expect(cubit.state.hasUnsavedChanges, isFalse);
  });

  test('com cadastro, abre preenchido e com o CEP já confirmado', () async {
    when(() => getMyProfile()).thenAnswer((_) async => _profile);

    final cubit = await loaded();

    expect(cubit.state.isNew, isFalse);
    expect(cubit.state.draft, ProfileDraft.fromProfile(_profile));
    expect(cubit.state.zipCodeLookup, ZipCodeLookupStatus.found);
  });

  test('mostra a falha ao abrir e tenta de novo', () async {
    when(() => getMyProfile()).thenThrow(const NetworkException('Sem conexão.'));

    final cubit = await loaded();
    expect(cubit.state.status, ProfileEditorStatus.failure);
    expect(cubit.state.errorMessage, 'Sem conexão.');

    when(() => getMyProfile()).thenAnswer((_) async => null);
    await cubit.retry();

    expect(cubit.state.status, ProfileEditorStatus.ready);
  });

  test('guarda só os dígitos dos campos com máscara', () async {
    final cubit = await loaded()
      ..documentChanged('529.982.247-25')
      ..phoneNumberChanged('(11) 98765-4321')
      ..birthDateChanged('12/04/1995');

    expect(cubit.state.draft.document, '52998224725');
    expect(cubit.state.draft.phoneNumber, '11987654321');
    expect(cubit.state.draft.birthDate, '12041995');
    expect(cubit.state.hasUnsavedChanges, isTrue);
  });

  test('o CEP completo preenche cidade, estado, rua e bairro', () async {
    final cubit = await loaded();

    await cubit.zipCodeChanged('01310-100');

    final draft = cubit.state.draft;
    expect(cubit.state.zipCodeLookup, ZipCodeLookupStatus.found);
    expect(draft.city, 'São Paulo');
    expect(draft.state, 'SP');
    expect(draft.address, 'Avenida Paulista');
    expect(draft.neighborhood, 'Bela Vista');
    expect(cubit.state.autofillCount, 1);
  });

  test('não sobrescreve a rua que o usuário digitou', () async {
    final cubit = await loaded()
      ..addressChanged('Rua da Consolação, 50');

    await cubit.zipCodeChanged('01310100');

    expect(cubit.state.draft.address, 'Rua da Consolação, 50');
    expect(cubit.state.draft.neighborhood, 'Bela Vista');
  });

  test('mudar o CEP descarta cidade e estado do anterior', () async {
    final cubit = await loaded();
    await cubit.zipCodeChanged('01310100');

    await cubit.zipCodeChanged('0131');

    expect(cubit.state.draft.city, isEmpty);
    expect(cubit.state.draft.state, isEmpty);
    expect(cubit.state.zipCodeLookup, ZipCodeLookupStatus.idle);
  });

  test('ignora a resposta de um CEP que já foi trocado', () async {
    final pending = Completer<ZipCodeAddress?>();
    when(() => findAddress('01310100')).thenAnswer((_) => pending.future);

    final cubit = await loaded();
    final lookup = cubit.zipCodeChanged('01310100');
    await cubit.zipCodeChanged('0131010');
    pending.complete(_paulista);
    await lookup;

    expect(cubit.state.draft.zipCode, '0131010');
    expect(cubit.state.draft.city, isEmpty);
  });

  test('CEP inexistente vira erro no campo', () async {
    when(() => findAddress('99999999')).thenAnswer((_) async => null);

    final cubit = await loaded();
    await cubit.zipCodeChanged('99999-999');

    expect(cubit.state.zipCodeLookup, ZipCodeLookupStatus.notFound);
    expect(cubit.state.fieldError(ProfileField.zipCode), 'CEP não encontrado.');
  });

  test('falha na busca do CEP permite buscar de novo', () async {
    when(() => findAddress('01310100')).thenThrow(const ServerException('ViaCEP fora do ar.'));

    final cubit = await loaded();
    await cubit.zipCodeChanged('01310100');

    expect(cubit.state.zipCodeLookup, ZipCodeLookupStatus.failed);
    expect(cubit.state.zipCodeLookupError, 'ViaCEP fora do ar.');

    when(() => findAddress('01310100')).thenAnswer((_) async => _paulista);
    await cubit.retryZipCodeLookup();

    expect(cubit.state.zipCodeLookup, ZipCodeLookupStatus.found);
  });

  test('não salva com campos inválidos ou faltando', () async {
    final cubit = await loaded()
      ..documentChanged('111.111.111-11');

    await cubit.save();

    expect(cubit.state.fieldError(ProfileField.document), 'CPF inválido.');
    expect(cubit.state.fieldError(ProfileField.goal), 'Selecione uma opção.');
    expect(cubit.state.fieldError(ProfileField.zipCode), 'Informe o CEP.');
    verifyNever(() => saveProfile(any(), isNew: any(named: 'isNew')));

    cubit.goalSelected(FitnessGoal.maintain);
    expect(cubit.state.fieldError(ProfileField.goal), isNull);
  });

  test('cria o cadastro quando tudo está válido', () async {
    final cubit = await loaded();
    fillValidFields(cubit);
    await cubit.zipCodeChanged('01310100');
    cubit.addressChanged('Avenida Paulista, 1000');

    await cubit.save();

    expect(cubit.state.fieldErrors, isEmpty);
    expect(cubit.state.isSaved, isTrue);
    expect(cubit.state.hasUnsavedChanges, isFalse);

    final draft =
        verify(() => saveProfile(captureAny(), isNew: true)).captured.single as ProfileDraft;
    expect(draft.document, '52998224725');
    expect(draft.city, 'São Paulo');
    expect(draft.address, 'Avenida Paulista, 1000');
  });

  test('com cadastro, salva atualizando', () async {
    when(() => getMyProfile()).thenAnswer((_) async => _profile);

    final cubit = await loaded()
      ..weightChanged('80');
    await cubit.save();

    expect(cubit.state.isSaved, isTrue);
    verify(() => saveProfile(any(), isNew: false)).called(1);
  });

  test('distribui os erros de validação da API', () async {
    when(() => getMyProfile()).thenAnswer((_) async => _profile);
    when(() => saveProfile(any(), isNew: any(named: 'isNew'))).thenThrow(
      const ValidationException(
        'Um ou mais erros de validação ocorreram.',
        errors: {
          'Document': ['Já existe um usuário cadastrado com este documento.'],
          'City': ["A cidade informada não corresponde ao CEP 01310100. Esperado: 'São Paulo'."],
          'UserId': ['Este usuário já possui um perfil cadastrado.'],
        },
      ),
    );

    final cubit = await loaded()
      ..weightChanged('80');
    await cubit.save();

    expect(cubit.state.isSaving, isFalse);
    expect(cubit.state.isSaved, isFalse);
    expect(
      cubit.state.fieldError(ProfileField.document),
      'Já existe um usuário cadastrado com este documento.',
    );
    expect(cubit.state.fieldError(ProfileField.zipCode), contains('cidade informada'));
    expect(cubit.state.saveError, 'Este usuário já possui um perfil cadastrado.');
  });

  test('mostra falhas que não são de validação como mensagem geral', () async {
    when(() => getMyProfile()).thenAnswer((_) async => _profile);
    when(() => saveProfile(any(), isNew: any(named: 'isNew')))
        .thenThrow(const NetworkException('Sem conexão.'));

    final cubit = await loaded()
      ..weightChanged('80');
    await cubit.save();

    expect(cubit.state.saveError, 'Sem conexão.');
    expect(cubit.state.hasUnsavedChanges, isTrue);
  });
}
