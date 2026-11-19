import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/core/validators/password_rules.dart';

void main() {
  group('PasswordRules.validate', () {
    test('aceita senha que cumpre todas as regras', () {
      expect(PasswordRules.validate('Senha@123'), isNull);
    });

    test('rejeita senha vazia', () {
      expect(PasswordRules.validate(''), 'A senha é obrigatória.');
      expect(PasswordRules.validate(null), 'A senha é obrigatória.');
    });

    test('rejeita senha curta', () {
      expect(PasswordRules.validate('Ab@1'), contains('mínimo 8'));
    });

    test('rejeita senha longa demais', () {
      expect(PasswordRules.validate('A@1${'a' * 70}'), contains('máximo 72'));
    });

    test('exige letra maiúscula', () {
      expect(PasswordRules.validate('senha@123'), contains('maiúscula'));
    });

    test('exige número', () {
      expect(PasswordRules.validate('Senha@abc'), contains('número'));
    });

    test('exige caractere especial', () {
      expect(PasswordRules.validate('Senha1234'), contains('especial'));
    });
  });
}
