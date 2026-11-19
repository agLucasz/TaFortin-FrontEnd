import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/features/exercises/domain/entities/exercise.dart';
import 'package:tafortin/features/workouts/domain/entities/workout_draft.dart';
import 'package:tafortin/features/workouts/presentation/cubits/workout_editor_cubit.dart';
import 'package:tafortin/features/workouts/presentation/cubits/workout_editor_state.dart';
import 'package:tafortin/features/workouts/presentation/pages/workout_editor_page.dart';

class _MockWorkoutEditorCubit extends MockCubit<WorkoutEditorState> implements WorkoutEditorCubit {}

const _supino = Exercise(id: 1, name: 'Supino reto', muscleGroup: MuscleGroup.chest);

const _draft = WorkoutDraft(
  name: 'Treino A',
  exercises: [
    WorkoutExerciseDraft(
      localId: 0,
      exerciseId: 1,
      exercise: _supino,
      sets: [
        WorkoutSetDraft(reps: 12, targetWeight: 22.5, restDuration: Duration(seconds: 90)),
        WorkoutSetDraft(reps: 10, targetWeight: 25),
      ],
    ),
  ],
);

void main() {
  late _MockWorkoutEditorCubit cubit;

  setUp(() {
    cubit = _MockWorkoutEditorCubit();
    when(() => cubit.save()).thenAnswer((_) async {});
  });

  Future<void> pumpEditor(WidgetTester tester, WorkoutEditorState state) async {
    when(() => cubit.state).thenReturn(state);
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(useMaterial3: true),
        home: BlocProvider<WorkoutEditorCubit>.value(
          value: cubit,
          child: const WorkoutEditorPage(),
        ),
      ),
    );
  }

  testWidgets('rotina nova sem exercícios orienta a adicionar', (tester) async {
    await pumpEditor(tester, const WorkoutEditorState(status: WorkoutEditorStatus.ready));

    expect(find.text('Nova rotina'), findsOneWidget);
    expect(find.textContaining('Nenhum exercício ainda'), findsOneWidget);
    expect(find.text('Adicionar exercício'), findsOneWidget);

    await tester.tap(find.text('Criar rotina'));
    verify(() => cubit.save()).called(1);
  });

  testWidgets('mostra exercícios com a tabela de séries e o resumo', (tester) async {
    await pumpEditor(
      tester,
      const WorkoutEditorState(
        status: WorkoutEditorStatus.ready,
        workoutId: 7,
        initialDraft: _draft,
        draft: _draft,
      ),
    );

    expect(find.text('Editar rotina'), findsOneWidget);
    // 2 × 40s de execução + 90s + 60s de descanso = 230s.
    expect(find.text('1 exercício · 2 séries · ~3 min'), findsOneWidget);
    expect(find.text('Supino reto'), findsOneWidget);
    expect(find.text('PEITO'), findsOneWidget);
    expect(find.text('90s'), findsOneWidget);
    expect(find.text('Salvar alterações'), findsOneWidget);
  });

  testWidgets('mostra os erros de validação', (tester) async {
    await pumpEditor(
      tester,
      const WorkoutEditorState(
        status: WorkoutEditorStatus.ready,
        fieldErrors: {WorkoutEditorCubit.nameField: 'Dê um nome para a rotina.'},
        exercisesError: 'Adicione ao menos um exercício à rotina.',
      ),
    );
    await tester.pump();

    expect(find.text('Dê um nome para a rotina.'), findsOneWidget);
    expect(find.text('Adicione ao menos um exercício à rotina.'), findsOneWidget);
  });

  testWidgets('falha ao abrir permite tentar de novo', (tester) async {
    when(() => cubit.retry()).thenAnswer((_) async {});
    await pumpEditor(
      tester,
      const WorkoutEditorState(
        status: WorkoutEditorStatus.failure,
        errorMessage: 'Não foi possível conectar ao servidor.',
      ),
    );

    expect(find.text('Não foi possível abrir a rotina'), findsOneWidget);
    await tester.tap(find.text('Tentar novamente'));
    verify(() => cubit.retry()).called(1);
  });
}
