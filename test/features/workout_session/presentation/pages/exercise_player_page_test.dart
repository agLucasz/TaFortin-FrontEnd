import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tafortin/features/workout_session/domain/entities/session_exercise.dart';
import 'package:tafortin/features/workout_session/domain/entities/workout_session_details.dart';
import 'package:tafortin/features/workout_session/presentation/cubits/active_workout_cubit.dart';
import 'package:tafortin/features/workout_session/presentation/cubits/active_workout_state.dart';
import 'package:tafortin/features/workout_session/presentation/pages/exercise_player_page.dart';
import 'package:tafortin/features/workouts/domain/entities/workout.dart';
import 'package:tafortin/features/workouts/domain/entities/workout_session.dart';

class _MockActiveWorkoutCubit extends MockCubit<ActiveWorkoutState> implements ActiveWorkoutCubit {}

const _plannedSets = [
  WorkoutSet(
    id: 1,
    setNumber: 1,
    reps: 10,
    targetWeight: 22.5,
    restDuration: Duration(seconds: 90),
  ),
  WorkoutSet(
    id: 2,
    setNumber: 2,
    reps: 10,
    targetWeight: 22.5,
    restDuration: Duration(seconds: 90),
  ),
];

WorkoutSessionDetails _details({required bool done}) => WorkoutSessionDetails(
  session: WorkoutSession(
    id: 10,
    workoutId: 1,
    startedAt: DateTime.now().subtract(const Duration(minutes: 18)),
    status: WorkoutSessionStatus.inProgress,
  ),
  workoutName: 'Treino A',
  exercises: [
    SessionExercise(
      id: 100,
      exerciseId: 1,
      sequence: 1,
      plannedSets: _plannedSets,
      loggedSets: [
        const WorkoutSessionSet(id: 1, setNumber: 1, reps: 10, weight: 22.5),
        if (done) const WorkoutSessionSet(id: 2, setNumber: 2, reps: 10, weight: 22.5),
      ],
    ),
  ],
);

void main() {
  late _MockActiveWorkoutCubit cubit;

  setUp(() {
    cubit = _MockActiveWorkoutCubit();
    when(() => cubit.completeSet()).thenAnswer((_) async {});
  });

  Future<void> pumpPlayer(WidgetTester tester, ActiveWorkoutState state) async {
    when(() => cubit.state).thenReturn(state);
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(useMaterial3: true),
        home: BlocProvider<ActiveWorkoutCubit>.value(
          value: cubit,
          child: const ExercisePlayerPage(),
        ),
      ),
    );
  }

  testWidgets('mostra a série atual com peso, repetições e ações', (tester) async {
    await pumpPlayer(
      tester,
      ActiveWorkoutState(
        status: ActiveWorkoutStatus.ready,
        details: _details(done: false),
        currentExerciseId: 100,
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('EXERCÍCIO 1 DE 1'), findsOneWidget);
    expect(find.text('SÉRIE 2 DE 2'), findsOneWidget);
    expect(find.text('22,5'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('Concluir série'), findsOneWidget);

    await tester.tap(find.text('Concluir série'));
    verify(() => cubit.completeSet()).called(1);

    await tester.tap(find.byTooltip('Aumentar peso'));
    verify(() => cubit.adjustWeight(ActiveWorkoutCubit.weightStep)).called(1);

    // Tocar nas repetições passa os botões a ajustá-las.
    await tester.tap(find.text('10'));
    await tester.pump();
    await tester.tap(find.byTooltip('Aumentar repetições'));
    verify(() => cubit.adjustReps(1)).called(1);
  });

  testWidgets('com tudo feito, mostra o resumo e o botão de finalizar', (tester) async {
    await pumpPlayer(
      tester,
      ActiveWorkoutState(status: ActiveWorkoutStatus.ready, details: _details(done: true)),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Tudo feito!'), findsOneWidget);
    expect(find.text('Finalizar treino'), findsOneWidget);
  });
}
