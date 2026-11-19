import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/features/auth/domain/entities/auth_session.dart';
import 'package:tafortin/features/auth/presentation/cubits/session_cubit.dart';
import 'package:tafortin/features/auth/presentation/cubits/session_state.dart';
import 'package:tafortin/features/profile/domain/entities/user_profile.dart';
import 'package:tafortin/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:tafortin/features/profile/presentation/cubits/profile_state.dart';
import 'package:tafortin/features/profile/presentation/pages/profile_page.dart';

class _MockProfileCubit extends MockCubit<ProfileState> implements ProfileCubit {}

class _MockSessionCubit extends MockCubit<SessionState> implements SessionCubit {}

final _session = AuthSession(
  accessToken: 'token',
  expiresAt: DateTime.utc(2030),
  userId: 7,
  name: 'Ana Souza',
  email: 'ana@email.com',
  plan: 'Free',
);

final _profile = UserProfile(
  id: 3,
  document: '52998224725',
  phoneNumber: '11987654321',
  birthDate: DateTime(1995, 4, 12),
  height: 165,
  weight: 60,
  zipCode: '01310100',
  address: 'Avenida Paulista, 1000',
  neighborhood: 'Bela Vista',
  city: 'São Paulo',
  state: 'SP',
  gender: Gender.female,
  activityLevel: ActivityLevel.lightlyActive,
  goal: FitnessGoal.loseWeight,
);

void main() {
  late _MockProfileCubit profileCubit;
  late _MockSessionCubit sessionCubit;

  setUp(() {
    profileCubit = _MockProfileCubit();
    sessionCubit = _MockSessionCubit();
    when(() => sessionCubit.state).thenReturn(SessionState.authenticated(_session));
  });

  Future<void> pumpPage(WidgetTester tester, ProfileState state) async {
    when(() => profileCubit.state).thenReturn(state);
    tester.view
      ..physicalSize = const Size(1080, 9000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(useMaterial3: true),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<SessionCubit>.value(value: sessionCubit),
            BlocProvider<ProfileCubit>.value(value: profileCubit),
          ],
          child: ProfilePage(now: DateTime(2026, 11, 2)),
        ),
      ),
    );
  }

  testWidgets('sem cadastro, convida a completar', (tester) async {
    await pumpPage(tester, const ProfileState(status: ProfileStatus.success, hasLoaded: true));

    expect(find.text('Ana Souza'), findsOneWidget);
    expect(find.text('AS'), findsOneWidget);
    expect(find.text('FREE'), findsOneWidget);
    expect(find.text('Complete seu cadastro'), findsOneWidget);
    expect(find.text('Completar cadastro'), findsOneWidget);
    expect(find.text('Editar perfil'), findsNothing);
  });

  testWidgets('com cadastro, mostra o resumo formatado', (tester) async {
    await pumpPage(
      tester,
      ProfileState(status: ProfileStatus.success, hasLoaded: true, profile: _profile),
    );

    // 60 / 1,65² = 22,0.
    expect(find.text('22,0'), findsOneWidget);
    expect(find.text('Perder peso'), findsOneWidget);
    expect(find.text('529.982.247-25'), findsOneWidget);
    expect(find.text('(11) 98765-4321'), findsOneWidget);
    expect(find.text('12/04/1995'), findsOneWidget);
    expect(find.text('São Paulo · SP'), findsOneWidget);
    expect(find.text('01310-100'), findsOneWidget);
    expect(find.text('Editar perfil'), findsOneWidget);
    expect(find.text('Complete seu cadastro'), findsNothing);
  });

  testWidgets('falha ao carregar permite tentar de novo', (tester) async {
    when(() => profileCubit.load()).thenAnswer((_) async {});
    await pumpPage(
      tester,
      const ProfileState(status: ProfileStatus.failure, errorMessage: 'Sem conexão.'),
    );

    expect(find.text('Não foi possível carregar seu cadastro'), findsOneWidget);
    await tester.tap(find.text('Tentar novamente'));
    verify(() => profileCubit.load()).called(1);
  });
}
