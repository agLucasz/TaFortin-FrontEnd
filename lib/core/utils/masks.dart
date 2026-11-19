import 'package:flutter/services.dart';

/// Máscaras de documentos brasileiros. Em todas, `#` é um dígito; os demais
/// caracteres só aparecem quando há dígitos depois deles.
abstract final class Masks {
  static const cpf = '###.###.###-##';
  static const zipCode = '#####-###';
  static const date = '##/##/####';
  static const _landline = '(##) ####-####';
  static const _mobile = '(##) #####-####';

  static const cpfLength = 11;
  static const zipCodeLength = 8;
  static const dateLength = 8;
  static const phoneMaximumLength = 11;

  static final _nonDigits = RegExp(r'\D');

  static String digits(String value) => value.replaceAll(_nonDigits, '');

  static String apply(String digits, String pattern) {
    final buffer = StringBuffer();
    var index = 0;

    for (final char in pattern.split('')) {
      if (index >= digits.length) {
        break;
      }
      if (char == '#') {
        buffer.write(digits[index++]);
      } else {
        buffer.write(char);
      }
    }

    return buffer.toString();
  }

  /// Fixo com 10 dígitos, celular com 11.
  static String phone(String digits) {
    return apply(digits, digits.length > 10 ? _mobile : _landline);
  }
}

/// Mantém só dígitos e reaplica a máscara a cada tecla.
class MaskedInputFormatter extends TextInputFormatter {
  MaskedInputFormatter(String pattern)
    : _format = ((digits) => Masks.apply(digits, pattern)),
      _maxDigits = '#'.allMatches(pattern).length;

  MaskedInputFormatter.phone() : _format = Masks.phone, _maxDigits = Masks.phoneMaximumLength;

  final String Function(String digits) _format;
  final int _maxDigits;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = Masks.digits(newValue.text);
    if (digits.length > _maxDigits) {
      digits = digits.substring(0, _maxDigits);
    }

    // Apagar um separador ("-", "/") não muda os dígitos: apaga o dígito
    // anterior para o backspace não "travar".
    final isDeleting = newValue.text.length < oldValue.text.length;
    if (isDeleting && digits.isNotEmpty && digits == Masks.digits(oldValue.text)) {
      digits = digits.substring(0, digits.length - 1);
    }

    final text = _format(digits);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
