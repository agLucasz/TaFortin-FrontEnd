import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/core/errors/app_exception.dart';
import 'package:tafortin/features/profile/domain/entities/user_profile.dart';
import 'package:tafortin/features/profile/domain/usecases/get_my_profile_usecase.dart';
import 'package:tafortin/features/profile/domain/usecases/watch_profile_changes_usecase.dart';
import 'package:tafortin/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:tafortin/features/profile/presentation/cubits/profile_state.dart';

class _MockGetMyProfile extends Mock implements GetMyProfileUseCase {}

class _MockWatchChanges extends Mock implements WatchProfileChangesUseCase {}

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
  late _MockWatchChanges watchChanges;
  late StreamController<void> changes;

  setUp(() {
    getMyProfile = _MockGetMyProfile();
    watchChanges = _MockWatchChanges();
    changes = StreamController<void>.broadcast();

    when(() => watchChanges()).thenAnswer((_) => changes.stream);
    when(() => getMyProfile()).thenAnswer((_) async => null);
  });

  tearDown(() => changes.close());

  ProfileCubit build() => ProfileCubit(getMyProfile, watchChanges);

  test('sem cadastro, fica como incompleto', () async {
    final cubit = build();
    await cubit.load();

    expect(cubit.state.status, ProfileStatus.success);
    expect(cubit.state.isIncomplete, isTrue);
    await cubit.close();
  });

  test('recarrega quando o cadastro é salvo em outra tela', () async {
    final cubit = build();
    await cubit.load();

    when(() => getMyProfile()).thenAnswer((_) async => _profile);
    changes.add(null);
    await pumpEventQueue();

    expect(cubit.state.profile, _profile);
    expect(cubit.state.isIncomplete, isFalse);
    await cubit.close();
  });

  test('mantém o cadastro quando um recarregamento falha', () async {
    when(() => getMyProfile()).thenAnswer((_) async => _profile);
    final cubit = build();
    await cubit.load();

    when(() => getMyProfile()).thenThrow(const NetworkException('Sem conexão.'));
    await cubit.load();

    expect(cubit.state.status, ProfileStatus.failure);
    expect(cubit.state.errorMessage, 'Sem conexão.');
    expect(cubit.state.profile, _profile);
    await cubit.close();
  });
}
