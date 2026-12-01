abstract final class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';

  // Abas da navegação principal.
  static const home = '/home';
  static const workouts = '/workouts';
  static const goals = '/goals';
  static const diet = '/diet';
  static const profile = '/profile';

  /// Treino em andamento (tela cheia, fora da navegação inferior).
  static const workoutSession = '/session/:id';

  /// [openPlayer] abre a tela de execução assim que a sessão carregar.
  static String workoutSessionPath(int sessionId, {bool openPlayer = false}) {
    return '/session/$sessionId${openPlayer ? '?play=1' : ''}';
  }

  /// Criação e edição de rotina (tela cheia, fora da navegação inferior).
  static const newWorkout = '/workouts/new';
  static const editWorkout = '/workouts/:id/edit';

  static String editWorkoutPath(int workoutId) => '/workouts/$workoutId/edit';

  /// Criação e edição do plano alimentar (tela cheia, fora da navegação inferior).
  static const mealPlan = '/diet/plan';

  /// Consumo por dia em gráfico (tela cheia).
  static const nutritionHistory = '/diet/history';

  /// Alimentos cadastrados pelo usuário e o cadastro/edição de um deles.
  /// A edição recebe o alimento em `extra`.
  static const myFoods = '/diet/foods';
  static const newFood = '/diet/foods/new';
  static const editFood = '/diet/foods/:id/edit';

  static String editFoodPath(int foodId) => '/diet/foods/$foodId/edit';

  /// Cadastro completo do usuário (tela cheia, fora da navegação inferior).
  static const editProfile = '/profile/edit';

  static const publicRoutes = {login, register};
}
