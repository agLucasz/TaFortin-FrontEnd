import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/features/profile/domain/entities/profile_draft.dart';
import 'package:tafortin/features/profile/domain/entities/user_profile.dart';

UserProfile _profile({required DateTime birthDate, int height = 178, int weight = 82}) {
  return UserProfile(
    id: 1,
    document: '52998224725',
    phoneNumber: '11987654321',
    birthDate: birthDate,
    height: height,
    weight: weight,
    zipCode: '01310100',
    address: 'Avenida Paulista, 1000',
    neighborhood: 'Bela Vista',
    city: 'São Paulo',
    state: 'SP',
    gender: Gender.male,
    activityLevel: ActivityLevel.moderatelyActive,
    goal: FitnessGoal.gainMuscle,
  );
}

void main() {
  test('só converte datas completas e que existem', () {
    expect(const ProfileDraft(birthDate: '120419').parsedBirthDate, isNull);
    expect(const ProfileDraft(birthDate: '31022000').parsedBirthDate, isNull);
    expect(const ProfileDraft(birthDate: '29022000').parsedBirthDate, DateTime(2000, 2, 29));
  });

  test('parte do cadastro salvo', () {
    final draft = ProfileDraft.fromProfile(_profile(birthDate: DateTime(1995, 4, 2)));

    expect(draft.birthDate, '02041995');
    expect(draft.parsedBirthDate, DateTime(1995, 4, 2));
    expect(draft.height, '178');
    expect(draft.weight, '82');
    expect(draft.hasCityAndState, isTrue);
    expect(draft.goal, FitnessGoal.gainMuscle);
  });

  test('idade e IMC', () {
    final profile = _profile(birthDate: DateTime(1995, 11, 3), height: 180, weight: 81);

    // Faz aniversário amanhã.
    expect(profile.ageAt(DateTime(2026, 11, 2)), 30);
    expect(profile.ageAt(DateTime(2026, 11, 3)), 31);
    expect(profile.bmi, closeTo(25.0, 0.01));
  });
}
