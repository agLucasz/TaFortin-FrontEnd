/// Espelha `TaFortin.Application.Users.Validators.PasswordRules`.
abstract final class PasswordRules {
  static const minimumLength = 8;
  static const maximumLength = 72;

  static final _uppercase = RegExp('[A-Z]');
  static final _digit = RegExp('[0-9]');
  static final _special = RegExp('[^a-zA-Z0-9]');

  static bool hasMinimumLength(String value) => value.length >= minimumLength;
  static bool hasUppercase(String value) => _uppercase.hasMatch(value);
  static bool hasDigit(String value) => _digit.hasMatch(value);
  static bool hasSpecialCharacter(String value) => _special.hasMatch(value);

  static String? validate(String? value) {
    if (value == null || value.isEmpty) {
      return 'A senha é obrigatória.';
    }
    if (!hasMinimumLength(value)) {
      return 'A senha deve conter no mínimo $minimumLength caracteres.';
    }
    if (value.length > maximumLength) {
      return 'A senha deve conter no máximo $maximumLength caracteres.';
    }
    if (!hasUppercase(value)) {
      return 'A senha deve conter ao menos uma letra maiúscula.';
    }
    if (!hasDigit(value)) {
      return 'A senha deve conter ao menos um número.';
    }
    if (!hasSpecialCharacter(value)) {
      return 'A senha deve conter ao menos um caractere especial.';
    }
    return null;
  }
}
