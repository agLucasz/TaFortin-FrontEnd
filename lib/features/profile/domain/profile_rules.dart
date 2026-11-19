import '../../../core/utils/masks.dart';

/// Regras do cadastro. Repetem as do `UserProfileCommandValidatorBase` da API
/// (que só confere tamanhos) e acrescentam as que evitam dados absurdos, como
/// CPF com dígito verificador errado ou altura de 2 cm.
abstract final class ProfileRules {
  static const minimumHeight = 100;
  static const maximumHeight = 250;
  static const minimumWeight = 30;
  static const maximumWeight = 300;
  static const addressMaximumLength = 200;
  static const neighborhoodMaximumLength = 100;

  static String? document(String digits) {
    if (digits.isEmpty) {
      return 'Informe o CPF.';
    }
    if (!isValidCpf(digits)) {
      return 'CPF inválido.';
    }
    return null;
  }

  static bool isValidCpf(String digits) {
    if (digits.length != Masks.cpfLength || RegExp(r'^(\d)\1*$').hasMatch(digits)) {
      return false;
    }

    final numbers = [for (final char in digits.split('')) int.parse(char)];

    int checkDigit(int length) {
      var sum = 0;
      for (var i = 0; i < length; i++) {
        sum += numbers[i] * (length + 1 - i);
      }
      final rest = (sum * 10) % 11;
      return rest == 10 ? 0 : rest;
    }

    return checkDigit(9) == numbers[9] && checkDigit(10) == numbers[10];
  }

  static String? phone(String digits) {
    if (digits.isEmpty) {
      return 'Informe o telefone.';
    }
    if (digits.length < 10 || digits.length > Masks.phoneMaximumLength) {
      return 'Informe o DDD e o número.';
    }
    return null;
  }

  static String? birthDate(String digits, DateTime? parsed, {required DateTime today}) {
    if (digits.isEmpty) {
      return 'Informe a data de nascimento.';
    }
    if (parsed == null || parsed.year < 1900) {
      return 'Data inválida. Use dd/mm/aaaa.';
    }
    if (!parsed.isBefore(DateTime(today.year, today.month, today.day))) {
      return 'A data de nascimento deve ser anterior a hoje.';
    }
    return null;
  }

  static String? height(String value) {
    return _range(
      value,
      minimum: minimumHeight,
      maximum: maximumHeight,
      emptyMessage: 'Informe sua altura.',
      unit: 'cm',
    );
  }

  static String? weight(String value) {
    return _range(
      value,
      minimum: minimumWeight,
      maximum: maximumWeight,
      emptyMessage: 'Informe seu peso.',
      unit: 'kg',
    );
  }

  static String? zipCode(String digits) {
    if (digits.isEmpty) {
      return 'Informe o CEP.';
    }
    if (digits.length != Masks.zipCodeLength) {
      return 'O CEP deve ter 8 dígitos.';
    }
    return null;
  }

  static String? address(String value) {
    return _text(value, maximumLength: addressMaximumLength, emptyMessage: 'Informe o endereço.');
  }

  static String? neighborhood(String value) {
    return _text(
      value,
      maximumLength: neighborhoodMaximumLength,
      emptyMessage: 'Informe o bairro.',
    );
  }

  static String? choice(Object? value) => value == null ? 'Selecione uma opção.' : null;

  static String? _range(
    String value, {
    required int minimum,
    required int maximum,
    required String emptyMessage,
    required String unit,
  }) {
    final text = value.trim();
    if (text.isEmpty) {
      return emptyMessage;
    }

    final number = int.tryParse(text);
    if (number == null || number < minimum || number > maximum) {
      return 'Use um valor entre $minimum e $maximum $unit.';
    }
    return null;
  }

  static String? _text(String value, {required int maximumLength, required String emptyMessage}) {
    final text = value.trim();
    if (text.isEmpty) {
      return emptyMessage;
    }
    if (text.length > maximumLength) {
      return 'Use no máximo $maximumLength caracteres.';
    }
    return null;
  }
}
