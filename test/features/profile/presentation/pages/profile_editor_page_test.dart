import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/features/profile/domain/entities/profile_draft.dart';
import 'package:tafortin/features/profile/domain/entities/user_profile.dart';
import 'package:tafortin/features/profile/presentation/cubits/profile_editor_cubit.dart';
import 'package:tafortin/features/profile/presentation/cubits/profile_editor_state.dart';
import 'package:tafortin/features/profile/presentation/pages/profile_editor_page.dart';

class _MockProfileEditorCubit extends MockCubit<ProfileEditorState> implements ProfileEditorCubit {}

void main() {
  late _MockProfileEditorCubit cubit;

  setUp(() {
    cubit = _MockProfileEditorCubit();
    when(() => cubit.save()).thenAnswer((_) async {});
  });

  Future<void> pumpEditor(WidgetTester tester, ProfileEditorState state) async {
    when(() => cubit.state).thenReturn(state);
    tester.view
      ..physicalSize = const Size(1080, 9000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(useMaterial3: true),
        home: BlocProvider<ProfileEditorCubit>.value(
          value: cubit,
          child: const ProfileEditorPage(),
        ),
      ),
    );
  }

  testWidgets('cadastro novo: escolhas vão para o cubit e salvar valida', (tester) async {
    await pumpEditor(tester, const ProfileEditorState(status: ProfileEditorStatus.ready));

    expect(find.text('Complete seu cadastro'), findsOneWidget);
    expect(find.text('Digite o CEP para preencher cidade, estado e bairro.'), findsOneWidget);

    await tester.tap(find.text('Feminino'));
    verify(() => cubit.genderSelected(Gender.female)).called(1);

    await tester.tap(find.text('Salvar cadastro'));
    verify(() => cubit.save()).called(1);
  });

  testWidgets('edição: mostra cidade e estado vindos do CEP', (tester) async {
    const draft = ProfileDraft(
      zipCode: '01310100',
      city: 'São Paulo',
      state: 'SP',
      goal: FitnessGoal.gainMuscle,
    );

    await pumpEditor(
      tester,
      const ProfileEditorState(
        status: ProfileEditorStatus.ready,
        isNew: false,
        initialDraft: draft,
        draft: draft,
        zipCodeLookup: ZipCodeLookupStatus.found,
      ),
    );

    expect(find.text('Editar perfil'), findsOneWidget);
    expect(find.text('São Paulo · SP'), findsOneWidget);
    expect(find.text('Salvar alterações'), findsOneWidget);
  });

  testWidgets('mostra os erros por campo e o aviso perto do botão', (tester) async {
    await pumpEditor(
      tester,
      const ProfileEditorState(
        status: ProfileEditorStatus.ready,
        fieldErrors: {
          ProfileField.document: 'CPF inválido.',
          ProfileField.gender: 'Selecione uma opção.',
        },
      ),
    );
    await tester.pump();

    expect(find.text('CPF inválido.'), findsOneWidget);
    expect(find.text('Selecione uma opção.'), findsOneWidget);
    expect(find.text('Revise os campos destacados.'), findsOneWidget);
  });

  testWidgets('falha ao abrir permite tentar de novo', (tester) async {
    when(() => cubit.retry()).thenAnswer((_) async {});
    await pumpEditor(
      tester,
      const ProfileEditorState(
        status: ProfileEditorStatus.failure,
        errorMessage: 'Não foi possível conectar ao servidor.',
      ),
    );

    expect(find.text('Não foi possível abrir seu cadastro'), findsOneWidget);
    await tester.tap(find.text('Tentar novamente'));
    verify(() => cubit.retry()).called(1);
  });
}
