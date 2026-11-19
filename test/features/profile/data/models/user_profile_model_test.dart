import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/features/profile/data/models/save_user_profile_request.dart';
import 'package:tafortin/features/profile/data/models/user_profile_model.dart';
import 'package:tafortin/features/profile/domain/entities/profile_draft.dart';
import 'package:tafortin/features/profile/domain/entities/user_profile.dart';

void main() {
  test('lê o UserProfileDto da API', () {
    final profile = UserProfileModel.fromJson({
      'userProfileId': 3,
      'userId': 7,
      'document': '529.982.247-25',
      'phoneNumber': '11987654321',
      'birthDate': '1995-04-12T00:00:00',
      'height': 178,
      'currentWeight': 82,
      'address': 'Avenida Paulista, 1000',
      'neighborhood': 'Bela Vista',
      'zipCode': '01310-100',
      'city': 'São Paulo',
      'state': 'SP',
      'gender': 1,
      'activityLevel': 3,
      'goal': 2,
      'createdDate': '2026-10-01T12:00:00',
    }).toEntity();

    expect(profile.id, 3);
    expect(profile.document, '52998224725');
    expect(profile.zipCode, '01310100');
    expect(profile.birthDate, DateTime(1995, 4, 12));
    expect(profile.weight, 82);
    expect(profile.gender, Gender.male);
    expect(profile.activityLevel, ActivityLevel.moderatelyActive);
    expect(profile.goal, FitnessGoal.gainMuscle);
  });

  test('a data não muda de dia por causa do fuso', () {
    expect(UserProfileModel.parseDate('1995-04-12T00:00:00Z'), DateTime(1995, 4, 12));
  });

  test('monta o corpo do POST/PUT com dígitos, data ISO e enums numéricos', () {
    const draft = ProfileDraft(
      document: '52998224725',
      phoneNumber: '11987654321',
      birthDate: '12041995',
      height: '178',
      weight: '82',
      zipCode: '01310100',
      address: '  Avenida Paulista, 1000 ',
      neighborhood: 'Bela Vista',
      city: 'São Paulo',
      state: 'SP',
      gender: Gender.female,
      activityLevel: ActivityLevel.sedentary,
      goal: FitnessGoal.improveFitness,
    );

    expect(const SaveUserProfileRequest(draft).toJson(), {
      'document': '52998224725',
      'phoneNumber': '11987654321',
      'birthDate': '1995-04-12',
      'height': 178,
      'currentWeight': 82,
      'address': 'Avenida Paulista, 1000',
      'neighborhood': 'Bela Vista',
      'zipCode': '01310100',
      'city': 'São Paulo',
      'state': 'SP',
      'gender': 2,
      'activityLevel': 1,
      'goal': 4,
    });
  });
}
