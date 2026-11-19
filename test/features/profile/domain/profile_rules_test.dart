import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/features/profile/domain/profile_rules.dart';

void main() {
  test('confere os dígitos verificadores do CPF', () {
    expect(ProfileRules.isValidCpf('52998224725'), isTrue);
    expect(ProfileRules.isValidCpf('52998224724'), isFalse);
    expect(ProfileRules.isValidCpf('11111111111'), isFalse);
    expect(ProfileRules.isValidCpf('5299822472'), isFalse);

    expect(ProfileRules.document(''), 'Informe o CPF.');
    expect(ProfileRules.document('52998224724'), 'CPF inválido.');
  });

  test('telefone precisa de DDD', () {
    expect(ProfileRules.phone('987654321'), 'Informe o DDD e o número.');
    expect(ProfileRules.phone('11987654321'), isNull);
    expect(ProfileRules.phone('1134567890'), isNull);
  });

  test('data de nascimento: completa, existente e no passado', () {
    final today = DateTime(2026, 11, 2);

    expect(ProfileRules.birthDate('', null, today: today), 'Informe a data de nascimento.');
    expect(ProfileRules.birthDate('3102', null, today: today), 'Data inválida. Use dd/mm/aaaa.');
    expect(
      ProfileRules.birthDate('02112026', DateTime(2026, 11, 2), today: today),
      'A data de nascimento deve ser anterior a hoje.',
    );
    expect(ProfileRules.birthDate('12041995', DateTime(1995, 4, 12), today: today), isNull);
  });

  test('altura e peso dentro de faixas plausíveis', () {
    expect(ProfileRules.height(''), 'Informe sua altura.');
    expect(ProfileRules.height('17'), 'Use um valor entre 100 e 250 cm.');
    expect(ProfileRules.height('178'), isNull);
    expect(ProfileRules.weight('500'), 'Use um valor entre 30 e 300 kg.');
    expect(ProfileRules.weight('82'), isNull);
  });
}
