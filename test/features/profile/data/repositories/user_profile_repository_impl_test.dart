import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:tafortin/features/profile/data/models/save_user_profile_request.dart';
import 'package:tafortin/features/profile/data/models/user_profile_model.dart';
import 'package:tafortin/features/profile/data/repositories/user_profile_repository_impl.dart';
import 'package:tafortin/features/profile/domain/entities/profile_draft.dart';

class _MockRemoteDataSource extends Mock implements UserProfileRemoteDataSource {}

final _model = UserProfileModel(
  userProfileId: 3,
  document: '52998224725',
  phoneNumber: '11987654321',
  birthDate: DateTime(1995, 4, 12),
  height: 178,
  currentWeight: 82,
  address: 'Avenida Paulista, 1000',
  neighborhood: 'Bela Vista',
  zipCode: '01310100',
  city: 'São Paulo',
  state: 'SP',
);

void main() {
  late _MockRemoteDataSource remote;
  late UserProfileRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(const SaveUserProfileRequest(ProfileDraft())));

  setUp(() {
    remote = _MockRemoteDataSource();
    repository = UserProfileRepositoryImpl(remote);
  });

  test('sem cadastro (404), devolve null', () async {
    when(() => remote.getMyProfile()).thenThrow(const NotFoundException('Não encontrado.'));

    expect(await repository.getMyProfile(), isNull);
  });

  test('outras falhas continuam subindo', () {
    when(() => remote.getMyProfile()).thenThrow(const NetworkException());

    expect(repository.getMyProfile(), throwsA(isA<NetworkException>()));
  });

  test('CEP inexistente (404) devolve null', () async {
    when(() => remote.findAddress('99999999')).thenThrow(const NotFoundException('CEP'));

    expect(await repository.findAddress('99999999'), isNull);
  });

  test('avisa as telas ao criar e ao atualizar', () async {
    when(() => remote.createProfile(any())).thenAnswer((_) async => _model);
    when(() => remote.updateProfile(any())).thenAnswer((_) async => _model);

    var changes = 0;
    final subscription = repository.changes.listen((_) => changes++);

    await repository.createProfile(const ProfileDraft());
    await repository.updateProfile(const ProfileDraft());
    await pumpEventQueue();
    await subscription.cancel();

    expect(changes, 2);
  });
}
