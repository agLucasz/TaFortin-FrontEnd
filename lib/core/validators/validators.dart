abstract final class Validators {
  static const nameMaximumLength = 150;

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? required(String? value, {String message = 'Campo obrigatório.'}) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  static String? name(String? value) {
    final requiredError = required(value, message: 'O nome é obrigatório.');
    if (requiredError != null) {
      return requiredError;
    }
    if (value!.trim().length > nameMaximumLength) {
      return 'O nome deve conter no máximo $nameMaximumLength caracteres.';
    }
    return null;
  }

  /// Limite da coluna `Workouts.Description` na API.
  static const workoutDescriptionMaximumLength = 500;

  static String? workoutDescription(String? value) {
    if ((value?.trim().length ?? 0) > workoutDescriptionMaximumLength) {
      return 'A descrição deve conter no máximo $workoutDescriptionMaximumLength caracteres.';
    }
    return null;
  }

  static String? email(String? value) {
    final requiredError = required(value, message: 'O email é obrigatório.');
    if (requiredError != null) {
      return requiredError;
    }
    if (!_email.hasMatch(value!.trim())) {
      return 'Informe um email válido.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final requiredError = required(value, message: 'Confirme sua senha.');
    if (requiredError != null) {
      return requiredError;
    }
    if (value != password) {
      return 'As senhas não conferem.';
    }
    return null;
  }
}
